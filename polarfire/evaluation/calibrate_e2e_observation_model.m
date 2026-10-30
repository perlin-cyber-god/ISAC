function cal = calibrate_e2e_observation_model(varargin)
% Calibrate E2E binary detector on independent IQ recordings (not scheduler trajectories).
% Estimates are smoothed only for filter use, not for reported empirical rates.
p=inputParser;
addParameter(p,'nActivePerClass',120,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'nNoise',360,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'seed',810001,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'signalSNRDbRange',[8 12],@(x)isnumeric(x)&&numel(x)==2&&...
    all(isfinite(x))&&x(2)>=x(1)&&all(x>=-40)&&all(x<=80));
addParameter(p,'saveOutputs',true,@islogical);
parse(p,varargin{:}); o=p.Results;
root=fileparts(fileparts(mfilename('fullpath'))); addpath(genpath(root));
rng(o.seed,'twister'); Fs=1e6; sigma2=1; N=1536;
opts=struct('fftLen',256,'guard',5,'refSide',6,'pfa',1e-3,'minCells',4);
classHit=zeros(3,1);
for k=1:3
    for j=1:o.nActivePerClass
        x=pf_e2e_generate_record(Fs,sigma2,N,true,k,o.signalSNRDbRange(1)+diff(o.signalSNRDbRange)*rand,...
            (rand-0.5)*280e3);
        classHit(k)=classHit(k)+pf_e2e_detect_only(x,Fs,opts);
    end
end
falseCount=0;
for j=1:o.nNoise
    x=pf_e2e_generate_record(Fs,sigma2,N,false,1,10,0);
    falseCount=falseCount+pf_e2e_detect_only(x,Fs,opts);
end
nActive=3*o.nActivePerClass; nNoise=o.nNoise;
cal=struct('config',o,'activeHitCount',sum(classHit),'activeN',nActive,...
    'perClassHitCount',classHit,'perClassRate',classHit/o.nActivePerClass,...
    'noiseFalseCount',falseCount,'noiseN',nNoise,...
    'empiricalPd',sum(classHit)/nActive,'empiricalPfa',falseCount/nNoise,...
    'schedulerPd',(sum(classHit)+0.5)/(nActive+1),...
    'schedulerPfa',(falseCount+0.5)/(nNoise+1));
assert(cal.schedulerPd>0&&cal.schedulerPd<1&&cal.schedulerPfa>0&&cal.schedulerPfa<1);
fprintf('[CAL] active %d/%d (Pd %.3f); noise %d/%d (Pfa %.3f)\n',...
    sum(classHit),nActive,cal.empiricalPd,falseCount,nNoise,cal.empiricalPfa);
fprintf('[CAL] class Pd: %.3f %.3f %.3f; filter parameters: Pd %.4f Pfa %.4f\n',...
    cal.perClassRate,cal.schedulerPd,cal.schedulerPfa);
fprintf('[CAL] empirical rates are scene-conditional; no global Pfa claim.\n');
if o.saveOutputs
    folder=fullfile(root,'evaluation','e2e_outputs');if ~exist(folder,'dir'),mkdir(folder);end
    save(fullfile(folder,'e2e_detector_calibration.mat'),'cal','-v7');
    classId=(1:3)'; nCases=o.nActivePerClass*ones(3,1); hitCount=classHit;
    hitRate=cal.perClassRate;
    writetable(table(classId,nCases,hitCount,hitRate),fullfile(folder,'e2e_detector_calibration_classes.csv'));
end
end
