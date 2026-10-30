function [ch,isPred,st]=pf_e2e_switch_choose(st,tNow,retuneTime,rxDwell)
% Same decision objective as other topology trackers; IQ only after choice.
tSense=tNow+retuneTime+rxDwell/2;
st=pf_e2e_switch_advance(st,tSense);
[~,ch]=max(st.belief);
if rand<st.exploration,ch=randi(st.nCh);end
isPred=true;
end
