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

% Phase 5: receiver continuity and illustrative TDOA
run(fullfile(projectRoot,'scheduling','run_multireceiver_analysis.m'));

% Phase 6: adaptive scheduling experiments
run(fullfile(projectRoot,'scheduling','run_adaptive_scheduler.m'));

fprintf('\nModular pipeline finished. Review warnings and validation metrics before trusting results.\n');
