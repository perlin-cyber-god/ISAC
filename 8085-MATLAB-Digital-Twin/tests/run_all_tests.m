function ok = run_all_tests()
%RUN_ALL_TESTS Run every test file in this folder (works in MATLAB and Octave).
%   Each testXxx.m returns a cell array of function handles; a test passes
%   if it runs without throwing. NOTE: not MATLAB's matlab.unittest framework.
    here = fileparts(mfilename('fullpath'));
    addpath(fullfile(here, '..'));
    setupPaths();
    files = {'testMemory', 'testRegisters', 'testFlags', 'testALU', 'testDecoder', 'testInstructions'};
    total = 0; failed = 0;
    for k = 1:numel(files)
        tests = feval(files{k});
        for j = 1:numel(tests)
            total = total + 1;
            name = func2str(tests{j});
            try
                tests{j}();
                fprintf('PASS  %s/%s\n', files{k}, name);
            catch e
                failed = failed + 1;
                fprintf('FAIL  %s/%s : %s\n', files{k}, name, e.message);
            end
        end
    end
    fprintf('\n%d tests, %d passed, %d failed\n', total, total - failed, failed);
    ok = (failed == 0);
end
