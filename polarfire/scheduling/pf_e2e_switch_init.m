function st=pf_e2e_switch_init(nCh,pd,pfa,epsilon,share,reverseEnabled)
% Switching hidden Markov filter on joint (movement-family, channel).
% Unlike fixed-share of weights alone, switching preserves the channel
% posterior when the model changes. Exact finite discrete-state recursion.
if nargin<6,reverseEnabled=true;end
st=pf_e2e_topology_init(nCh,pd,pfa,epsilon,share,reverseEnabled);
st.kind='topology_switch';
st.joint=st.beliefs.*st.weights(:);
assert(abs(sum(st.joint(:))-1)<1e-12);
end
