% SAFE launcher: smoke test only. NEVER automatically runs 120-slot demo.
projectRoot=fileparts(mfilename('fullpath'));
addpath(genpath(projectRoot));
fprintf('PolarFire SAFE MODE: smoke test only (18 slots).\n');
fprintf('A full 120-slot run is no longer chained automatically.\n');
pf_e2e_memcheck(5,'launcher preflight');
test_polarfire_e2e();
fprintf('Smoke test finished. For a separate manual run, use:\n');
fprintf('run_polarfire_end_to_end(''nSlots'',20,''seed'',20261024,''makePlots'',false);\n');
