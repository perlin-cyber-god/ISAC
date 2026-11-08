% LINE_CODING_DEMO Educational ideal line codes, NOT a standards-compliant PHY.
% Run from project root: run('communication_examples/line_coding_demo.m')
% Base MATLAB, with local functions (MATLAB R2016b or later).
% Bit order is left to right. All amplitudes are normalized to A=1 V.
% NRZ-I toggles on 1, initial level -1. AMI first mark +1 (previous mark -1).
% Manchester IEEE: 1 -> [-1,+1], 0 -> [+1,-1].
% Differential Manchester: midpoint edge always; start edge for 0;
% initial preceding half-bit level +1. No channel, CDR, jitter or BER model.
% HDB3/B8ZS are explained and separately checked in README, not implemented here.

Rb = 1e6; Tb = 1/Rb; samplesPerHalf = 32; Fs = 2*samplesPerHalf*Rb;
bits = [1 0 1 1 0 0 1 0];
names = {'Unipolar NRZ','Polar NRZ-L','NRZ-I (toggle on 1)', ...
    'Unipolar RZ (50%)','Polar RZ (50%)','Bipolar AMI', ...
    'Manchester (IEEE)','Differential Manchester'};
% Each row contains two equal-duration voltage samples per source bit.
% Rendering repeats each half-level; edges remain ideal in this model.
code = encodeHalfLevels(bits);
expected = [ ...
    1 1 0 0 1 1 1 1 0 0 0 0 1 1 0 0; ...
    1 1 -1 -1 1 1 1 1 -1 -1 -1 -1 1 1 -1 -1; ...
    1 1 1 1 -1 -1 1 1 1 1 1 1 -1 -1 -1 -1; ...
    1 0 0 0 1 0 1 0 0 0 0 0 1 0 0 0; ...
    1 0 -1 0 1 0 1 0 -1 0 -1 0 1 0 -1 0; ...
    1 1 0 0 -1 -1 1 1 0 0 0 0 -1 -1 0 0; ...
    -1 1 1 -1 -1 1 -1 1 1 -1 1 -1 -1 1 1 -1; ...
    1 -1 1 -1 -1 1 1 -1 1 -1 1 -1 -1 1 -1 1];
assert(isequal(code,expected),'Mixed-bit code vector mismatch.');
assert(max(abs(mean(code,2)-[.5;0;.25;.25;0;0;0;0]))<1e-12);
checkDecoders(bits,code);
fprintf('10110010: paired half-bit levels in volts (one pair per bit)\n');
for c = 1:numel(names)
    fprintf('%s: ',names{c}); fprintf('%+g ',code(c,:)); fprintf('\n');
end
fprintf('Tb at 1 Mbps = %.3f us; at 5 Mbps = %.3f ns\n',Tb*1e6,1e9/5e6);
plotCodes(code,names,Rb,samplesPerHalf,'Line codes: 10110010');

%% Long runs and alternating data expose transition limitations.
patterns = {zeros(1,32),ones(1,32),repmat([1 0],1,16)};
patternNames = {'32 zero bits','32 one bits','Alternating 10 bits'};
for p = 1:numel(patterns)
    runCode = encodeHalfLevels(patterns{p});
    checkDecoders(patterns{p},runCode);
    assert(all(runCode(7,1:2:end)==-runCode(7,2:2:end)));
    assert(all(runCode(8,1:2:end)==-runCode(8,2:2:end)));
    if p==1
        assert(all(diff(runCode(1,:))==0));
        assert(all(diff(runCode(2,:))==0));
        assert(all(diff(runCode(3,:))==0));
        assert(all(runCode(6,:)==0));
    elseif p==2
        assert(all(diff(runCode(2,:))==0));
        assert(all(diff(runCode(3,1:2:end))~=0));
        assert(all(diff(runCode(6,1:2:end))~=0));
    end
    fprintf('%s: interior transition counts ',patternNames{p});
    fprintf('%d ',sum(diff(runCode,1,2)~=0,2)); fprintf('\n');
    plotCodes(runCode,names,Rb,samplesPerHalf,['Line codes: ' patternNames{p}]);
end

%% Spectra: declared finite-record assumptions, independent of the short plots.
% Fixed-seed iid-like fair PRNG bits; 8192 bits; same 1 V peak for all codes.
% Equal peak does NOT imply equal average power or equal energy per bit.
% Rectangular, 64 samples/bit, no analog reconstruction/channel/pulse mask.
% Eight nonoverlapping rectangular-window segments of 1024 bits each.
% Global record mean removed before PSD estimation, with mean shown separately.
% Removing the mean does not make the original code DC-balanced.
rng(110,'twister'); spectralBits = double(rand(1,8192)>=0.5);
longCode = encodeHalfLevels(spectralBits);
segmentBits = 1024; segmentSamples = segmentBits*2*samplesPerHalf;
segments = numel(spectralBits)/segmentBits;
f = (-segmentSamples/2:segmentSamples/2-1)*(Fs/segmentSamples);
psdEstimate = zeros(numel(names),segmentSamples);
recordMean = zeros(numel(names),1); recordMeanSquare = recordMean;
for c = 1:numel(names)
    waveform = repelem(longCode(c,:),samplesPerHalf);
    recordMean(c) = mean(waveform);
    recordMeanSquare(c) = mean(waveform.^2);
    centered = waveform-recordMean(c);
    for seg = 1:segments
        ii = (seg-1)*segmentSamples+(1:segmentSamples);
        % Two-sided periodogram in V^2/Hz. No one-sided doubling.
        Fseg = fft(centered(ii));
        psdEstimate(c,:) = psdEstimate(c,:)+ ...
            fftshift(abs(Fseg).^2)/(Fs*segmentSamples*segments);
    end
    % Parseval: PSD integral equals mean-square of the centered finite record.
    assert(abs(sum(psdEstimate(c,:))*Fs/segmentSamples-mean(centered.^2))<1e-10);
