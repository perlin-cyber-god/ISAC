function result=run_polarfire_end_to_end(varargin)
% POLARFIRE END-TO-END V1: independent signal simulation -> observed IQ ->
% STFT -> OS-CFAR -> temporal event reconstruction -> classification ->
% scheduler_update_v2(observedDetection) -> next channel decision.
% All policies access identical pre-generated IQ for (slot,channel).
% Ground truth is used ONLY for evaluation AFTER observation/update.
% Example: result=run_polarfire_end_to_end('nSlots',120,'seed',20261024);
p=inputParser;
addParameter(p,'nSlots',120,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'seed',20261024,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'makePlots',true,@islogical);
addParameter(p,'schedulerPd',0.70,@(x)isnumeric(x)&&isscalar(x)&&x>0&&x<1);
addParameter(p,'schedulerPfa',0.01,@(x)isnumeric(x)&&isscalar(x)&&x>0&&x<1);
addParameter(p,'memoryGuardGiB',4,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'progressEvery',5,@(x)isnumeric(x)&&isscalar(x)&&x>=0);
addParameter(p,'saveOutputs',true,@(x)islogical(x)&&isscalar(x));
addParameter(p,'policySpecs',[],@(x)isempty(x)||isstruct(x));
addParameter(p,'hopProbability',0.72,@(x)isnumeric(x)&&isscalar(x)&&x>=0&&x<=1);
addParameter(p,'signalSNRDbRange',[8 12],@(x)isnumeric(x)&&numel(x)==2&&...
    all(isfinite(x))&&x(2)>=x(1)&&all(x>=-40)&&all(x<=80));
addParameter(p,'truthMode','ring',@(x)ischar(x)||isstring(x));
addParameter(p,'oracleCounterfactual',false,@(x)islogical(x)&&isscalar(x));
parse(p,varargin{:}); cfg=p.Results;
projectRoot=fileparts(mfilename('fullpath'));addpath(genpath(projectRoot));
pf_e2e_memcheck(cfg.memoryGuardGiB,'startup');
fprintf('[E2E] Starting %d slots. This is a bounded synthetic benchmark, not a full RF deployment.\n',cfg.nSlots);
rng(cfg.seed,'twister');
Fs=1e6; sigma2=1; N=1536; nCh=8; stepTime=2e-3;
truthMode=char(cfg.truthMode);
% Composite modes change transition laws halfway through the run. Their
% schedule is withheld from every scheduler and used solely by the simulator.
[truthSchedule,switchSlot,~]=pf_e2e_regime_schedule(truthMode,cfg.nSlots);
if switchSlot==0
 Ttruth=pf_e2e_truth_transition(nCh,truthMode,cfg.hopProbability);
else
 % A single transition matrix is not defined under a regime change.
 Ttruth=NaN(nCh);
end
opts=struct('fftLen',256,'guard',5,'refSide',6,'pfa',1e-3,'minCells',4);
classNames={'WiFi-like','Hopping-tone','Drone-ctrl-like'};
% Train using independent synthetic scenes. Training uses true class only here,
% never the evaluation trajectory or the scheduler's hidden states.
X=[];Y={};
for k=1:3
 for tr=1:36
  dur=(0.85+0.35*rand)*1e-3; snr=5+10*rand; f=(rand-0.5)*280e3;
  switch k
   case 1, clean=make_wifi_like(Fs,dur,(240+130*rand)*1e3,snr,sigma2);
   case 2, clean=make_hopping_tone(Fs,dur,f,snr,sigma2);
   case 3, clean=make_drone_ctrl_like(Fs,dur,f,5e3,snr,sigma2);
  end
  noisy=clean+sqrt(sigma2/2)*(randn(size(clean))+1j*randn(size(clean)));
  X(end+1,:)=extract_features_from_burst(noisy,Fs,256,hann(256),sum(hann(256).^2)); %#ok<AGROW>
  Y{end+1,1}=classNames{k}; %#ok<AGROW>
 end
