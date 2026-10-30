function st=pf_e2e_grid_update(st,ch,tSense,detected)
% Causal marginal-likelihood update using ONLY observed binary CFAR output.
% This is a bank of properly normalized HMM filters with model evidence.
if abs(tSense-st.beliefTime)>1e-12
 dt=max(0,tSense-st.beliefTime);
 alpha=min(max(dt/st.dwellEstimate,0),1);
 for j=1:st.nGrid
  b=st.beliefs(j,:);
  st.beliefs(j,:)=(1-alpha)*b+alpha*(b*st.gridT(:,:,j));
 end
 st.beliefTime=tSense;
end
L=(1-st.pFA)*ones(1,st.nCh);
if detected
 L=st.pFA*ones(1,st.nCh);L(ch)=st.pDet;
else
 L(ch)=1-st.pDet;
end
newW=st.weights;
for j=1:st.nGrid
 post=st.beliefs(j,:).*L;
 z=sum(post);
 assert(z>0 && isfinite(z),'Impossible grid hypothesis observation');
 st.beliefs(j,:)=post/z;
 newW(j)=newW(j)*z;
end
newW=newW/sum(newW);
st.weights=newW;
st.belief=st.weights*st.beliefs;
end