end
figure('Name','Raw record mean and mean-square voltage');
subplot(2,1,1); bar(recordMean); grid on;
set(gca,'XTick',1:8,'XTickLabel',names,'XTickLabelRotation',30);
ylabel('Record mean (V)'); title('DC information before mean removal');
subplot(2,1,2); bar(recordMeanSquare); grid on;
set(gca,'XTick',1:8,'XTickLabel',names,'XTickLabelRotation',30);
ylabel('Mean-square voltage (V^2)'); title('Equal peaks are not equal average powers');
figure('Name','Representative finite-record line-code spectra');
plot(f/1e6,10*log10(max(psdEstimate,1e-18)).'); grid on;
xlim([0 3]); ylim([-120 -50]); xlabel('Frequency (MHz)');
ylabel('Two-sided PSD estimate (dB re 1 V^2/Hz)');
title('8192 bits; mean removed; eight rectangular 1024-bit periodograms averaged');
legend(names,'Location','eastoutside');

%% Compare selected estimates with ideal continuous-time fair-data PSDs.
% Finite sampled rectangles approximate the CT pulse only well below Fs/2.
% The iid theory is not exact for this finite pseudorandom record.
T = 1/Rb; sn = normalizedSinc(f*T); sh = normalizedSinc(f*T/2);
ideal = [T*sn.^2; T*sn.^2.*sin(pi*f*T).^2; ...
    T*sh.^2.*sin(pi*f*T/2).^2];
selectedCodes = [2 6 7];
figure('Name','Estimated spectra and stated ideal models');
for q = 1:3
    subplot(3,1,q);
    plot(f/1e6,10*log10(max(psdEstimate(selectedCodes(q),:),1e-18)), ...
        f/1e6,10*log10(max(ideal(q,:),1e-18)),'k--'); grid on;
    xlim([0 3]); ylim([-120 -50]); xlabel('Frequency (MHz)');
    ylabel('PSD (dB re 1 V^2/Hz)'); title(names{selectedCodes(q)});
    legend('Finite mean-removed estimate','Ideal fair-data continuous-time model');
end
fprintf('Mapping/decoder/long-run/Parseval assertions passed within MATLAB if execution reaches here.\n');
fprintf('No HDB3/B8ZS, CDR, physical channel, BER or interface-conformance simulation performed.\n');

%% Local helpers: independent per-code state, reset at start of each call.
function code = encodeHalfLevels(bits)
    assert(all(bits==0 | bits==1));
    N = numel(bits); code = zeros(8,2*N);
    code(1,:) = repelem(bits,2);
    code(2,:) = repelem(2*bits-1,2);
    state = -1; lastMark = -1; dmState = 1;
    for k = 1:N
        h = 2*k-1;
        if bits(k)==1, state=-state; end
        code(3,h:h+1) = state;
        code(4,h) = bits(k); % second half remains zero
        code(5,h) = 2*bits(k)-1;
        if bits(k)==1
            lastMark=-lastMark; code(6,h:h+1)=lastMark;
        end
        code(7,h:h+1) = [1-2*bits(k),2*bits(k)-1];
        if bits(k)==0, dmState=-dmState; end
        code(8,h) = dmState;
        dmState=-dmState; code(8,h+1)=dmState;
    end
end

function checkDecoders(bits,code)
    first = code(:,1:2:end); second = code(:,2:2:end);
    assert(isequal(double(first(1,:)>0.5),bits));
    assert(isequal(double(first(2,:)>0),bits));
    prev = [-1 first(3,1:end-1)];
    assert(isequal(double(first(3,:)~=prev),bits));
    % Invert both line levels and initial reference: same differential decisions.
    assert(isequal(double(-first(3,:)~=-prev),bits));
    assert(isequal(double(first(4,:)>0),bits));
    assert(isequal(double(first(5,:)>0),bits));
    assert(isequal(double(abs(first(6,:))>0),bits));
    assert(all(first(7,:)==-second(7,:)));
    assert(isequal(double(second(7,:)>first(7,:)),bits));
    assert(all(first(8,:)==-second(8,:)));
    dmPrev = [1 second(8,1:end-1)];
    assert(isequal(double(first(8,:)==dmPrev),bits));
    assert(isequal(double(-first(8,:)==-dmPrev),bits));
end

function plotCodes(code,names,Rb,samplesPerHalf,figureName)
    figure('Name',figureName);
    for c = 1:numel(names)
        subplot(4,2,c);
        waveform = repelem(code(c,:),samplesPerHalf);
        % Append final sample for a complete last bit, without changing statistics.
        tt = (0:numel(waveform))/(2*samplesPerHalf*Rb);
        stairs(tt*1e6,[waveform waveform(end)],'LineWidth',1.1); grid on;
        ylim([-1.3 1.3]); xlim([0 tt(end)*1e6]);
        xlabel('Time (us)'); ylabel('Voltage (V)'); title(names{c});
    end
end

function y = normalizedSinc(x)
    y = ones(size(x)); nz = (x~=0);
    y(nz) = sin(pi*x(nz))./(pi*x(nz));
end
