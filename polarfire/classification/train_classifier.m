%% Generate synthetic training set and train/validate decision tree
% Refactored from the corresponding block of the original 1496-line script.
%% ====================================================================
%  PART G: TRAIN THE CLASSIFIER SEPARATELY on labeled synthetic data
%  ====================================================================
%  Motive: exactly Phase 4's training step -- a classifier must be
%  trained on DIFFERENT instances than it is evaluated on. So we
%  generate a fresh, randomized, labeled dataset here (never touching
%  the scene above) and train on that alone.

classNames = {'WiFi-like','Hopping-tone','Drone-ctrl-like'};
useMatchedTraining = true;   % false = legacy noise-free isolated-signal training (kept for comparison)
if useMatchedTraining
    % 2026-10-18 FIX: train on bursts that went through the SAME STFT->CFAR->grouping->feature
    % chain as the scene (noisy, padded, CFAR-shaped), instead of clean isolated signals.
    nTrainScenes = 150;
    fprintf('=== Part G: generating PIPELINE-MATCHED training data (%d random scenes, no chirp) ===\n', nTrainScenes);
    [Xall,Yall] = generate_pipeline_training_set(nTrainScenes, 101, [6 16], false, ...
        Fs, sigma2, Nguard, Nref, Pfa_design, minBurstCells);
    keepTr = ~strcmp(Yall,'(no overlap)');
    Xtr = Xall(keepTr,:); Ytr = categorical(Yall(keepTr));
    fprintf('Training bursts per class: '); disp(countcats(Ytr).');
else
    nPerClass = 100;
    Xtr = zeros(nPerClass*3,5); Ytr = cell(nPerClass*3,1); r=1;
    fprintf('=== Part G: generating LEGACY clean training data (%d/class) ===\n', nPerClass);
    for k=1:3
        for n=1:nPerClass
            snr = 6+10*rand;
            switch k
                case 1, s = make_wifi_like(Fs,(0.5+rand)*1e-3,(200+300*rand)*1e3,snr,sigma2);
                case 2, s = make_hopping_tone(Fs,(0.5+rand)*1e-3,(rand-0.5)*400e3,snr,sigma2);
                case 3, s = make_drone_ctrl_like(Fs,(2+2*rand)*1e-3,(rand-0.5)*300e3,(3+4*rand)*1e3,snr,sigma2);
            end
            Xtr(r,:) = extract_features_from_burst(s, Fs, segLenF, winF, UF);
            Ytr{r} = classNames{k}; r=r+1;
        end
    end
    Ytr = categorical(Ytr);
end

cv = cvpartition(Ytr,'HoldOut',0.3);
treeModel = fitctree(Xtr(training(cv),:), Ytr(training(cv)), 'MaxNumSplits', 7, 'PredictorNames', ...
    {'centerFreq_kHz','BW_kHz','duration_ms','instBW_kHz','cyclicStrength'});
YpredHoldout = predict(treeModel, Xtr(test(cv),:));
accHoldout = mean(YpredHoldout==Ytr(test(cv)));
fprintf('Classifier trained. Held-out validation accuracy on FRESH synthetic data: %.1f%%\n\n', accHoldout*100);

% --- Novelty/OOD rejection: nearest-neighbour distance in standardised feature space ---
% Threshold = 99th percentile of leave-one-out nearest-neighbour distances within the training set.
oodMu = mean(Xtr,1); oodSd = std(Xtr,0,1)+1e-9; Ztr = (Xtr-oodMu)./oodSd;
Dtt = pdist2(Ztr,Ztr); Dtt(1:size(Dtt,1)+1:end) = Inf;
oodThr = prctile(min(Dtt,[],2), 99);
fprintf('OOD rejection threshold (std. feature units, 99th pct LOO NN distance): %.3f\n\n', oodThr);

figure('Name','Part G: classifier validation (on synthetic held-out data, NOT the scene)');
confusionchart(Ytr(test(cv)), YpredHoldout);
title(sprintf('Training-side validation accuracy: %.1f%% (this is NOT tested on the real scene yet)', accHoldout*100));

%% ---- G1: feature space -- training data (colored) vs real detected bursts (black) ----
%  Motive: THE most useful diagnostic for a feature-driven classifier --
%  see where the training clusters sit, and where each real detected
%  burst from the actual scene lands relative to them. A burst landing
%  cleanly inside a cluster = confident, sensible classification. A
%  burst landing in the gaps between clusters (like the chirp should)
%  = a genuine "this doesn't clearly belong anywhere" case.
figure('Name','Part G1: feature space -- training clusters vs real detected bursts');
colorsC = lines(3);
subplot(1,2,1); hold on;
for k=1:3
    idxK = Ytr==classNames{k};
    scatter(Xtr(idxK,2), Xtr(idxK,4), 18, colorsC(k,:), 'filled', 'MarkerFaceAlpha',0.4);
end
for bi=1:numel(detectedBursts)
    f = detectedBursts(bi).feat;
    scatter(f(2), f(4), 70, 'k', 'p','filled');
    text(f(2), f(4), sprintf('  B%d',bi), 'FontSize',8);
end
xlabel('Bandwidth (kHz)'); ylabel('Instantaneous BW (kHz)');
legend([classNames, {'real detected bursts'}], 'Location','best');
title('BW vs instBW: training clusters (colored) + real bursts (black stars)'); grid on;
subplot(1,2,2); hold on;
for k=1:3
    idxK = Ytr==classNames{k};
    scatter(Xtr(idxK,3), Xtr(idxK,5), 18, colorsC(k,:), 'filled', 'MarkerFaceAlpha',0.4);
end
for bi=1:numel(detectedBursts)
    f = detectedBursts(bi).feat;
    scatter(f(3), f(5), 70, 'k', 'p','filled');
    text(f(3), f(5), sprintf('  B%d',bi), 'FontSize',8);
end
xlabel('Duration (ms)'); ylabel('Cyclic strength (a.u.)');
legend([classNames, {'real detected bursts'}], 'Location','best');
title('Duration vs cyclic strength: training clusters (colored) + real bursts (black stars)'); grid on;
sgtitle('Where each REAL detected burst lands relative to the trained class clusters -- check if the chirp (an unseen class) sits OUTSIDE every cluster');

%% ---- G2: the tree itself + which features it actually relies on ----
figure('Name','Part G2: the trained decision tree');
view(treeModel, 'Mode','graph');
imp = predictorImportance(treeModel);
figure('Name','Part G3: feature importance');
bar(categorical({'centerFreq','BW','duration','instBW','cyclicStrength'}), imp);
ylabel('Importance (estimate)'); title('Which features actually drive the classifier''s decisions'); grid on;
fprintf('=== Part G: feature importance ===\n');
featNamesImp = {'centerFreq_kHz','BW_kHz','duration_ms','instBW_kHz','cyclicStrength'};
for i=1:5, fprintf('%-16s : %.4f\n', featNamesImp{i}, imp(i)); end
fprintf('\n');