end
trainSeedState=rng; %#ok<NASGU>
fprintf('[E2E] Feature generation complete: %d x %d samples.\n',size(X,1),size(X,2));
pf_e2e_memcheck(cfg.memoryGuardGiB,'after feature generation');
model=fitctree(X,categorical(Y),'MaxNumSplits',10);
clear X Y noisy clean
pf_e2e_memcheck(cfg.memoryGuardGiB,'after classifier training');
% Truth: one active channel each slot, Markov hopping; fixed across policies.
truthCh=zeros(cfg.nSlots,1);truthClass=zeros(cfg.nSlots,1);
truthCh(1)=randi(nCh);
for s=1:cfg.nSlots
 if s>1
  stateMode=truthSchedule{s};
  switch stateMode
   case 'ring'
    if rand<cfg.hopProbability,truthCh(s)=mod(truthCh(s-1),nCh)+1;
    else,truthCh(s)=truthCh(s-1);end
   case 'reverse'
    if rand<cfg.hopProbability,truthCh(s)=mod(truthCh(s-1)-2,nCh)+1;
    else,truthCh(s)=truthCh(s-1);end
   case 'iid',truthCh(s)=randi(nCh);
   case 'static',truthCh(s)=truthCh(s-1);
   otherwise,error('Unknown schedule mode');
  end
 end
 truthClass(s)=randi(3);
end
% Paired IQ bank is generated once. Policies MUST NOT see hidden truthCh.
iqBank=cell(cfg.nSlots,nCh);
% Evaluation-only true SNR. This is never available to a policy.
truthSNRDb=NaN(cfg.nSlots,1);
for s=1:cfg.nSlots
 for ch=1:nCh
  % Draw for EVERY (slot,channel), preserving paired RNG and the legacy
  % [8,12] dB stream when the default range is selected.
  snrDb=cfg.signalSNRDbRange(1)+diff(cfg.signalSNRDbRange)*rand;
  if ch==truthCh(s),truthSNRDb(s)=snrDb;end
  iqBank{s,ch}=pf_e2e_generate_record(Fs,sigma2,N,ch==truthCh(s), ...
     truthClass(s),snrDb,(rand-0.5)*280e3);
 end
end
pf_e2e_memcheck(cfg.memoryGuardGiB,'after IQ bank construction');
if isempty(cfg.policySpecs)
 kinds={'roundrobin','random','predictive'};
 specs=[];
else
 specs=cfg.policySpecs;
 kinds={specs.name};
 assert(numel(unique(kinds))==numel(kinds),'Policy names must be unique');
 assert(all(cellfun(@isvarname,kinds)),'Invalid MATLAB policy name');
