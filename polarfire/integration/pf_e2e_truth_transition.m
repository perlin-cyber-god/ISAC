function T=pf_e2e_truth_transition(nCh,mode,hopProbability)
% Environment transition matrix. Never feed this to learning policies.
switch char(mode)
 case 'ring'
  T=(1-hopProbability)*eye(nCh);
  for i=1:nCh,T(i,mod(i,nCh)+1)=T(i,mod(i,nCh)+1)+hopProbability;end
 case 'reverse'
  T=(1-hopProbability)*eye(nCh);
  for i=1:nCh,T(i,mod(i-2,nCh)+1)=T(i,mod(i-2,nCh)+1)+hopProbability;end
 case 'iid', T=ones(nCh)/nCh;
 case 'static', T=eye(nCh);
 otherwise,error('Unknown transition mode');
end
assert(max(abs(sum(T,2)-1))<1e-12,'Invalid environment transition');
end
