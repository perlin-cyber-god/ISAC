function [ch,isPred,st]=pf_e2e_grid_choose(st,tNow,retuneTime,rxDwell)
nextSenseTime=tNow+retuneTime+rxDwell/2;
dt=max(0,nextSenseTime-st.beliefTime);
alpha=min(max(dt/st.dwellEstimate,0),1);
for j=1:st.nGrid
 b=st.beliefs(j,:);
 st.beliefs(j,:)=(1-alpha)*b+alpha*(b*st.gridT(:,:,j));
end
st.beliefTime=nextSenseTime;
st.belief=st.weights*st.beliefs;
st.transitionProb=zeros(st.nCh);
for j=1:st.nGrid
 st.transitionProb=st.transitionProb+st.weights(j)*st.gridT(:,:,j);
end
[~,ch]=max(st.belief);
if rand<st.exploration,ch=randi(st.nCh);end
isPred=true;
end
