function st=pf_e2e_switch_update(st,ch,tSense,detected)
% Exact observation update given the selected channel and its IQ/CFAR bit.
assert(ch>=1 && ch<=st.nCh && ch==round(ch));
if abs(tSense-st.beliefTime)>1e-12
 st=pf_e2e_switch_advance(st,tSense);
end
likelihood=st.pFA*ones(1,st.nCh);
if detected
 likelihood(ch)=st.pDet;
else
 likelihood=1-likelihood;
 likelihood(ch)=1-st.pDet;
end
posterior=st.joint.*repmat(likelihood,st.nGrid,1);
z=sum(posterior(:));
assert(z>0 && isfinite(z),'Invalid observation likelihood');
st.lastEvidence=z;
st.joint=posterior/z;
st=pf_e2e_switch_sync(st);
end
