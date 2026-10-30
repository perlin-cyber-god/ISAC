function st=pf_e2e_topology_update(st,ch,tSense,detected)
% Update on raw observable CFAR decision. No truth channel or event class.
if abs(tSense-st.beliefTime)>1e-12
 st=pf_e2e_topology_advance(st,tSense);
end
L=st.pFA*ones(1,st.nCh);
if detected
 L(ch)=st.pDet;
else
 L=1-L;
 L(ch)=1-st.pDet;
end
% Fixed-share occurs before receiving the current observation. This allows
% recovery if the source changes its motion family during a longer run.
priorWeights=(1-st.fixedShare)*st.weights + st.fixedShare/st.nGrid;
weights=zeros(1,st.nGrid);
for j=1:st.nGrid
 post=st.beliefs(j,:).*L;
 z=sum(post);
 assert(z>0 && isfinite(z),'Zero/invalid observation evidence');
 st.beliefs(j,:)=post/z;
 weights(j)=priorWeights(j)*z;
end
normalizer=sum(weights);
assert(normalizer>0 && isfinite(normalizer),'Invalid model evidence');
st.lastEvidence=normalizer;
st.weights=weights/normalizer;
st.belief=st.weights*st.beliefs;
st.familyWeights=pf_e2e_topology_family_weights(st);
st.transitionProb=zeros(st.nCh);
for j=1:st.nGrid
 st.transitionProb=st.transitionProb+st.weights(j)*st.gridT(:,:,j);
end
end
