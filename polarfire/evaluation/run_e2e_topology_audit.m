function report=run_e2e_topology_audit(varargin)
% Fair paired-IQ comparison of behavior-adaptive model-bank policies.
% Never use withheld truth for learning. Four contexts test generality.
p=inputParser;
addParameter(p,'nSeeds',3,@(x)isnumeric(x)&&isscalar(x)&&x>=2&&x<=100);
addParameter(p,'nSlots',100,@(x)isnumeric(x)&&isscalar(x)&&x>=18&&x<=2000);
addParameter(p,'baseSeed',971001,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'scenarios',{'ring','reverse','static','iid'},@iscell);
addParameter(p,'calPerClass',60,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'calNoise',180,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
parse(p,varargin{:});o=p.Results;
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
pf_e2e_memcheck(5,'topology audit preflight');
cal=calibrate_e2e_observation_model('seed',850021,...
 'nActivePerClass',o.calPerClass,'nNoise',o.calNoise,'saveOutputs',false);
methods={ 'roundrobin','random','legacy_em','calibrated_em',...
 'structured_prior','structured_learning','ring_grid','oracle_transition',...
 'topology_bayes','topology_eps05','topology_share01','topology_fwd_only'};
N=numel(o.scenarios)*o.nSeeds*numel(methods);
scenario=strings(N,1);seed=zeros(N,1);method=strings(N,1);
yield=zeros(N,1);selection=zeros(N,1);falseReports=zeros(N,1);
modelNLL=NaN(N,1);finalStatic=NaN(N,1);finalIID=NaN(N,1);
finalForward=NaN(N,1);finalReverse=NaN(N,1);row=0;
example=struct();
for si=1:numel(o.scenarios)
 mode=char(o.scenarios{si});
 T=pf_e2e_truth_transition(8,mode,.72);
 specs=pf_e2e_topology_specs(cal.schedulerPd,cal.schedulerPfa,T);
 assert(isequal({specs.name},methods),'Unexpected order of policies');
 for j=1:o.nSeeds
  sd=o.baseSeed+10000*(si-1)+j-1;
  fprintf('[TOPOLOGY] %-8s seed %d/%d (%d slots, %d policies)\n',...
       mode,j,o.nSeeds,o.nSlots,numel(methods));
  r=run_polarfire_end_to_end('nSlots',o.nSlots,'seed',sd,...
    'truthMode',mode,'policySpecs',specs,'progressEvery',0,...
    'saveOutputs',false,'makePlots',false,'memoryGuardGiB',5);
  for k=1:numel(methods)
   q=r.policies.(methods{k});row=row+1;
   scenario(row)=string(mode);seed(row)=sd;method(row)=string(methods{k});
   yield(row)=q.hitRate;selection(row)=q.selectionRate;
   falseReports(row)=q.falseAlarmCount;
   if isfield(q,'trueStateNegLogLikelihood')
    modelNLL(row)=q.trueStateNegLogLikelihood;
   end
   if strcmp(specs(k).kind,'topology_grid')
    fw=q.state.familyWeights;
    finalStatic(row)=fw(1);finalIID(row)=fw(2);
    finalForward(row)=fw(3);finalReverse(row)=fw(4);
    if j==1
     example.(mode).(methods{k})=q.trace.topologyFamilies;
    end
   end
   assert(q.hitCount+q.missedActive==q.selectionCount,...
       'Invalid detection accounting');
   assert(q.falseAlarmCount<=o.nSlots-q.selectionCount,...
       'False reports exceed noise-only selections');
  end
  clear r
 end
end
trials=table(scenario,seed,method,yield,selection,falseReports,...
    modelNLL,finalStatic,finalIID,finalForward,finalReverse);
K=numel(o.scenarios)*numel(methods);
summaryScenario=strings(K,1);summaryMethod=strings(K,1);
meanYield=zeros(K,1);ciHalfWidth=zeros(K,1);meanFalse=zeros(K,1);
meanNLL=NaN(K,1);idx=0;
for si=1:numel(o.scenarios)
 for k=1:numel(methods)
  idx=idx+1;mask=(scenario==string(o.scenarios{si})) & (method==string(methods{k}));
  v=yield(mask);summaryScenario(idx)=string(o.scenarios{si});
  summaryMethod(idx)=string(methods{k});
  meanYield(idx)=mean(v);ciHalfWidth(idx)=1.96*std(v)/sqrt(numel(v));
  meanFalse(idx)=mean(falseReports(mask));
  scores=modelNLL(mask);
  if any(isfinite(scores)),meanNLL(idx)=mean(scores(isfinite(scores)));end
 end
end
summary=table(summaryScenario,summaryMethod,meanYield,ciHalfWidth,meanFalse,meanNLL);
out=fullfile(root,'evaluation','e2e_outputs');
if ~exist(out,'dir'),mkdir(out);end
writetable(trials,fullfile(out,'e2e_topology_trials.csv'));
writetable(summary,fullfile(out,'e2e_topology_summary.csv'));
report=struct('options',o,'calibration',cal,'trials',trials,...
 'summary',summary,'exampleFamilyTraces',example);
save(fullfile(out,'e2e_topology_audit.mat'),'report','-v7');
fprintf('\n=== TOPOLOGY INFERENCE: PAIRED IQ RESULTS ===\n');disp(summary);
for si=1:numel(o.scenarios)
 m=scenario==string(o.scenarios{si});
 a=yield(m&method=="topology_share01");
 b=yield(m&method=="random");
 c=yield(m&method=="oracle_transition");
 fprintf('%-8s topology_share01 minus random %+6.2f pp; diagnostic oracle %+6.2f pp\n',...
     o.scenarios{si},100*mean(a-b),100*mean(c-b));
end
fprintf('NOTE: oracle_transition gets true matrix solely as a diagnostic; all topology_* policies are truth-blind.\n');
end
