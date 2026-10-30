function st=pf_e2e_switch_sync(st)
% Reconstruct existing logging/diagnostic fields from exact joint posterior.
assert(all(isfinite(st.joint(:))) && all(st.joint(:)>=0), ...
 'Invalid switching posterior');
assert(abs(sum(st.joint(:))-1)<1e-9,'Unnormalized joint posterior');
st.weights=sum(st.joint,2).';
st.belief=sum(st.joint,1);
st.beliefs=st.joint./max(st.weights(:),realmin);
st.familyWeights=pf_e2e_topology_family_weights(st);
st.transitionProb=zeros(st.nCh);
for j=1:st.nGrid
 st.transitionProb=st.transitionProb+st.weights(j)*st.gridT(:,:,j);
end
end
