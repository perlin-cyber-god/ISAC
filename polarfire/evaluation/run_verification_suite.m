function report = run_verification_suite(mode)
% RUN_VERIFICATION_SUITE  Consolidated MATLAB verification entry point.
% Usage: run_verification_suite('focused') or run_verification_suite('full')
% Runs each experiment in an isolated function workspace. Produces a summary
% even when an individual experiment fails. Existing result files are NOT
% deleted. Tests are simulation-only; no hardware deployment is claimed.
if nargin < 1 || isempty(mode), mode='focused'; end
mode=lower(char(mode));
assert(any(strcmp(mode,{'focused','full','structural'})), ...
    'mode must be focused, full, or structural');
root=fileparts(fileparts(mfilename('fullpath')));
addpath(genpath(root));
items={ ...
    'Temporal merge structural', 'test_temporal_merge', '', 'structural'; ...
    'Frequency grouping structural', 'test_tf_band_merge', '', 'structural'; ...
    'Candidate reconciliation structural', 'test_reconcile_dual_candidates', '', 'structural'; ...
    'Conditional outlier structural', 'test_conditional_outlier_split', '', 'structural'; ...
    'Blind change-point PSD', 'run_change_point_psd_verification', 'change_point_psd_verification_results.mat', 'focused'; ...
    'Whole versus half PSD', 'run_piecewise_psd_ablation', 'piecewise_psd_ablation_results.mat', 'focused'; ...
    'Frequency-aware grouping', 'run_tf_frequency_merge_ablation', 'tf_frequency_merge_ablation_results.mat', 'focused'; ...
    'Persistent signal occupancy', 'run_psd_occupancy_verification', 'psd_occupancy_verification_results.mat', 'full'; ...
    'Reference-band contamination', 'run_reference_contamination_ablation', 'reference_contamination_ablation_results.mat', 'full'; ...
    'CFAR waveform robustness', 'run_cfar_robustness', 'cfar_robustness_results.mat', 'full'; ...
    'WiFi merging and classification', 'run_wifi_merge_classification', 'wifi_merge_classification_results.mat', 'full'; ...
    'Research-guided source-aware grouping', 'run_research_guided_event_benchmark', 'research_guided_event_benchmark_results.mat', 'full'; ...
    'Conditional outlier grouping benchmark', 'run_conditional_outlier_benchmark', 'conditional_outlier_benchmark_results.mat', 'full'};
% Note: results names are best-effort checks. Script execution success is
% reported separately from missing/unexpected output filenames.
if strcmp(mode,'structural'), select=strcmp(items(:,4),'structural');
elseif strcmp(mode,'focused'), select=~strcmp(items(:,4),'full');
else, select=true(size(items,1),1); end
sel=find(select); n=numel(sel);
name=cell(n,1);status=cell(n,1);seconds=zeros(n,1);note=cell(n,1);
fprintf('\n=== POLARFIRE MATLAB VERIFICATION SUITE: %s (%d tests) ===\n',upper(mode),n);
for q=1:n
  i=sel(q); name{q}=items{i,1}; fn=items{i,2}; expected=items{i,3};
  fprintf('\n[%d/%d] %s\n',q,n,name{q}); t=tic;
  try
    if exist(fn,'file')~=2, error('Missing test entry point: %s',fn);end
    if strncmp(fn,'test_',5), feval(fn);
    else, suite_run_script_(fullfile(root,'evaluation',[fn '.m']));end
    status{q}='PASS'; note{q}='';
    if ~isempty(expected) && exist(fullfile(root,'evaluation',expected),'file')~=2
       note{q}=['Script completed; expected results file not found: ' expected];
       fprintf('  NOTE: %s\n',note{q});
    end
  catch ME
    status{q}='ERROR'; note{q}=[ME.identifier ' ' ME.message];
    fprintf(2,'  ERROR: %s\n',note{q});
  end
  seconds(q)=toc(t); fprintf('  %s (%.1f seconds)\n',status{q},seconds(q));
end
report=table(name,status,seconds,note,'VariableNames',{'Experiment','Status','Seconds','Notes'});
output=fullfile(root,'evaluation',['verification_suite_' mode '_summary.csv']);
writetable(report,output);
fprintf('\n=== SUMMARY: %d PASS / %d ERROR ===\n',sum(strcmp(status,'PASS')),sum(strcmp(status,'ERROR')));
fprintf('CSV summary: %s\n',output);
if any(strcmp(status,'ERROR')), fprintf(2,'One or more tests failed; inspect errors before using results.\n');end
end

function suite_run_script_(filepath)
% Function boundary isolates script workspace variables and allows
% the caller to continue after an individual experiment fails.
run(filepath);
end
