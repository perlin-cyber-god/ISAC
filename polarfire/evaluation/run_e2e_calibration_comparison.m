function report = run_e2e_calibration_comparison(varargin)
% Independent detector calibration -> paired fixed-vs-calibrated E2E comparison.
% Frozen prior for baseline; never use held-out evaluation truth for calibration.
p=inputParser;
addParameter(p,'nSeeds',5,@(x)isnumeric(x)&&isscalar(x)&&x>=2&&x<=30);
addParameter(p,'nSlots',120,@(x)isnumeric(x)&&isscalar(x)&&x>=18&&x<=2000);
addParameter(p,'baseSeed',830001,@(x)isnumeric(x)&&isscalar(x));
addParameter(p,'nActivePerClass',120,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
addParameter(p,'nNoise',360,@(x)isnumeric(x)&&isscalar(x)&&x>=10);
parse(p,varargin{:}); cfg=p.Results;
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
cal=calibrate_e2e_observation_model('seed',810001,'nActivePerClass',cfg.nActivePerClass,...
    'nNoise',cfg.nNoise,'saveOutputs',true);
methods={'roundrobin','random','predictive'};
scenario=strings(cfg.nSeeds*2*3,1);seed=zeros(size(scenario));method=strings(size(scenario));
selection=zeros(size(scenario));yield=zeros(size(scenario));pfa=zeros(size(scenario));
idx=0;
for i=1:cfg.nSeeds
    sd=cfg.baseSeed+i-1;
    for v=1:2
        if v==1, label='assumed'; pd=0.70; pf=0.01;
        else, label='calibrated'; pd=cal.schedulerPd;pf=cal.schedulerPfa;end
        fprintf('[COMPARE] scene seed %d / %d, %s priors\n',i,cfg.nSeeds,label);
        r=run_polarfire_end_to_end('seed',sd,'nSlots',cfg.nSlots,'schedulerPd',pd,...
           'schedulerPfa',pf,'makePlots',false,'saveOutputs',false,'progressEvery',0);
        for m=1:3
            idx=idx+1;q=r.policies.(methods{m}); scenario(idx)=string(label);
            seed(idx)=sd;method(idx)=string(methods{m});
            selection(idx)=q.selectionRate;yield(idx)=q.hitRate;pfa(idx)=q.conditionalPfa;
        end
        clear r
    end
end
trials=table(seed,scenario,method,selection,yield,pfa);
selA=reshape(selection,3,2,cfg.nSeeds);yieldA=reshape(yield,3,2,cfg.nSeeds);
% predictor rows: 3; calibration version: 2; pairing by scene seed.
predImprovement=squeeze(yieldA(3,2,:)-yieldA(3,1,:));
predAdvVsRandom=squeeze(yieldA(3,2,:)-yieldA(2,2,:));
predAdvVsRR=squeeze(yieldA(3,2,:)-yieldA(1,2,:));
report=struct('config',cfg,'calibration',cal,'trials',trials,...
    'pairedCalibratedMinusAssumedPredictiveYield',predImprovement,...
    'pairedPredictiveMinusRandomCalibrated',predAdvVsRandom,...
    'pairedPredictiveMinusRoundRobinCalibrated',predAdvVsRR);
folder=fullfile(root,'evaluation','e2e_outputs');if ~exist(folder,'dir'),mkdir(folder);end
writetable(trials,fullfile(folder,'e2e_assumed_vs_calibrated.csv'));
save(fullfile(folder,'e2e_calibration_comparison.mat'),'report','-v7');
fprintf('=== CALIBRATION COMPARISON, %d PAIRED SCENE SEEDS ===\n',cfg.nSeeds);
fprintf('Calibrated predictive minus assumed predictive yield: %+.2f pp\n',100*mean(predImprovement));
fprintf('Calibrated predictive minus random: %+.2f pp\n',100*mean(predAdvVsRandom));
fprintf('Calibrated predictive minus round-robin: %+.2f pp\n',100*mean(predAdvVsRR));
fprintf('Calibration is detector-specific; high variance and assumption mismatch remain.\n');
end
