function test_e2e_switching_exact
% Compare exact discrete switching-HMM recursion against exhaustive paths.
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
n=3;pd=.94;pfa=.07;share=.12;
st=pf_e2e_switch_init(n,pd,pfa,0,share,true);
T=st.gridT;M=st.nGrid;
modelSwitch=(1-share)*eye(M)+share*ones(M)/M;
chosen=[1 3]; detected=[true false];
L=zeros(2,n);
for t=1:2
 if detected(t),L(t,:)=pfa;L(t,chosen(t))=pd;
 else,L(t,:)=1-pfa;L(t,chosen(t))=1-pd;end
 ts=t*.002;
 st=pf_e2e_switch_advance(st,ts);
 st=pf_e2e_switch_update(st,chosen(t),ts,detected(t));
end
expected=zeros(M,n);
for m0=1:M
 for x0=1:n
  for m1=1:M
   for x1=1:n
    z1=(1/(M*n))*modelSwitch(m0,m1)*T(x0,x1,m1)*L(1,x1);
    for m2=1:M
     for x2=1:n
      expected(m2,x2)=expected(m2,x2)+...
        z1*modelSwitch(m1,m2)*T(x1,x2,m2)*L(2,x2);
     end
    end
   end
  end
 end
end
expected=expected/sum(expected(:));
assert(max(abs(st.joint(:)-expected(:)))<1e-11,...
 'Switching-HMM result disagrees with exhaustive latent paths');
assert(max(abs(sum(st.joint,1)-st.belief))<1e-12);
% Zero switch probability MUST reduce exactly to static model averaging.
a=pf_e2e_topology_init(n,pd,pfa,0,0,true);
b=pf_e2e_switch_init(n,pd,pfa,0,0,true);
for t=1:14
 ts=t*.002;ch=mod(2*t,n)+1;hit=mod(t,3)==0;
 a=pf_e2e_topology_advance(a,ts);a=pf_e2e_topology_update(a,ch,ts,hit);
 b=pf_e2e_switch_advance(b,ts);b=pf_e2e_switch_update(b,ch,ts,hit);
 assert(max(abs(a.weights-b.weights))<1e-11);
 assert(max(abs(a.belief-b.belief))<1e-11);
end
fprintf('PASS: exact switching HMM matches exhaustive paths; share=0 matches fixed-model Bayes.\n');
end
