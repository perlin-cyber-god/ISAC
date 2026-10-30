%% FRESH HEADLINE RE-BASELINE -- predeclared protocol 2026-10-22
% Four schedulers x four scenarios. Default predictive learner: stream EM,
% uniform Dirichlet row mass 64. No development or confirmation seeds reused.
% Requires Part 6 parameters in the main.m workspace.
%
% Fresh sequence seeds: 130000 + trial (1..40)
% Fresh observation seeds: 150000 + 1000*trial + 10*scenario
% Random-policy seeds: observation seed + 500000 (reset for EVERY policy).
% Deterministic A is identical across trials by definition; sensing noise
% still differs. Paired comparisons use same emitter sequence and uniform
% detection-noise draws indexed by action, NOT identical detection outcomes
% for different selected channels.
%
% PRIMARY endpoints, fixed before evaluating:
%   Predictive(EM, row mass 64) - roundrobin continuity in C and D.
%   A/B contrasts, all other schedulers/metrics are secondary/exploratory.
% CI: paired two-sided Student-t, unadjusted 95%; no multiplicity correction.
% Run this once on the fresh seeds; do not tune EM on the results.
if ~exist('headlineTrials','var'), headlineTrials = 40; end
assert(headlineTrials >= 2 && headlineTrials <= 100, 'headlineTrials must be 2..100');
assert(exist('nCh6','var')==1 && nCh6==16, 'Expected nCh6=16');
assert(exist('nHopsSim6','var')==1, 'Run Part 6 before this harness');
scenarioNamesHead = {'A_Deterministic','B_Random','C_Markov','D_Persistent'};
schedulerNamesHead = {'roundrobin','random','reactive','predictive'};
nS = numel(scenarioNamesHead); nK = numel(schedulerNamesHead);
contHead = nan(nS,nK,headlineTrials);
selHead = nan(nS,nK,headlineTrials);
faHead = nan(nS,nK,headlineTrials);
effHead = nan(nS,nK,headlineTrials);
seqSeedsHead = zeros(headlineTrials,1);
detSeedsHead = zeros(nS,headlineTrials);
tStartHead = tic;
optsHead = struct('dwellPrior',0.75e-3,'adaptDwell',false, ...
    'learnMode','em','transPseudo',64/nCh6,'emEvery',100,'emIters',2);
fprintf('\n=== FRESH EM HEADLINE RE-BASELINE: %d trials, %d scenarios, %d schedulers ===\n', ...
    headlineTrials,nS,nK);
