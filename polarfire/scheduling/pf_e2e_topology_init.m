function st=pf_e2e_topology_init(nCh,pd,pfa,epsilon,share,reverseEnabled)
% PF_E2E_TOPOLOGY_INIT Causal bank of competing movement models.
% Candidate families: stationary, iid, clockwise and counter-clockwise rings.
% None of the transition matrices is supplied by the evaluation truth.
% 'share' is a fixed-share weight floor for possible dynamics changes;
% share=0 yields ordinary Bayesian model averaging for a fixed hypothesis.
if nargin<6,reverseEnabled=true;end
assert(nCh>=3 && nCh==round(nCh),'nCh must be >=3');
assert(pd>pfa && pd<1 && pfa>0 && pfa<1,'Invalid observation model');
assert(epsilon>=0 && epsilon<=1 && share>=0 && share<=.2,...
    'Invalid exploration or fixed-share fraction');
st.kind='topology_grid';st.nCh=nCh;st.pDet=pd;st.pFA=pfa;
st.exploration=epsilon;st.fixedShare=share;
st.dwellEstimate=2e-3;st.beliefTime=0;
rates=[.20 .50 .72 .90];
T=cat(3,eye(nCh),ones(nCh)/nCh);
family={'static','iid'};names={'static','iid'};
for j=1:numel(rates)
 T(:,:,end+1)=pf_e2e_truth_transition(nCh,'ring',rates(j)); %#ok<AGROW>
 family{end+1}='clockwise';names{end+1}=sprintf('clockwise_%.2f',rates(j)); %#ok<AGROW>
end
if reverseEnabled
 for j=1:numel(rates)
  R=(1-rates(j))*eye(nCh);
  for i=1:nCh,R(i,mod(i-2,nCh)+1)=R(i,mod(i-2,nCh)+1)+rates(j);end
  T(:,:,end+1)=R; %#ok<AGROW>
  family{end+1}='reverse';names{end+1}=sprintf('reverse_%.2f',rates(j)); %#ok<AGROW>
 end
end
st.gridT=T;st.family=family;st.modelNames=names;
st.nGrid=size(T,3);
st.beliefs=ones(st.nGrid,nCh)/nCh;
st.weights=ones(1,st.nGrid)/st.nGrid;
st.belief=ones(1,nCh)/nCh;
st.transitionProb=ones(nCh)/nCh;
st.lastEvidence=NaN;
st.familyWeights=pf_e2e_topology_family_weights(st);
end
