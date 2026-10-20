%% RF Spectrum Intelligence - modular driver
% Run this script from any directory. Block scripts share this workspace.
clear; clc; close all; rng(4);
projectRoot = fileparts(mfilename('fullpath'));
addpath(genpath(projectRoot));
run(fullfile(projectRoot,'config.m'));

% Phase 1-4: synthetic scene -> STFT -> CFAR -> grouping -> features -> classifier
run(fullfile(projectRoot,'signal_generation','build_test_scene.m'));
run(fullfile(projectRoot,'detection','compute_stft.m'));
run(fullfile(projectRoot,'detection','run_cfar_detection.m'));
run(fullfile(projectRoot,'detection','group_detections.m'));
run(fullfile(projectRoot,'features','run_feature_extraction.m'));
run(fullfile(projectRoot,'classification','train_classifier.m'));
run(fullfile(projectRoot,'classification','apply_classifier.m'));
run(fullfile(projectRoot,'evaluation','run_classifier_multiscene.m'));   % 100-scene confusion + OOD + detection recall

% Phase 5: receiver continuity and illustrative TDOA
run(fullfile(projectRoot,'scheduling','run_multireceiver_analysis.m'));

% Phase 6: adaptive scheduling experiments
run(fullfile(projectRoot,'scheduling','run_adaptive_scheduler.m'));
%% Check inputs required by multi-seed validation

requiredVars = {
    'scenarioSeqs6'
    'hopDwell6'
    'retuneTime6'
    'rxDwell6'
    'pDetectGivenTuned6'
    'falseAlarmProb6'
    'nCh6'
};

for k = 1:numel(requiredVars)
    fprintf('%-25s : %d\n', requiredVars{k}, ...
        exist(requiredVars{k}, 'var') == 1);
end

%% Optional: multi-seed scheduler validation

runMultiSeedValidation = true;

if runMultiSeedValidation
    run(fullfile(projectRoot, 'evaluation', ...
        'run_multiseed_validation.m'));
end

fprintf('\nModular pipeline finished. Review warnings and validation metrics before trusting results.\n');
%% Optional: event-purity diagnostic (what is the transition learner fed?)

runEventPurity = true;

if runEventPurity
    run(fullfile(projectRoot, 'evaluation', ...
        'run_event_purity.m'));
end

%% Optional: learning diagnostic (pseudocount x run length, TV distance, events)

runLearningDiagnostic = false;

if runLearningDiagnostic
    run(fullfile(projectRoot, 'evaluation', ...
        'run_learning_diagnostic.m'));
end

%% Optional: dwell-effect ablation (learned vs uniform vs oracle transitions)

runDwellAblation = false;

if runDwellAblation
    run(fullfile(projectRoot, 'evaluation', ...
        'run_dwell_ablation.m'));
end

%% Optional: dwell-sensitivity study (set true to run; ~2x the multi-seed runtime)

runDwellSensitivity = false;

if runDwellSensitivity
    run(fullfile(projectRoot, 'evaluation', ...
        'run_dwell_sensitivity.m'));
end

%% Optional: standalone dwell-estimator validation  (INVALID TEST -- see PROGRESS_LOG)

runDwellValidation = false;  % Do not use: test never hops the emitter

if runDwellValidation
    run(fullfile(projectRoot, 'evaluation', ...
        'validate_dwell_estimator.m'));
end

%% Optional: persistence-only baseline (is the learned matrix doing anything?)

runPersistenceBaseline = false;   % set true to run (~2.5x the exploration ablation runtime)

if runPersistenceBaseline
    run(fullfile(projectRoot, 'evaluation', ...
        'run_persistence_baseline.m'));
end

%% Optional: shrinkage sweep (does stronger prior / persistence prior fix the learner?)

runShrinkageSweep = false;

if runShrinkageSweep
    run(fullfile(projectRoot, 'evaluation', ...
        'run_shrinkage_sweep.m'));
end

%% Optional: held-out confirmation of the shrinkage result (fresh seeds, all 4 scenarios)

runShrinkageConfirm = true;

if runShrinkageConfirm
    run(fullfile(projectRoot, 'evaluation', ...
        'run_shrinkage_confirm.m'));
end
