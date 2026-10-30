function report=run_e2e_regime_change_audit(varargin)
% Regime switch IQ test. Truth and switch boundary used ONLY in evaluation.
% Filter state/observations are entirely causal. No oracle-transition policy.
p=inputParser;
addParameter(p,'nSeeds',3,@(x)isnumeric(x)&&isscalar(x)&&x>=2&&x<=100);
addParameter(p,'nSlots',140,@(x)isnumeric(x)&&isscalar(x)&&x>=20&&x<=2000);
addParameter(p,'baseSeed',983100,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'scenarios',{'ring_to_static','reverse_to_ring',...
 'static_to_reverse','ring_to_iid'},@iscell);
addParameter(p,'calPerClass',60,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'calNoise',180,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
parse(p,varargin{:});o=p.Results;
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
pf_e2e_memcheck(5,'regime-switch audit preflight');
cal=calibrate_e2e_observation_model('seed',853391,...
 'nActivePerClass',o.calPerClass,'nNoise',o.calNoise,'saveOutputs',false);
specs=pf_e2e_regime_specs(cal.schedulerPd,cal.schedulerPfa);
methods={specs.name};nM=numel(methods);
R=numel(o.scenarios)*o.nSeeds*nM;
scenario=strings(R,1);seed=zeros(R,1);method=strings(R,1);
wholeYield=zeros(R,1);preYield=zeros(R,1);postYield=zeros(R,1);
postEarly=zeros(R,1);postLate=zeros(R,1);
falseReports=zeros(R,1);finalStatic=NaN(R,1);finalIID=NaN(R,1);
finalForward=NaN(R,1);finalReverse=NaN(R,1);
meanNLL=NaN(R,1);row=0;
example=struct();
for si=1:numel(o.scenarios)
 mode=char(o.scenarios{si});
 for j=1:o.nSeeds
  sd=o.baseSeed+10000*(si-1)+j-1;
  fprintf('[REGIME] %-20s seed %d/%d (%d slots, %d policies)\n',...
      mode,j,o.nSeeds,o.nSlots,nM);
  r=run_polarfire_end_to_end('nSlots',o.nSlots,'seed',sd,...
    'truthMode',mode,'policySpecs',specs,'progressEvery',0,...
    'saveOutputs',false,'makePlots',false,'memoryGuardGiB',5);
  tSwitch=r.truthSwitchSlot;
  assert(tSwitch>=2 && tSwitch<=o.nSlots);
  pre=1:tSwitch-1;post=tSwitch:o.nSlots;
  midpoint=tSwitch+floor(numel(post)/2);
  early=tSwitch:midpoint-1;late=midpoint:o.nSlots;
  for k=1:nM
   q=r.policies.(methods{k});row=row+1;
   scenario(row)=string(mode);seed(row)=sd;method(row)=string(methods{k});
   x=q.trace.trueHit;
   wholeYield(row)=mean(x);preYield(row)=mean(x(pre));
   postYield(row)=mean(x(post));postEarly(row)=mean(x(early));
   postLate(row)=mean(x(late));falseReports(row)=q.falseAlarmCount;
   if isfield(q,'trueStateNegLogLikelihood')
    meanNLL(row)=q.trueStateNegLogLikelihood;
   end
   if isfield(q.state,'familyWeights')
    fw=q.state.familyWeights;
    finalStatic(row)=fw(1);finalIID(row)=fw(2);
    finalForward(row)=fw(3);finalReverse(row)=fw(4);
    if j==1,example.(mode).(methods{k})=q.trace.topologyFamilies;end
   end
   assert(q.hitCount+q.missedActive==q.selectionCount,...
       'Active-slot detection accounting invalid');
   assert(q.falseAlarmCount<=o.nSlots-q.selectionCount,...
       'False-report accounting invalid');
  end
  clear r
 end
end
trials=table(scenario,seed,method,wholeYield,preYield,postYield,...
 postEarly,postLate,falseReports,meanNLL,finalStatic,finalIID,...
 finalForward,finalReverse);
K=numel(o.scenarios)*nM;
summaryScenario=strings(K,1);summaryMethod=strings(K,1);
meanWhole=zeros(K,1);meanPre=zeros(K,1);meanPost=zeros(K,1);
meanPostEarly=zeros(K,1);meanPostLate=zeros(K,1);
postCI95=zeros(K,1);idx=0;
for si=1:numel(o.scenarios)
 for k=1:nM
  idx=idx+1;
  mask=scenario==string(o.scenarios{si}) & method==string(methods{k});
  summaryScenario(idx)=string(o.scenarios{si});summaryMethod(idx)=string(methods{k});
  meanWhole(idx)=mean(wholeYield(mask));meanPre(idx)=mean(preYield(mask));
  v=postYield(mask);meanPost(idx)=mean(v);
  meanPostEarly(idx)=mean(postEarly(mask));meanPostLate(idx)=mean(postLate(mask));
  postCI95(idx)=1.96*std(v)/sqrt(numel(v));
 end
end
summary=table(summaryScenario,summaryMethod,meanWhole,meanPre,...
 meanPost,meanPostEarly,meanPostLate,postCI95);
out=fullfile(root,'evaluation','e2e_outputs');
if ~exist(out,'dir'),mkdir(out);end
writetable(trials,fullfile(out,'e2e_regime_change_trials.csv'));
writetable(summary,fullfile(out,'e2e_regime_change_summary.csv'));
report=struct('options',o,'calibration',cal,'trials',trials,...
 'summary',summary,'familyTraces',example,'policySpecs',specs);
save(fullfile(out,'e2e_regime_change.mat'),'report','-v7');
fprintf('\n=== REGIME SWITCH IQ AUDIT (3-phase yields: pre/early-post/late-post) ===\n');
disp(summary);
for si=1:numel(o.scenarios)
 m=scenario==string(o.scenarios{si});
 a=postYield(m & method=="switch01_noeps");
 b=postYield(m & method=="topology_share01_noeps");
 c=postYield(m & method=="topology_bayes");
 fprintf('%-20s exact-switch minus weight-share %+6.2f pp; minus no-share %+6.2f pp\n',...
   o.scenarios{si},100*mean(a-b),100*mean(a-c));
end
fprintf('IMPORTANT: switch boundary is evaluation-only; no learner receives it.\n');
fprintf('Independent scenes and paired IQ; uncertainty is descriptive, not proof of generality.\n');
end