end
policies=struct();
for m=1:numel(kinds)
 kind=kinds{m};
 if ~isempty(specs)
  % Decouple each policy's random stream from evaluation-list order.
  streamSeed=mod(double(cfg.seed)+17*sum(double(kind).*(1:numel(kind))),2^32-1);
  rng(streamSeed,'twister');
 end
 if isempty(specs)
  st=scheduler_init_v2(kind,nCh,cfg.schedulerPd,cfg.schedulerPfa,0.75e-3,false,true,[],64/nCh);
  st.emEvery=40;st.emIters=2;
 else
  spec=specs(m);
  if strcmp(spec.kind,'ring_grid')
   st=pf_e2e_grid_init(nCh,spec.pd,spec.pfa,spec.exploreWeight);
  elseif strcmp(spec.kind,'topology_grid')
   st=pf_e2e_topology_init(nCh,spec.pd,spec.pfa,...
      spec.exploreWeight,spec.fixedShare,spec.reverseEnabled);
  elseif strcmp(spec.kind,'topology_switch')
   st=pf_e2e_switch_init(nCh,spec.pd,spec.pfa,...
      spec.exploreWeight,spec.fixedShare,spec.reverseEnabled);
  else
   st=scheduler_init_v2(spec.kind,nCh,spec.pd,spec.pfa,spec.dwell,false,...
       spec.learn,spec.T,spec.pseudo,spec.exploreMode,spec.exploreWeight);
   st.emEvery=spec.emEvery;st.emIters=spec.emIters;
  end
  if isfield(spec,'priorCounts') && ~isempty(spec.priorCounts)
   assert(all(size(spec.priorCounts)==[nCh nCh]),'Prior matrix size mismatch');
   assert(all(spec.priorCounts(:)>0),'Pseudocounts must be strictly positive');
   st.priorCounts=spec.priorCounts;
   st.transitionCounts=spec.priorCounts;
   if isempty(spec.T),st.transitionProb=normalize_rows_v2(spec.priorCounts);end
  end
 end
 log=struct('chosenCh',zeros(cfg.nSlots,1),'observed',false(cfg.nSlots,1),...
 'trueHit',false(cfg.nSlots,1),'falseAlarm',false(cfg.nSlots,1),...
 'selectedActive',false(cfg.nSlots,1),...
 'correctClass',false(cfg.nSlots,1),'nEvents',zeros(cfg.nSlots,1),...
 'prediction',false(cfg.nSlots,1),...
 'priorTrueProb',NaN(cfg.nSlots,1),'priorEntropy',NaN(cfg.nSlots,1),...
 'topologyFamilies',NaN(cfg.nSlots,4));
 for s=1:cfg.nSlots
  if cfg.progressEvery>0 && (s==1 || mod(s,cfg.progressEvery)==0)
    fprintf('[E2E] %s slot %d/%d\n',kind,s,cfg.nSlots);
    pf_e2e_memcheck(cfg.memoryGuardGiB,sprintf('%s slot %d',kind,s));
  end
  tNow=(s-1)*stepTime;
  if strcmp(st.kind,'topology_switch')
   [ch,isPred,st]=pf_e2e_switch_choose(st,tNow,0,stepTime);
  elseif strcmp(st.kind,'topology_grid')
   [ch,isPred,st]=pf_e2e_topology_choose(st,tNow,0,stepTime);
  elseif strcmp(st.kind,'ring_grid')
   [ch,isPred,st]=pf_e2e_grid_choose(st,tNow,0,stepTime);
  else
   [ch,isPred,st]=scheduler_choose_v2(st,tNow,0,stepTime);
  end
  % Diagnostic only: score predictions against withheld ground truth.
  % This cannot affect sensing decisions or Bayes updates.
  if strcmp(st.kind,'predictive') || strcmp(st.kind,'ring_grid') || strcmp(st.kind,'topology_grid') || strcmp(st.kind,'topology_switch')
   log.priorTrueProb(s)=st.belief(truthCh(s));
   log.priorEntropy(s)=-sum(st.belief.*builtin('log',max(st.belief,realmin)));
  end
  observed=pf_e2e_observe(iqBank{s,ch},Fs,model,opts);
  tSense=tNow+stepTime/2;
  % No ground truth is available to any scheduler routine.
  if strcmp(st.kind,'topology_switch')
   st=pf_e2e_switch_update(st,ch,tSense,observed.detected);
   log.topologyFamilies(s,:)=st.familyWeights;
  elseif strcmp(st.kind,'topology_grid')
   st=pf_e2e_topology_update(st,ch,tSense,observed.detected);
   log.topologyFamilies(s,:)=st.familyWeights;
  elseif strcmp(st.kind,'ring_grid')
   st=pf_e2e_grid_update(st,ch,tSense,observed.detected);
  else
   st=scheduler_update_v2(st,ch,tSense,observed.detected);
  end
  log.chosenCh(s)=ch;log.observed(s)=observed.detected;
  log.selectedActive(s)=(ch==truthCh(s));
  log.trueHit(s)=observed.detected && ch==truthCh(s);
  log.falseAlarm(s)=observed.detected && ch~=truthCh(s);
  log.nEvents(s)=observed.nEvents;
  log.prediction(s)=isPred;
  if log.trueHit(s) && ~isempty(observed.classes)
   log.correctClass(s)=any(strcmp(observed.classes,classNames{truthClass(s)}));
  end
 end
 policies.(kind).trace=log;
 policies.(kind).state=st;
 policies.(kind).selectionRate=mean(log.selectedActive);
 policies.(kind).selectionCount=sum(log.selectedActive);
 policies.(kind).conditionalPd=sum(log.trueHit)/max(1,sum(log.selectedActive));
 policies.(kind).conditionalPfa=sum(log.falseAlarm)/max(1,sum(~log.selectedActive));
 policies.(kind).missedActive=sum(log.selectedActive & ~log.observed);
 policies.(kind).hitRate=mean(log.trueHit);
 policies.(kind).falseAlarmRate=mean(log.falseAlarm);
 policies.(kind).conditionalClassAccuracy=sum(log.correctClass)/max(1,sum(log.trueHit));
 policies.(kind).hitCount=sum(log.trueHit);
 policies.(kind).falseAlarmCount=sum(log.falseAlarm);
 if strcmp(st.kind,'predictive') || strcmp(st.kind,'ring_grid') || strcmp(st.kind,'topology_grid') || strcmp(st.kind,'topology_switch')
  policies.(kind).trueStateNegLogLikelihood=mean(-builtin('log',max(log.priorTrueProb,realmin)));
  policies.(kind).meanPriorEntropy=mean(log.priorEntropy);
  policies.(kind).transitionMAE=mean(abs(st.transitionProb(:)-Ttruth(:)));
 end
 fprintf('%-11s hits %3d/%d (%.1f%%) | false reports %3d | correct class among hits %.1f%%\n', ...
    kind,sum(log.trueHit),cfg.nSlots,100*mean(log.trueHit),sum(log.falseAlarm), ...
    100*policies.(kind).conditionalClassAccuracy);
