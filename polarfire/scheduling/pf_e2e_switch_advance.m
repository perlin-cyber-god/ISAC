function st=pf_e2e_switch_advance(st,tSense)
% Causal prediction: switch models WITH the current channel state, then
% evolve the channel according to the new model. Both steps are coupled.
dt=tSense-st.beliefTime;
assert(dt>=-1e-12,'Non-causal time input');
alpha=min(max(dt/st.dwellEstimate,0),1);
if alpha>0
 switchShare=alpha*st.fixedShare;
 channelMass=sum(st.joint,1);
 mixed=(1-switchShare)*st.joint + ...
     (switchShare/st.nGrid)*repmat(channelMass,st.nGrid,1);
 next=zeros(st.nGrid,st.nCh);
 for j=1:st.nGrid
  next(j,:)=(1-alpha)*mixed(j,:)+alpha*(mixed(j,:)*st.gridT(:,:,j));
 end
 st.joint=next;
end
st.beliefTime=tSense;
st=pf_e2e_switch_sync(st);
end
