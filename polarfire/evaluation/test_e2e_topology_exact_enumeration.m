function test_e2e_topology_exact_enumeration
% Exhaustively enumerate 3^3 latent paths to verify model evidence and
% state posteriors for 10 candidate movement models. No oracle in filter.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
st=pf_e2e_topology_init(3,.93,.08,0,0,true);
T=st.gridT;M=st.nGrid;
chosen=[1 3 2];detected=[true false true];
L=zeros(3,3);
for t=1:3
 if detected(t),L(t,:)=.08;L(t,chosen(t))=.93;
 else,L(t,:)=.92;L(t,chosen(t))=.07;end
 ts=(t-.5)*.002;
 st=pf_e2e_topology_advance(st,ts);
 st=pf_e2e_topology_update(st,chosen(t),ts,detected(t));
end
z=zeros(1,M);endState=zeros(M,3);
for m=1:M
 for a=1:3
  for b=1:3
   for c=1:3
    prob=(1/3)*T(a,b,m)*T(b,c,m)*L(1,a)*L(2,b)*L(3,c);
    z(m)=z(m)+prob;
    endState(m,c)=endState(m,c)+prob;
   end
  end
 end
 endState(m,:)=endState(m,:)/z(m);
end
expectedWeights=z/sum(z);
assert(max(abs(st.weights-expectedWeights))<1e-12,...
 'Model evidence differs from exact latent-path enumeration');
assert(max(abs(st.beliefs(:)-endState(:)))<1e-12,...
 'Conditional state posterior differs from exact enumeration');
assert(max(abs(st.belief-expectedWeights*endState))<1e-12,...
 'Model-averaged state probability differs from exact enumeration');
fprintf('PASS: topology Bayes update matches exhaustive 3^3-state enumeration.\n');
end
