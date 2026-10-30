function report = run_e2e_multiseed_validation(varargin)
% Paired-seed, memory-bounded PolarFire end-to-end scheduler comparison.
% Usage: report=run_e2e_multiseed_validation('nSeeds',5,'nSlots',120);
% Each seed regenerates its own scene, but all policies share paired IQ.
% Does NOT alter scheduler parameters, classifier, or detection thresholds.
pr=inputParser;
addParameter(pr,'nSeeds',5,@(x)isnumeric(x)&&isscalar(x)&&x>=2&&x<=50&&x==floor(x));
addParameter(pr,'nSlots',120,@(x)isnumeric(x)&&isscalar(x)&&x>=18&&x<=2000&&x==floor(x));
addParameter(pr,'baseSeed',701001,@(x)isnumeric(x)&&isscalar(x));
parse(pr,varargin{:}); o=pr.Results;
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
methods={'roundrobin','random','predictive'};
rows=o.nSeeds*3;
seed=zeros(rows,1); method=strings(rows,1);
selectionRate=zeros(rows,1); detectionYield=zeros(rows,1);
conditionalPd=nan(rows,1); conditionalPfa=nan(rows,1);
falseCount=zeros(rows,1); classifiedCorrect=nan(rows,1);
selectionCount=zeros(rows,1); detectionCount=zeros(rows,1);
for i=1:o.nSeeds
  thisSeed=o.baseSeed+i-1;
  fprintf('\n[E2E MULTISEED] seed %d (%d/%d); slots %d\n',thisSeed,i,o.nSeeds,o.nSlots);
  r=run_polarfire_end_to_end('seed',thisSeed,'nSlots',o.nSlots,...
        'makePlots',false,'saveOutputs',false,'progressEvery',0,'memoryGuardGiB',5);
  for j=1:3
    k=(i-1)*3+j; q=r.policies.(methods{j}); t=q.trace;
    assert(all(~t.trueHit | t.selectedActive),'A true hit must select an active channel');
    assert(all(~t.falseAlarm | ~t.selectedActive),'A false alarm must select an inactive channel');
    assert(all(t.trueHit== (t.selectedActive & t.observed)),'True-hit conservation failure');
    assert(all(t.falseAlarm== (~t.selectedActive & t.observed)),'False-report conservation failure');
    assert(sum(t.trueHit)+sum(t.selectedActive & ~t.observed)==sum(t.selectedActive),'Active selection accounting failed');
    assert(sum(t.falseAlarm)+sum(~t.selectedActive & ~t.observed)==sum(~t.selectedActive),'Inactive selection accounting failed');
    assert(all(~t.correctClass | t.trueHit),'Cannot score class-correct absent a true hit');
    seed(k)=thisSeed; method(k)=string(methods{j});
    selectionRate(k)=mean(t.selectedActive); detectionYield(k)=mean(t.trueHit);
    selectionCount(k)=sum(t.selectedActive);detectionCount(k)=sum(t.trueHit);
    falseCount(k)=sum(t.falseAlarm);
    if any(t.selectedActive),conditionalPd(k)=mean(t.observed(t.selectedActive));end
    if any(~t.selectedActive),conditionalPfa(k)=mean(t.observed(~t.selectedActive));end
    if any(t.trueHit),classifiedCorrect(k)=mean(t.correctClass(t.trueHit));end
    fprintf('  %-11s active selection %5.1f%%; detection yield %5.1f%%; Pd|active %5.1f%%; Pfa|inactive %5.1f%%\n',...
      methods{j},100*selectionRate(k),100*detectionYield(k),100*conditionalPd(k),100*conditionalPfa(k));
  end
  clear r
end
trials=table(seed,method,selectionRate,detectionYield,selectionCount,detectionCount,...
  conditionalPd,conditionalPfa,falseCount,classifiedCorrect);
summary=table(strings(3,1),zeros(3,1),zeros(3,1),zeros(3,1),zeros(3,1),...
  'VariableNames',{'method','meanSelection','meanYield','meanPdSelected','meanPfaUnselected'});
for j=1:3
  idx=method==string(methods{j});summary.method(j)=string(methods{j});
  summary.meanSelection(j)=mean(selectionRate(idx));
  summary.meanYield(j)=mean(detectionYield(idx));
  summary.meanPdSelected(j)=mean(conditionalPd(idx),'omitnan');
  summary.meanPfaUnselected(j)=mean(conditionalPfa(idx),'omitnan');
end
% Identical scene seeds across policies. Compute paired seed differences.
yieldMat=reshape(detectionYield,3,o.nSeeds)';
selectMat=reshape(selectionRate,3,o.nSeeds)';
diffYieldPredRR=yieldMat(:,3)-yieldMat(:,1);
diffYieldPredRandom=yieldMat(:,3)-yieldMat(:,2);
% Normal approx confidence interval over independent scene-seed differences.
% Descriptive only for small nSeeds, not a formal hypothesis test.
ciRR=local_ci(diffYieldPredRR);ciRandom=local_ci(diffYieldPredRandom);
report=struct('config',o,'trials',trials,'summary',summary,...
  'pairedYieldPredictiveMinusRoundrobin',diffYieldPredRR,...
  'pairedYieldPredictiveMinusRandom',diffYieldPredRandom,...
  'pairedSelectionPredictiveMinusRoundrobin',selectMat(:,3)-selectMat(:,1),...
  'ci95YieldPredictiveMinusRoundrobin',ciRR,'ci95YieldPredictiveMinusRandom',ciRandom);
outDir=fullfile(root,'evaluation','e2e_outputs');if ~exist(outDir,'dir'),mkdir(outDir);end
writetable(trials,fullfile(outDir,'e2e_multiseed_trials.csv'));
writetable(summary,fullfile(outDir,'e2e_multiseed_summary.csv'));
save(fullfile(outDir,'e2e_multiseed_results.mat'),'report','-v7');
fprintf('\n=== END-TO-END PAIRED SEED VALIDATION (%d seeds, %d slots) ===\n',o.nSeeds,o.nSlots);
disp(summary);
fprintf('Predictive - roundrobin detection yield = %+.2f pp; descriptive CI95 [%+.2f,%+.2f] pp\n',...
  100*mean(diffYieldPredRR),100*ciRR(1),100*ciRR(2));
fprintf('Predictive - random detection yield = %+.2f pp; descriptive CI95 [%+.2f,%+.2f] pp\n',...
  100*mean(diffYieldPredRandom),100*ciRandom(1),100*ciRandom(2));
fprintf('Saved e2e_outputs/e2e_multiseed_{trials.csv,summary.csv,results.mat}\n');
fprintf('LIMITATIONS: independent scene seeds, fixed signal model, uncalibrated Bayesian Pd/Pfa, no multi-emitter scenes.\n');
end
function ci=local_ci(x)
n=numel(x);a=mean(x);if n<2,ci=[NaN NaN];else
  m=1.96*std(x)/sqrt(n);ci=[a-m a+m];end
end
