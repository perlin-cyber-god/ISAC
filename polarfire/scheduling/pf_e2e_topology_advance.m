function st=pf_e2e_topology_advance(st,tSense)
% Predict each model's own state; do not collapse into averaged transitions.
dt=tSense-st.beliefTime;
assert(dt>=-1e-12,'Non-causal time input');
alpha=min(max(dt/st.dwellEstimate,0),1);
for j=1:st.nGrid
 b=st.beliefs(j,:);
 st.beliefs(j,:)=(1-alpha)*b+alpha*(b*st.gridT(:,:,j));
end
st.beliefTime=tSense;
st.belief=st.weights*st.beliefs;
st.transitionProb=zeros(st.nCh);
for j=1:st.nGrid
 st.transitionProb=st.transitionProb+st.weights(j)*st.gridT(:,:,j);
end
end