for trialHead = 1:headlineTrials
    seqSeed = 130000 + trialHead;
    seqSeedsHead(trialHead) = seqSeed;
    rng(seqSeed,'twister');
    markovT = build_structured_transition_matrix_v2(nCh6);
    pSelf = 0.50;
    persistentT = (1-pSelf)*markovT;
    persistentT(1:nCh6+1:end) = persistentT(1:nCh6+1:end) + pSelf;
    seqHead = {mod((0:nHopsSim6-1).',nCh6)+1, ...
        randi(nCh6,nHopsSim6,1), ...
        simulate_markov_chain_v2(markovT,nHopsSim6,1), ...
        simulate_markov_chain_v2(persistentT,nHopsSim6,1)};
    for siHead = 1:nS
        hopSeqHead = seqHead{siHead};
        detSeed = 150000 + 1000*trialHead + 10*siHead;
        detSeedsHead(siHead,trialHead) = detSeed;
        for kiHead = 1:nK
            % Reset global RNG: random/reactive action policies get a
            % reproducible, scenario-matched starting random stream.
            rng(detSeed + 500000,'twister');
            detStream = RandStream('mt19937ar','Seed',detSeed);
            logHead = simulate_scheduler_v2(hopSeqHead,hopDwell6, ...
                schedulerNamesHead{kiHead},retuneTime6,rxDwell6, ...
                pDetectGivenTuned6,falseAlarmProb6,nCh6,detStream,false,optsHead);
            mHead = compute_metrics_v2(logHead,hopSeqHead,hopDwell6,nCh6,retuneTime6,rxDwell6);
            contHead(siHead,kiHead,trialHead) = 100*mHead.continuity;
            selHead(siHead,kiHead,trialHead) = 100*mHead.predictionAccuracy;
            faHead(siHead,kiHead,trialHead) = 100*mHead.falseAlarmRatePerAction;
            effHead(siHead,kiHead,trialHead) = 100*mHead.sensingEfficiency;
        end
    end
    if mod(trialHead,5)==0 || trialHead==headlineTrials
        fprintf('  %d/%d trials complete (%.2f minutes elapsed)\n', ...
            trialHead,headlineTrials,toc(tStartHead)/60);
    end
end

% Explicit provenance: save per-trial raw scores BEFORE reporting findings.
headlineProtocol = struct('date','2026-10-22','seedSet','fresh 130000/150000', ...
    'learner','stream EM','rowMass',64,'emEvery',100,'emIters',2, ...
    'dwellPrior',0.75e-3,'adaptDwell',false, ...
    'primary','EM predictive minus RR on C and D', ...
    'confidence','unadjusted two-sided paired t 95%', ...
    'nChannels',nCh6,'nHops',nHopsSim6,'hopDwell',hopDwell6, ...
    'retuneTime',retuneTime6,'rxDwell',rxDwell6, ...
    'Pd',pDetectGivenTuned6,'Pfa',falseAlarmProb6);
if ~exist('projectRoot','var')
    projectRoot = fileparts(fileparts(mfilename('fullpath')));
end
save(fullfile(projectRoot,'evaluation','headline_em_rebaseline_results.mat'), ...
    'contHead','selHead','faHead','effHead','seqSeedsHead','detSeedsHead', ...
    'scenarioNamesHead','schedulerNamesHead','headlineProtocol','headlineTrials');

fprintf('\n=== HEADLINE TABLE: mean continuity %% [unadjusted 95%% CI] ===\n');
fprintf('%-19s %26s %26s %26s %26s\n','Scenario',schedulerNamesHead{:});
for siHead=1:nS
    fprintf('%-19s',strrep(scenarioNamesHead{siHead},'_',' '));
    for kiHead=1:nK
        v=squeeze(contHead(siHead,kiHead,:));
        [mu,lo,hi]=ci_headline_(v);
        fprintf(' %6.2f [%6.2f,%6.2f] ',mu,lo,hi);
    end
    fprintf('\n');
end
fprintf('\n=== PAIRED PREDICTIVE - ROUNDROBIN CONTINUITY (pp) ===\n');
for siHead=1:nS
    d=squeeze(contHead(siHead,4,:)-contHead(siHead,1,:));
    [mu,lo,hi]=ci_headline_(d);
    if lo > 0, verdict='positive';
    elseif hi < 0, verdict='negative';
    else, verdict='inconclusive'; end
    primary='secondary';
    if siHead>=3, primary='PRIMARY'; end
    fprintf('%-19s %+7.2f [%+7.2f,%+7.2f] %-13s %s\n', ...
        scenarioNamesHead{siHead},mu,lo,hi,verdict,primary);
end
fprintf('\n=== ADDITIONAL METRICS: means across trials (%%) ===\n');
for siHead=1:nS
    for kiHead=1:nK
        fprintf('%-19s %-12s selectAcc=%7.2f falseAlarm=%7.3f efficiency=%7.2f\n', ...
            scenarioNamesHead{siHead},schedulerNamesHead{kiHead}, ...
            mean(squeeze(selHead(siHead,kiHead,:)),'omitnan'), ...
            mean(squeeze(faHead(siHead,kiHead,:)),'omitnan'), ...
            mean(squeeze(effHead(siHead,kiHead,:)),'omitnan'));
    end
end
fprintf('\nResults saved to evaluation/headline_em_rebaseline_results.mat\n');

function [mu,lo,hi]=ci_headline_(x)
    x=x(isfinite(x)); n=numel(x);
    if n==0, mu=NaN; lo=NaN; hi=NaN; return; end
    mu=mean(x);
    if n<2, lo=NaN; hi=NaN; return; end
    hw=tinv(0.975,n-1)*std(x)/sqrt(n);
    lo=mu-hw; hi=mu+hw;
end
