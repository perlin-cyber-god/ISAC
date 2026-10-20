%% !!! DEPRECATED / INVALID TEST (2026-10-18) !!!
%  This script's simulated emitter never hops: trueDwell only sets the run
%  length, and the receiver detects ~95% of actions, so the estimator locks
%  onto 2x the sensing cadence (0.66ms) for EVERY true dwell. Its output says
%  nothing about the estimator. Kept only for history. Use
%  run_dwell_sensitivity.m instead. See PROGRESS_LOG.md.
%% ------------------------------------------------------------------------
%% ========================================================================
%  STANDALONE DWELL ESTIMATOR VALIDATION
%  ========================================================================
%  Tests the dwell-estimation logic in isolation against synthetic
%  detection sequences with KNOWN true hop dwell, BEFORE it is ever
%  reconnected to scheduler_choose_v2.
%
%  This is deliberately decoupled from the live scheduler: it builds its
%  own synthetic detection-time stream for a single hidden emitter with a
%  known dwell, known Pd, and a fixed sensing cadence (same actionTime as
%  your Phase 6 receiver), then runs the SAME estimator math your
%  scheduler_update_v2 used before it was commented out, and checks
%  whether the estimate converges to the true value.
%
%  Why synthetic, single-emitter, no false alarms: this isolates the
%  estimator's own convergence behavior from everything else (CFAR
%  calibration, oracle-separation, scheduler channel-selection quality)
%  that's already under separate investigation. If the estimator can't
%  converge here, under the easiest possible conditions, it certainly
%  won't under realistic ones.
% ========================================================================

trueDwells = [0.5e-3, 1.0e-3, 1.5e-3, 2.0e-3];
actionTime = 0.08e-3 + 0.25e-3;   % same retune+dwell cadence as Phase 6
pDetTest = 0.95;
nHopsTest = 500;
nSeedsPerDwell = 10;   % repeat each dwell value across several seeds

fprintf('=== Standalone dwell-estimator convergence test ===\n');
fprintf('Sensing action cadence = %.3f ms | pDet = %.2f | hops per run = %d\n\n', ...
    actionTime*1e3, pDetTest, nHopsTest);
fprintf('%-12s %10s %10s %10s %12s\n','TrueDwell','FinalEst','Bias','RelErr%','ConvergedBy');

results = struct();

for di = 1:numel(trueDwells)
    trueDwell = trueDwells(di);
    finalEstimates = nan(nSeedsPerDwell,1);
    convergedAtAction = nan(nSeedsPerDwell,1);

    for seedIdx = 1:nSeedsPerDwell
        rng(5000 + 100*di + seedIdx);

        % --- build a single hidden emitter on a fixed, single channel,
        %     hopping only in TIME (not channel) -- i.e. this tests pure
        %     dwell/timing estimation, decoupled from channel-selection
        %     accuracy entirely. The receiver always senses correctly
        %     (we're isolating the timing math, not detection quality).
        Ttotal = nHopsTest * trueDwell;
        nActions = floor(Ttotal/actionTime);

        % --- estimator state (mirrors scheduler_init_v2's dwell fields) ---
        dwellEstimate = 0.75e-3;   % same deliberately-wrong starting prior
        dwellMin = 0.40e-3;
        dwellMax = 2.00e-3;
        dwellEvidence = [];
        lastDetTime = -inf;
        hasConverged = false;

        for k = 1:nActions
            tSense = (k-1)*actionTime + actionTime/2;
            detected = rand < pDetTest;   % no false alarms, pure Pd test
            if ~detected
                continue;
            end

            if isfinite(lastDetTime)
                dt = tSense - lastDetTime;
                if dt > 0
                    q = max(1, round(dt/dwellEstimate));
                    candidate = dt/q;
                    residual = abs(dt - q*dwellEstimate);
                    dwellConsistent = candidate>=dwellMin && candidate<=dwellMax ...
                                       && residual < 0.35*dwellEstimate;
                    if dwellConsistent
                        dwellEvidence(end+1) = candidate; %#ok<SAGROW>
                        if numel(dwellEvidence) > 30
                            dwellEvidence = dwellEvidence(end-29:end);
                        end
                        med = median(dwellEvidence);
                        dwellEstimate = 0.85*dwellEstimate + 0.15*med;
                        dwellEstimate = min(max(dwellEstimate,dwellMin),dwellMax);

                        if ~hasConverged && abs(dwellEstimate-trueDwell) < 0.05*trueDwell
                            hasConverged = true;
                            convergedAtAction(seedIdx) = k;
                        end
                    end
                end
            end
            lastDetTime = tSense;
        end

        finalEstimates(seedIdx) = dwellEstimate;
    end

    meanEst = mean(finalEstimates);
    bias = meanEst - trueDwell;
    relErr = 100*abs(bias)/trueDwell;
    convStr = 'never';
    if any(~isnan(convergedAtAction))
        convStr = sprintf('action %.0f (median)', median(convergedAtAction,'omitnan'));
    end

    fprintf('%9.3fms %9.3fms %+9.3fms %9.2f%% %14s\n', ...
        trueDwell*1e3, meanEst*1e3, bias*1e3, relErr, convStr);

    results(di).trueDwell = trueDwell;
    results(di).finalEstimates = finalEstimates;
    results(di).convergedAtAction = convergedAtAction;
end

fprintf('\n=== Pass/fail guidance ===\n');
fprintf('A dwell value where RelErr stays above ~10%% after 500 hops, or where\n');
fprintf('"never" converges across most seeds, means the estimator is NOT safe\n');
fprintf('to reconnect to scheduler_choose_v2 for that regime -- it will feed\n');
fprintf('systematically wrong nSteps values into propagate_belief_v2 exactly\n');
fprintf('as before. Only re-enable dwell adaptation in the live scheduler for\n');
fprintf('dwell ranges where this test shows reliable convergence, and even then,\n');
fprintf('re-run the multi-seed harness with dwell adaptation ON vs OFF to confirm\n');
fprintf('it is actually net-positive rather than assumed to be.\n\n');

%% ---- visualize convergence trajectories for the 1.0ms case (matches Phase 6) ----
di1ms = find(trueDwells==1.0e-3, 1);
if ~isempty(di1ms)
    figure('Name','Dwell estimator convergence, 1.0ms true dwell (matches Phase 6 scenarios)');
    histogram([results(di1ms).finalEstimates]*1e3, 10);
    xline(1.0, 'r-', 'true dwell', 'LineWidth',1.5);
    xline(0.75, 'b--', 'old live-scheduler fallback (0.75ms)', 'LineWidth',1.2);
    xlabel('Final dwell estimate (ms)'); ylabel('Count across seeds');
    title('Where the estimator actually converges to, for the exact scenario used in Phase 6');
    grid on;
end
