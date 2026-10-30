function specs=pf_e2e_audit_specs(pd,pfa,truthT,mode)
% Ablation policies for integration. ORACLE is a diagnostic ONLY.
% Truth transition is passed to oracle control only; all other policies
% receive either a fixed generic matrix or explicitly hypothesized structure.
if nargin<4,mode='ring';end
n=size(truthT,1);
plain=ones(n)/n;
% IMPORTANT: structural prior encodes a candidate clockwise topology but
% assumes move probability 0.60, NOT the scene's actual 0.72 probability.
cyc=pf_e2e_truth_transition(n,'ring',0.60);
% Positive Dirichlet prior heavily favors self and forward steps without
% excluding novel transitions; the learner can still change the support.
prior=0.025*ones(n);
for i=1:n
 prior(i,i)=prior(i,i)+0.8;
 prior(i,mod(i,n)+1)=prior(i,mod(i,n)+1)+1.2;
end
proto=struct('name','','kind','predictive','pd',pd,'pfa',pfa,...
 'dwell',2e-3,'learn',false,'T',[], 'pseudo',8,...
 'exploreMode','fixed','exploreWeight',0.08,'emEvery',40,...
 'emIters',2,'priorCounts',[]);
specs=repmat(proto,1,11);
specs(1)=one('roundrobin','roundrobin');
specs(2)=one('random','random');
specs(3)=one('legacy_em','predictive');
specs(3).pd=.70;specs(3).pfa=.01;specs(3).dwell=.75e-3;
specs(3).learn=true;specs(3).T=[];specs(3).pseudo=8;
specs(4)=one('calibrated_em','predictive');
specs(4).learn=true;
specs(5)=one('em_lowprior','predictive');
specs(5).learn=true;specs(5).pseudo=0.05;
specs(5).emEvery=20;specs(5).emIters=4;
specs(6)=one('em_lowprior_eps','predictive');
specs(6).learn=true;specs(6).pseudo=0.05;
specs(6).emEvery=20;specs(6).emIters=4;
specs(6).exploreMode='epsilon';specs(6).exploreWeight=.15;
specs(7)=one('structured_prior','predictive');
specs(7).T=cyc;
specs(8)=one('structured_learning','predictive');
specs(8).learn=true;specs(8).T=[];
specs(8).priorCounts=prior;
specs(8).emEvery=20;specs(8).emIters=4;
specs(9)=one('oracle_transition','predictive');
specs(9).T=truthT;
specs(9).exploreWeight=0;
specs(10)=one('oracle_old_sensor','predictive');
specs(10).T=truthT;specs(10).pd=.70;specs(10).pfa=.01;
specs(10).exploreWeight=0;
specs(11)=one('ring_grid','ring_grid');
specs(11).exploreMode='epsilon';specs(11).exploreWeight=0.05;
% During iid/static negative controls, 'structured' policies remain ring:
% these are intentionally mismatched models, not a covert oracle.
if ~strcmp(mode,'ring')
 assert(isequal(specs(7).T,cyc),'Structural prior must not use truth');
end
    function q=one(name,kind)
     q=proto;q.name=name;q.kind=kind;
    end
end
