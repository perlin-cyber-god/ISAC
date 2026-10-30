function report=run_e2e_snr_stress_audit(varargin)
% E2E_SNR_STRESS: paired IQ/CFAR validation under weaker target signals.
% Each SNR band is separately calibrated from held-out IQ, never evaluated
% using truth in the scheduler. Reports both selection and conditional Pd.
p=inputParser;
addParameter(p,'nSeeds',3,@(x)isnumeric(x)&&isscalar(x)&&x>=2&&x<=100);
addParameter(p,'nSlots',140,@(x)isnumeric(x)&&isscalar(x)&&x>=20&&x<=3000);
addParameter(p,'baseSeed',981000,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'scenarios',{'ring_to_static','static_to_reverse','ring_to_iid'},@iscell);
addParameter(p,'snrBands',[8 12; 0 4],@(x)isnumeric(x)&&size(x,2)==2&&...
    all(isfinite(x(:)))&&all(x(:,2)>=x(:,1))&&all(x(:)>=-40)&&all(x(:)<=80));
addParameter(p,'hopRates',0.72,@(x)isnumeric(x)&&isvector(x)&&...
    all(x>=0)&&all(x<=1));
addParameter(p,'calPerClass',60,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'calNoise',180,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
parse(p,varargin{:});o=p.Results;
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
pf_e2e_memcheck(5,'SNR stress preflight');
nBands=size(o.snrBands,1);nModes=numel(o.scenarios);nRates=numel(o.hopRates);
% Five policies (plus a deliberately misspecified sensor-likelihood control)
% share the same pre-generated IQ and have independent policy RNG streams.
N=nBands*nModes*nRates*o.nSeeds*6;
scenario=strings(N,1);snrLow=zeros(N,1);snrHigh=zeros(N,1);
hopRate=zeros(N,1);seed=zeros(N,1);method=strings(N,1);
wholeYield=zeros(N,1);preYield=zeros(N,1);postYield=zeros(N,1);
earlyYield=zeros(N,1);lateYield=zeros(N,1);
selectionRate=zeros(N,1);conditionalPd=NaN(N,1);
conditionalPfa=NaN(N,1);falseReports=zeros(N,1);
classAccuracy=NaN(N,1);meanNLL=NaN(N,1);
calibratedPd=zeros(nBands,1);calibratedPfa=zeros(nBands,1);
calClassPd=zeros(nBands,3);row=0;
for bi=1:nBands
 band=o.snrBands(bi,:);
 % Calibration stream is separate from *all* evaluation streams.
 cal=calibrate_e2e_observation_model('seed',871200+bi,...
   'signalSNRDbRange',band,'nActivePerClass',o.calPerClass,...
   'nNoise',o.calNoise,'saveOutputs',false);
 calibratedPd(bi)=cal.schedulerPd;calibratedPfa(bi)=cal.schedulerPfa;
 calClassPd(bi,:)=cal.perClassRate(:).';
 if cal.schedulerPd<=cal.schedulerPfa
  % A binary observation with Pd<=Pfa is not informative under the current
  % scheduler interface, which requires Pd>Pfa. Never invent a higher Pd.
  error('PolarFire:UninformativeDetector',...
    ['SNR [%.1f %.1f] dB: calibrated Pd %.4f <= Pfa %.4f. ',...
     'Detector calibration is uninformative here; improve sensing first.'],...
     band(1),band(2),cal.schedulerPd,cal.schedulerPfa);
 end
 allSpecs=pf_e2e_regime_specs(cal.schedulerPd,cal.schedulerPfa);
 wanted={'random','topology_bayes','topology_share01_noeps',...
   'switch01_noeps','switch03_noeps'};
 specs=allSpecs(cellfun(@(nm)find(strcmp({allSpecs.name},nm),1),wanted));
 old=specs(strcmp({specs.name},'topology_share01_noeps'));
 old.name='share01_old_sensor';old.pd=.70;old.pfa=.01;
 specs(end+1)=old;
 assert(numel(specs)==6,'Unexpected policy inventory');
 fprintf('\n[SNR STRESS] band [%.1f,%.1f] dB: calibrated Pd %.3f, Pfa %.3f\n',...
    band(1),band(2),cal.schedulerPd,cal.schedulerPfa);
 for ri=1:nRates
  rate=o.hopRates(ri);
  for si=1:nModes
   mode=char(o.scenarios{si});
   for j=1:o.nSeeds
    sd=o.baseSeed+1000000*(bi-1)+100000*(ri-1)+10000*(si-1)+j;
    fprintf('[STRESS] %s | SNR %.1f..%.1f | hop %.2f | scene %d/%d\n',...
        mode,band(1),band(2),rate,j,o.nSeeds);
    r=run_polarfire_end_to_end('nSlots',o.nSlots,'seed',sd,...
      'signalSNRDbRange',band,'hopProbability',rate,'truthMode',mode,...
      'policySpecs',specs,'progressEvery',0,'saveOutputs',false,...
      'makePlots',false,'memoryGuardGiB',5);
    assert(all(r.truthSNRDb>=band(1)-eps) && ...
      all(r.truthSNRDb<=band(2)+eps),'True SNR outside requested band');
    sw=r.truthSwitchSlot;
    assert(sw>1 && sw<=o.nSlots,'Expected a valid regime boundary');
    earlyEnd=sw+floor((o.nSlots-sw+1)/2)-1;
    for k=1:numel(specs)
     name=specs(k).name;q=r.policies.(name);row=row+1;
     x=q.trace.trueHit;
     scenario(row)=string(mode);snrLow(row)=band(1);snrHigh(row)=band(2);
     hopRate(row)=rate;seed(row)=sd;method(row)=string(name);
     wholeYield(row)=mean(x);preYield(row)=mean(x(1:sw-1));
     postYield(row)=mean(x(sw:end));earlyYield(row)=mean(x(sw:earlyEnd));
     lateYield(row)=mean(x(earlyEnd+1:end));
     selectionRate(row)=q.selectionRate;
     falseReports(row)=q.falseAlarmCount;
     classAccuracy(row)=q.conditionalClassAccuracy;
     if q.selectionCount>0,conditionalPd(row)=q.conditionalPd;end
     if q.selectionCount<o.nSlots,conditionalPfa(row)=q.conditionalPfa;end
     if isfield(q,'trueStateNegLogLikelihood')
      meanNLL(row)=q.trueStateNegLogLikelihood;
     end
     assert(q.hitCount+q.missedActive==q.selectionCount);
     assert(q.falseAlarmCount<=o.nSlots-q.selectionCount);
     assert(q.hitRate<=q.selectionRate+1e-12);
    end
    clear r
   end
  end
 end
end
assert(row==N,'Result preallocation mismatch');
trials=table(scenario,snrLow,snrHigh,hopRate,seed,method,...
 wholeYield,preYield,postYield,earlyYield,lateYield,selectionRate,...
 conditionalPd,conditionalPfa,falseReports,classAccuracy,meanNLL);
S=nBands*nModes*nRates*6;
summaryScenario=strings(S,1);summaryMethod=strings(S,1);
summaryLow=zeros(S,1);summaryHigh=zeros(S,1);summaryHop=zeros(S,1);
meanWhole=zeros(S,1);meanPre=zeros(S,1);meanPost=zeros(S,1);
meanEarly=zeros(S,1);meanLate=zeros(S,1);
meanSelected=zeros(S,1);meanConditionalPd=NaN(S,1);
meanConditionalPfa=NaN(S,1);meanFalse=zeros(S,1);
ciPost95=zeros(S,1);row=0;
for bi=1:nBands
 band=o.snrBands(bi,:);
 for ri=1:nRates
  for si=1:nModes
   mode=string(o.scenarios{si});
   for k=1:6
    row=row+1;name=string(wanted_name_(k));
    mask=scenario==mode & snrLow==band(1) & snrHigh==band(2) &...
      hopRate==o.hopRates(ri) & method==name;
    assert(sum(mask)==o.nSeeds,'Missing runs for a configuration');
    summaryScenario(row)=mode;summaryMethod(row)=name;
    summaryLow(row)=band(1);summaryHigh(row)=band(2);
    summaryHop(row)=o.hopRates(ri);
    meanWhole(row)=mean(wholeYield(mask));meanPre(row)=mean(preYield(mask));
    meanPost(row)=mean(postYield(mask));meanEarly(row)=mean(earlyYield(mask));
    meanLate(row)=mean(lateYield(mask));meanSelected(row)=mean(selectionRate(mask));
    v=conditionalPd(mask);v=v(~isnan(v));
    if ~isempty(v),meanConditionalPd(row)=mean(v);end
    v=conditionalPfa(mask);v=v(~isnan(v));
    if ~isempty(v),meanConditionalPfa(row)=mean(v);end
    meanFalse(row)=mean(falseReports(mask));
    ciPost95(row)=1.96*std(postYield(mask))/sqrt(o.nSeeds);
   end
  end
 end
end
assert(row==S);
summary=table(summaryScenario,summaryMethod,summaryLow,summaryHigh,...
 summaryHop,meanWhole,meanPre,meanPost,meanEarly,meanLate,...
 meanSelected,meanConditionalPd,meanConditionalPfa,meanFalse,ciPost95);
out=fullfile(root,'evaluation','e2e_outputs');if ~exist(out,'dir'),mkdir(out);end
writetable(trials,fullfile(out,'e2e_snr_stress_trials.csv'));
writetable(summary,fullfile(out,'e2e_snr_stress_summary.csv'));
report=struct('options',o,'trials',trials,'summary',summary,...
 'calibrationPd',calibratedPd,'calibrationPfa',calibratedPfa,...
 'calibrationClassPd',calClassPd);
save(fullfile(out,'e2e_snr_stress.mat'),'report','-v7');
fprintf('\n=== IQ SNR ROBUSTNESS: phase-specific means ===\n');
disp(summary(:,{'summaryScenario','summaryMethod','summaryLow',...
 'summaryHigh','summaryHop','meanPost','meanSelected',...
 'meanConditionalPd','meanConditionalPfa'}));
fprintf('NOTE: No oracle policy; each scheduler receives only observed IQ/CFAR bits.\n');
fprintf('NOTE: CI95 normal approximation is descriptive for small seed counts.\n');
end

function name=wanted_name_(k)
names={'random','topology_bayes','topology_share01_noeps',...
       'switch01_noeps','switch03_noeps','share01_old_sensor'};
name=names{k};
end
