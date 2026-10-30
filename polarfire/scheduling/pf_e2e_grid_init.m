function st=pf_e2e_grid_init(nCh,pd,pfa,exploration)
% Bayesian model averaging over unknown clockwise jump probability.
% Assumes the ring topology, but NOT the actual hop rate. No truth passed.
% Every hypothesis has its own forward-filter state and posterior weight.
st.kind='ring_grid';st.nCh=nCh;st.pDet=pd;st.pFA=pfa;
st.gridMove=[.05 .2 .35 .5 .65 .8 .95];
st.nGrid=numel(st.gridMove);
st.beliefs=ones(st.nGrid,nCh)/nCh;
st.weights=ones(1,st.nGrid)/st.nGrid;
st.gridT=zeros(nCh,nCh,st.nGrid);
for j=1:st.nGrid
 st.gridT(:,:,j)=pf_e2e_truth_transition(nCh,'ring',st.gridMove(j));
end
st.belief=ones(1,nCh)/nCh;
st.transitionProb=ones(nCh)/nCh;
st.beliefTime=0;
st.dwellEstimate=2e-3;
st.exploration=max(0,min(1,exploration));
end
