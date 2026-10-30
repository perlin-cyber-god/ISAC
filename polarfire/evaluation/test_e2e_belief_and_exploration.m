function test_e2e_belief_and_exploration
% Deterministic mathematical invariants, no waveform allocations.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
rng(111,'twister'); n=8; T=pf_e2e_truth_transition(n,'ring',.72);
assert(all(abs(sum(T,2)-1)<1e-12));
assert(abs(T(8,1)-.72)<1e-12);
assert(abs(T(8,8)-.28)<1e-12);
assert(isequal(pf_e2e_truth_transition(n,'static',.72),eye(n)));
assert(max(abs(pf_e2e_truth_transition(n,'iid',.72)-ones(n)/n),[],'all')<1e-12);
% Deterministic proof of historical uniform-blending no-op.
for k=1:100
 b=rand(1,n);b=b/sum(b); eps=rand*.99;
 [~,aa]=max(b);[~,bb]=max((1-eps)*b+eps/n);
 assert(aa==bb,'Uniform exploration unexpectedly altered the decision');
end
% Bayes likelihood ratio (detection on channel 3 versus all others).
pd=.93;pfa=.07;b=ones(1,n)/n;
s=scheduler_init_v2('predictive',n,pd,pfa,2e-3,false,false,eye(n),0.1);
s.belief=b;s.beliefTime=1e-3;
s=scheduler_update_v2(s,3,1e-3,true);
expected=pfa*ones(1,n);expected(3)=pd;expected=expected/sum(expected);
assert(max(abs(s.belief-expected))<1e-12,'Bayes hit update wrong');
s=scheduler_update_v2(s,3,1e-3,false);
expected=expected.*([1-pfa,1-pfa,1-pd,1-pfa,1-pfa,1-pfa,1-pfa,1-pfa]);
expected=expected/sum(expected);
assert(max(abs(s.belief-expected))<1e-12,'Bayes miss update wrong');
% Explicit exploration actually changes decisions for some seeds.
base=scheduler_init_v2('predictive',n,.93,.07,2e-3,false,false,eye(n),.1,'epsilon',1);
base.belief=[.9 ones(1,n-1)*(.1/(n-1))];base.beliefTime=1;
choices=zeros(1,60);
for i=1:60
 [choices(i),~,~]=scheduler_choose_v2(base,1,0,0);
end
assert(numel(unique(choices))>=3,'Explicit epsilon exploration not functioning');
% A prior should not covertly match the true 0.72 move probability.
sp=pf_e2e_audit_specs(.999,.082,T,'ring');
assert(abs(sp(7).T(1,2)-.60)<1e-12);
assert(abs(sp(9).T(1,2)-.72)<1e-12);
fprintf('PASS: transition shapes, Bayes hit/miss, no-op legacy exploration, actual epsilon exploration.\n');
end
