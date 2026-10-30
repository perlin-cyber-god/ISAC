function [ch,isPred,st]=pf_e2e_topology_choose(st,tNow,retuneTime,rxDwell)
% Predict to the center of the next sensing slot, before any observation.
tSense=tNow+retuneTime+rxDwell/2;
st=pf_e2e_topology_advance(st,tSense);
[~,ch]=max(st.belief);
if rand<st.exploration,ch=randi(st.nCh);end
isPred=true;
end
