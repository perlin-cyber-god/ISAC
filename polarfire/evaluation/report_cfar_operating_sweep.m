%% Reprint ALL waveforms from the already-saved CFAR operating sweep.
% Run from polarfire root: run('evaluation/report_cfar_operating_sweep.m')
% The Oct 23 version ran all three forms but accidentally printed only two.
% NO new simulation is performed. This is saved-data reporting only.
rootRP = fileparts(fileparts(mfilename('fullpath')));
resultsRP = fullfile(rootRP,'evaluation','cfar_operating_sweep_results.mat');
if ~isfile(resultsRP)
    error(['Sweep results not found: %s\n', ...
        'Copy your previously saved .mat into evaluation/ or rerun run_cfar_operating_sweep.m.'],resultsRP);
end
rRP=load(resultsRP);
requiredRP={'formsSW','snrDbSW','nfftSW','pfaSW','nTrialsSW','nHitSW', ...
    'nOneSW','nNoiseSW','noiseCellsSW','noiseTestedSW','noiseRegionsSW'};
for iRP=1:numel(requiredRP)
    assert(isfield(rRP,requiredRP{iRP}),'Missing saved field: %s',requiredRP{iRP});
end
assert(size(rRP.nHitSW,1)==numel(rRP.formsSW), ...
    'Saved hit tensor does not contain every waveform. Rerun the sweep.');
fprintf('=== Saved operating sweep: ALL %d waveform families (NO rerun) ===\n',numel(rRP.formsSW));
fprintf('Waveform               SNR FFT  pfaDesign  CA Pd  OS Pd  CA one OS one\n');
for wiRP=1:numel(rRP.formsSW)
    for snRP=1:numel(rRP.snrDbSW)
        for fftRP=1:numel(rRP.nfftSW)
            for pfRP=1:numel(rRP.pfaSW)
                hitsRP=reshape(rRP.nHitSW(wiRP,snRP,fftRP,pfRP,:),1,2);
                oneRP=reshape(rRP.nOneSW(wiRP,snRP,fftRP,pfRP,:),1,2);
                fprintf('%-22s  %2g %4d  %.0e    %5.1f  %5.1f   %5.1f  %5.1f\n', ...
                    rRP.formsSW{wiRP},rRP.snrDbSW(snRP),rRP.nfftSW(fftRP), ...
                    rRP.pfaSW(pfRP),100*hitsRP(1)/rRP.nTrialsSW, ...
                    100*hitsRP(2)/rRP.nTrialsSW,100*oneRP(1)/rRP.nTrialsSW, ...
                    100*oneRP(2)/rRP.nTrialsSW);
            end
        end
    end
end
fprintf('\n=== Paired bandwidth control: FFT=512, design Pfa=1e-4 ===\n');
[~,fRP]=min(abs(rRP.nfftSW-512));
[~,pRP]=min(abs(log10(rRP.pfaSW)-log10(1e-4)));
fprintf('SNR dB   350k tone OS Pd    750k tone OS Pd    750k OFDM OS Pd\n');
assert(numel(rRP.formsSW)>=3,'Expected three waveform controls.');
for snRP=1:numel(rRP.snrDbSW)
    yRP=reshape(rRP.nHitSW(1:3,snRP,fRP,pRP,2),1,3);
    fprintf('%3g         %6.1f%%             %6.1f%%             %6.1f%%\n', ...
        rRP.snrDbSW(snRP),100*yRP/rRP.nTrialsSW);
end
fprintf('\n=== Noise-only empirical false-alarm levels ===\n');
fprintf('FFT designPfa  detector   cellPfa   keptRegions/4ms\n');
for fRP=1:numel(rRP.nfftSW)
    for pRP=1:numel(rRP.pfaSW)
        for methodRP=1:2
            labelsRP={'CA','OS'};
            fprintf('%4d %.0e  %-3s        %.7g        %.4f\n', ...
                rRP.nfftSW(fRP),rRP.pfaSW(pRP),labelsRP{methodRP}, ...
                rRP.noiseCellsSW(fRP,pRP,methodRP)/max(1,rRP.noiseTestedSW(fRP,pRP)), ...
                rRP.noiseRegionsSW(fRP,pRP,methodRP)/rRP.nNoiseSW);
        end
    end
end
fprintf(['Interpretation: temporal overlap with a single ground-truth event, not ', ...
    'classification. The 30 trials per point provide limited precision.\n']);
