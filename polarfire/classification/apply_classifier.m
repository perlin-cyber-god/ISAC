%% Classify scene bursts and display final classification plots
% Refactored from the corresponding block of the original 1496-line script.
%% ====================================================================
%  PART H: APPLY THE TRAINED CLASSIFIER TO THE REAL DETECTED BURSTS
%  ====================================================================
%  Motive: the actual point of the whole pipeline -- take the features
%  extracted in Part F from REAL CFAR-detected bursts in the scene
%  (never used for training) and classify each one.

fprintf('=== Part H: FINAL PIPELINE OUTPUT ===\n');
fprintf('%-6s %-22s %-18s %-18s %-10s\n','Burst','Time span (ms)','True class','PREDICTED class','Match?');
predClasses = strings(numel(detectedBursts),1);
for bi = 1:numel(detectedBursts)
    pred = predict(treeModel, detectedBursts(bi).feat);
    dNN = min(vecnorm(Ztr - (detectedBursts(bi).feat-oodMu)./oodSd, 2, 2));
    if dNN > oodThr, pred = categorical({'UNKNOWN'}); end   % novelty rejection
    predClasses(bi) = string(pred);
    isMatch = strcmp(string(detectedBursts(bi).trueClass), string(pred));
    matchStr = '--';
    if ~strcmp(detectedBursts(bi).trueClass, '(no ground-truth overlap)')
        if strcmp(detectedBursts(bi).trueClass, '(none - OOD)')
            if strcmp(char(pred),'UNKNOWN'), matchStr = 'correct (rejected)'; else, matchStr = 'MISSED OOD'; end
        elseif isMatch
            matchStr = 'correct';
        else
            matchStr = 'WRONG';
        end
    end
    fprintf('%-6d %-22s %-18s %-18s %-10s\n', bi, sprintf('%.2f-%.2f',detectedBursts(bi).timeSpan_ms(1),detectedBursts(bi).timeSpan_ms(2)), ...
        detectedBursts(bi).trueClass, char(pred), matchStr);
end

fprintf('\nNote the CHIRP burst: it has NO true class in the classifier''s vocabulary\n');
fprintf('(it was never a training class), yet the tree WILL output one of the three\n');
fprintf('trained labels anyway -- a decision tree (like most classifiers) always picks\n');
fprintf('its closest trained class, it does not know how to say "unfamiliar signal".\n');
fprintf('This is a genuine, honest limitation worth stating explicitly in any writeup:\n');
fprintf('a production system would need a separate novelty/outlier detector layered on\n');
fprintf('top (e.g. flag predictions where the burst sits far from every training\n');
fprintf('cluster in feature space) if truly unknown waveforms are expected in the field.\n\n');

%% ====================================================================
%  PART I: FINAL ANNOTATED SPECTROGRAM -- the complete pipeline result
%  ====================================================================
figure('Name','Part I: FINAL PIPELINE RESULT -- detected & classified bursts');
imagesc(timeAxis*1e3, freqAxis/1e3, 10*log10(STFT_PSD)); axis xy; hold on;
cb=colorbar; cb.Label.String='PSD (dB/Hz)';
cmap = containers.Map({'WiFi-like','Hopping-tone','Drone-ctrl-like'}, {[1 1 1],[0 1 0],[1 0.6 0]});
for bi = 1:numel(detectedBursts)
    ts = detectedBursts(bi).timeSpan_ms;
    predC = char(predClasses(bi));
    col = [1 0 1]; if isKey(cmap,predC), col = cmap(predC); end
    xline(ts(1),'--','Color',col); xline(ts(2),'--','Color',col);
    text(mean(ts), 480, sprintf('B%d:%s',bi,predC), 'Color',col,'FontSize',8,'Rotation',90,'VerticalAlignment','top');
end
xlabel('Time (ms)'); ylabel('Frequency (kHz)');
title('Full pipeline result: every CFAR-detected burst, labeled with its PREDICTED class');
subtitle('Color = predicted class (white=WiFi-like, green=Hopping-tone, orange=Drone-ctrl-like) -- check against Part H table for correctness, esp. the chirp');
clim([10*log10(sigma2/Fs)-5, 10*log10(sigma2/Fs)+35]); hold off;

%% ---- I1: one final summary chart, all detected bursts' features side by side ----
figure('Name','Part I1: summary of every detected burst''s features');
labelsX = categorical(arrayfun(@(b) sprintf('B%d',b), 1:numel(detectedBursts), 'UniformOutput',false));
subplot(2,2,1); bar(labelsX, arrayfun(@(b) b.feat(2), detectedBursts)); ylabel('Bandwidth (kHz)'); title('Bandwidth per burst'); grid on;
subplot(2,2,2); bar(labelsX, arrayfun(@(b) b.feat(4), detectedBursts)); ylabel('Inst. BW (kHz)'); title('Instantaneous bandwidth per burst'); grid on;
subplot(2,2,3); bar(labelsX, arrayfun(@(b) b.feat(3), detectedBursts)); ylabel('Duration (ms)'); title('Duration per burst'); grid on;
subplot(2,2,4); bar(labelsX, arrayfun(@(b) b.feat(5), detectedBursts)); ylabel('Cyclic strength (a.u.)'); title('Cyclic strength per burst'); grid on;
sgtitle(sprintf('All %d detected bursts, every feature at a glance | overall duty cycle = %.1f%%', numel(detectedBursts), dutyCycle*100));

