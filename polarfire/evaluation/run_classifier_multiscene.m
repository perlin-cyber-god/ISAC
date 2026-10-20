%% Classifier + detector evaluation over many FRESH random scenes (incl. unseen chirp)
% Needs treeModel, Ztr, oodMu, oodSd, oodThr from train_classifier.m (shared workspace).
% Replaces the single-scene "2/12 correct" anecdote with per-class numbers over ~100 scenes.
nEvalScenes = 100;
fprintf('=== Classifier multi-scene evaluation: %d fresh scenes (seed 777), chirp included as OOD ===\n', nEvalScenes);
[Xev,Yev,evInfo] = generate_pipeline_training_set(nEvalScenes, 777, [8 15], true, ...
    Fs, sigma2, Nguard, Nref, Pfa_design, minBurstCells);
predEv = cellstr(predict(treeModel, Xev));
Zev = (Xev-oodMu)./oodSd;
for i = 1:size(Zev,1)
    if min(vecnorm(Ztr - Zev(i,:), 2, 2)) > oodThr, predEv{i} = 'UNKNOWN'; end
end
rows = {'Hopping-tone','WiFi-like','Drone-ctrl-like','CHIRP','(no overlap)'};
cols = {'Hopping-tone','WiFi-like','Drone-ctrl-like','UNKNOWN'};
fprintf('\nDetection recall (true events with a detected region overlapping >20%% of their duration):\n');
for k = 1:4
    fprintf('  %-16s %3d / %3d  (%.0f%%)\n', evInfo.classes{k}, evInfo.hit(k), evInfo.tot(k), 100*evInfo.hit(k)/max(evInfo.tot(k),1));
end
fprintf('  spurious regions (no overlap with any true event): %d  (%.2f per scene)\n', evInfo.nSpurious, evInfo.nSpurious/nEvalScenes);
fprintf('\nConfusion over detected regions (rows = true, cols = predicted):\n%-16s', '');
fprintf('%16s', cols{:}); fprintf('\n');
for r = 1:numel(rows)
    m = strcmp(Yev, rows{r}); fprintf('%-16s', rows{r});
    for c = 1:numel(cols), fprintf('%16d', sum(m & strcmp(predEv, cols{c}))); end
    fprintf('\n');
end
inV = ismember(Yev, cols(1:3)); acceptedIn = inV & ~strcmp(predEv,'UNKNOWN');
fprintf('\nIn-vocabulary accuracy (all detected regions): %.1f%%\n', 100*mean(strcmp(predEv(inV), Yev(inV))));
fprintf('In-vocabulary accuracy among accepted regions : %.1f%%\n', 100*mean(strcmp(predEv(acceptedIn), Yev(acceptedIn))));
fprintf('In-vocabulary regions falsely rejected as UNKNOWN: %.1f%%\n', 100*mean(strcmp(predEv(inV),'UNKNOWN')));
isCh = strcmp(Yev,'CHIRP');
fprintf('Chirp regions correctly rejected as UNKNOWN   : %.1f%%  (n=%d)\n\n', 100*mean(strcmp(predEv(isCh),'UNKNOWN')), sum(isCh));