end
oracleHit=NaN;
if cfg.oracleCounterfactual
 oracleHit=0;
 for s=1:cfg.nSlots
  oracleHit=oracleHit+double(pf_e2e_detect_only(iqBank{s,truthCh(s)},Fs,opts));
 end
 oracleHit=oracleHit/cfg.nSlots;
 fprintf('[ORACLE EVALUATION ONLY] active-channel detector yield %.1f%%\n',100*oracleHit);
end
result=struct('config',cfg,'Fs',Fs,'nCh',nCh,'stepTime',stepTime,...
 'truthCh',truthCh,'truthClass',truthClass,'truthSNRDb',truthSNRDb,...
 'truthTransition',Ttruth,...
 'truthModeSchedule',{truthSchedule},'truthSwitchSlot',switchSlot,...
 'oracleCounterfactualYield',oracleHit,'policies',policies,...
 'classifier',model,'classNames',{classNames},'options',opts);
outDir=fullfile(projectRoot,'evaluation','e2e_outputs');
if ~exist(outDir,'dir'),mkdir(outDir);end
if cfg.saveOutputs
 save(fullfile(outDir,'polarfire_e2e_v1_results.mat'),'result','-v7');
end
nMethods=numel(kinds);
method=string(kinds(:)); hitCount=zeros(nMethods,1);falseCount=zeros(nMethods,1);
classAccuracy=zeros(nMethods,1);
for m=1:nMethods
 q=policies.(kinds{m});hitCount(m)=q.hitCount;falseCount(m)=q.falseAlarmCount;
 classAccuracy(m)=q.conditionalClassAccuracy;
end
summary=table(method,hitCount,falseCount,classAccuracy);
if cfg.saveOutputs
 writetable(summary,fullfile(outDir,'polarfire_e2e_v1_summary.csv'));
end
if cfg.makePlots && cfg.saveOutputs
 fig=figure('Visible','off','Name','PolarFire E2E actual IQ sensing');
 subplot(2,1,1);
 plot((1:cfg.nSlots),truthCh,'k-','LineWidth',1.3);hold on;
 if isfield(policies,'predictive')
  plot((1:cfg.nSlots),policies.predictive.trace.chosenCh,'.');
  legend('Actual active channel (evaluation only)','Predictive choice','Location','best');
 else
  legend('Actual active channel (evaluation only)','Location','best');
 end
 ylabel('Channel');xlabel('Sensing slot');
 title('Truth versus receiver tuning');grid on;
 subplot(2,1,2);
 bar([hitCount falseCount]);set(gca,'XTickLabel',kinds);ylabel('Number of sensing slots');
 legend('True detection','False report');title('Paired IQ end-to-end scheduler comparison');grid on;
 saveas(fig,fullfile(outDir,'polarfire_e2e_v1.png'));close(fig);
end
if cfg.saveOutputs
 fprintf('Saved e2e_outputs/polarfire_e2e_v1_results.mat, summary.csv and optional plot.\n');
end
fprintf('LIMITATIONS: one emitter per time slot; generic synthetic waveforms; scheduler Pd/Pfa assumed; classification not independently calibrated; no RF demixing.\n');
end
