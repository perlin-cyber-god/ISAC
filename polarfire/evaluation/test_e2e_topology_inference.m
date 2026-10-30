function test_e2e_topology_inference
% Test the causal model bank without ever reading the simulator's truth.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
T=pf_e2e_truth_transition(8,'ring',.72);
R=pf_e2e_truth_transition(8,'reverse',.72);
assert(max(abs(sum(R,2)-1))<1e-12,'Reverse transition not stochastic');
for j=1:8
 assert(abs(T(j,mod(j,8)+1)-.72)<1e-12);
 assert(abs(R(j,mod(j-2,8)+1)-.72)<1e-12);
end
sp1=pf_e2e_topology_specs(.999,.082,T);
sp2=pf_e2e_topology_specs(.999,.082,eye(8));
keys={'topology_bayes','topology_eps05','topology_share01','topology_fwd_only'};
for k=1:numel(keys)
 a=sp1(strcmp({sp1.name},keys{k}));
 b=sp2(strcmp({sp2.name},keys{k}));
 assert(isequal(a,b),'Non-oracle policy depends on simulator transition');
end
assert(any(strcmp({sp1.name},'oracle_transition')),'Missing diagnostic control');
for forget=[0 .01]
 st=pf_e2e_topology_init(8,.999,.082,.05,forget,true);
 rng(20261024,'twister');
 for s=1:300
  tNow=(s-1)*.002;
  [ch,~,st]=pf_e2e_topology_choose(st,tNow,0,.002);
  % Deliberately adversarial sequence, testing normalization only.
  st=pf_e2e_topology_update(st,ch,tNow+.001,mod(s,11)==0);
  assert(all(isfinite(st.weights)) && all(st.weights>=0));
  assert(abs(sum(st.weights)-1)<1e-10);
  assert(max(abs(sum(st.beliefs,2)-1))<1e-10);
  assert(abs(sum(st.belief)-1)<1e-10);
  assert(max(abs(sum(st.transitionProb,2)-1))<1e-10);
  assert(abs(sum(st.familyWeights)-1)<1e-10);
  assert(st.lastEvidence>0 && st.lastEvidence<=1);
 end
end
% Counterclockwise family must be available in unrestricted model bank.
st=pf_e2e_topology_init(8,.999,.082,0,0,true);
assert(numel(st.weights)==10 && numel(st.family)==10);
assert(sum(strcmp(st.family,'reverse'))==4);
st=pf_e2e_topology_init(8,.999,.082,0,0,false);
assert(numel(st.weights)==6 && ~any(strcmp(st.family,'reverse')));
fprintf('PASS: topology hypotheses, reverse dynamics, oracle isolation, causal normalization.\n');
end
