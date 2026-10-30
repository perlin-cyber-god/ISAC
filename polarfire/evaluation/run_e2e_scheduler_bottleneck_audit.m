function report=run_e2e_scheduler_bottleneck_audit(varargin)
% Independent detector calibration followed by paired IQ scheduler ablations.
% Diagnostic oracle transition is strictly evaluation-only: it is NOT a
% candidate for deployment. A separate counterfactual active-channel bound
% is computed using the IQ bank after all policies finish.
p=inputParser;
addParameter(p,'nSeeds',3,@(x)isnumeric(x)&&isscalar(x)&&x>=2&&x<=100);
addParameter(p,'nSlots',80,@(x)isnumeric(x)&&isscalar(x)&&x>=18&&x<=2000);
addParameter(p,'baseSeed',920001,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'calPerClass',60,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'calNoise',180,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'scenarios',{'ring','iid'},@(x)iscell(x));
addParameter(p,'hopProbability',0.72,@(x)isnumeric(x)&&isscalar(x)&&x>=0&&x<=1);
parse(p,varargin{:});o=p.Results;
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
pf_e2e_memcheck(5,'deep-audit preflight');
cal=calibrate_e2e_observation_model('seed',810001,...
    'nActivePerClass',o.calPerClass,'nNoise',o.calNoise,'saveOutputs',false);
methods={'roundrobin','random','legacy_em','calibrated_em','em_lowprior',...
    'em_lowprior_eps','structured_prior','structured_learning',...
    'oracle_transition','oracle_old_sensor','ring_grid'};
ns=numel(o.scenarios);nr=ns*o.nSeeds*numel(methods);
scenario=strings(nr,1);seed=zeros(nr,1);method=strings(nr,1);
selection=zeros(nr,1);hitYield=zeros(nr,1);falseReports=zeros(nr,1);
conditionalPd=NaN(nr,1);conditionalPfa=NaN(nr,1);
negLogScore=NaN(nr,1);transitionMAE=NaN(nr,1);
oracleBound=zeros(ns*o.nSeeds,1);boundRow=0;row=0;
firstRun=struct();
for ss=1:ns
 mode=o.scenarios{ss};
 truthT=pf_e2e_truth_transition(8,mode,o.hopProbability);
 specs=pf_e2e_audit_specs(cal.schedulerPd,cal.schedulerPfa,truthT,mode);
 for z=1:o.nSeeds
  sd=o.baseSeed+(ss-1)*10000+z-1;
  fprintf('\n[DEEP] %s scene %d/%d seed %d (%d slots; 11 policies)\n',...
      mode,z,o.nSeeds,sd,o.nSlots);
  r=run_polarfire_end_to_end('seed',sd,'nSlots',o.nSlots,...
      'policySpecs',specs,'truthMode',mode,...
      'hopProbability',o.hopProbability,'makePlots',false,...
      'saveOutputs',false,'progressEvery',0,'memoryGuardGiB',5,...
      'oracleCounterfactual',true);
  boundRow=boundRow+1;oracleBound(boundRow)=r.oracleCounterfactualYield;
  if ss==1&&z==1
   firstRun.truthCh=r.truthCh;firstRun.seed=sd;
   for k=1:numel(methods)
    firstRun.(methods{k})=r.policies.(methods{k}).trace;
   end
  end
  for k=1:numel(methods)
   row=row+1;key=methods{k};q=r.policies.(key);
   scenario(row)=string(mode);seed(row)=sd;method(row)=string(key);
   selection(row)=q.selectionRate;hitYield(row)=q.hitRate;
   falseReports(row)=q.falseAlarmCount;
   conditionalPd(row)=q.conditionalPd;
   conditionalPfa(row)=q.conditionalPfa;
   if isfield(q,'trueStateNegLogLikelihood')
    negLogScore(row)=q.trueStateNegLogLikelihood;
    transitionMAE(row)=q.transitionMAE;
   end
   assert(q.selectionCount==q.hitCount+q.missedActive,...
       'Selection/detection accounting failed');
   assert(q.falseAlarmCount<=o.nSlots-q.selectionCount,...
       'False alarm accounting failed');
  end
  clear r
 end
end
trials=table(scenario,seed,method,selection,hitYield,falseReports,...
             conditionalPd,conditionalPfa,negLogScore,transitionMAE);
% Per-seed, paired differences (not independent proportions).
scenarSummary=strings(ns*numel(methods),1);methodSummary=strings(size(scenarSummary));
meanYield=zeros(size(scenarSummary));ciHalfWidth=zeros(size(scenarSummary));
meanSelect=zeros(size(scenarSummary));meanFalse=zeros(size(scenarSummary));
meanModelMAE=NaN(size(scenarSummary));idx=0;
for si=1:ns
 for k=1:numel(methods)
  idx=idx+1; mask=scenario==string(o.scenarios{si})&method==string(methods{k});
  v=hitYield(mask);scenarSummary(idx)=string(o.scenarios{si});
  methodSummary(idx)=string(methods{k});
  meanYield(idx)=mean(v);ciHalfWidth(idx)=1.96*std(v)/sqrt(numel(v));
  meanSelect(idx)=mean(selection(mask));meanFalse(idx)=mean(falseReports(mask));
  mv=transitionMAE(mask);if any(isfinite(mv)),meanModelMAE(idx)=mean(mv(isfinite(mv)));end
 end
end
summary=table(scenarSummary,methodSummary,meanYield,ciHalfWidth,...
    meanSelect,meanFalse,meanModelMAE);
outputDir=fullfile(root,'evaluation','e2e_outputs');
if ~exist(outputDir,'dir'),mkdir(outputDir);end
writetable(trials,fullfile(outputDir,'e2e_deep_audit_trials.csv'));
writetable(summary,fullfile(outputDir,'e2e_deep_audit_summary.csv'));
report=struct('options',o,'calibration',cal,'trials',trials,...
    'summary',summary,'oracleBounds',oracleBound,'representative',firstRun);
save(fullfile(outputDir,'e2e_deep_audit.mat'),'report','-v7');
fprintf('\n=== DEEP IQ SCHEDULER AUDIT ===\n');disp(summary);
for si=1:ns
 mode=string(o.scenarios{si});
 a=hitYield(scenario==mode&method=="structured_prior");
 b=hitYield(scenario==mode&method=="calibrated_em");
 c=hitYield(scenario==mode&method=="oracle_transition");
 d=hitYield(scenario==mode&method=="random");
 fprintf('%s structured-minus-calibrated %+6.2f pp | oracle-minus-random %+6.2f pp\n',...
     char(mode),100*mean(a-b),100*mean(c-d));
end
fprintf('Saved deep audit CSV/MAT. Oracle transition is a DIAGNOSTIC, not deployable.\n');
end
