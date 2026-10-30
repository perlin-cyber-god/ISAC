function test_e2e_grid_filter
root=fileparts(fileparts(mfilename('fullpath')));addpath(genpath(root));
% Grid inference must preserve probability and never require oracle truth.
rng(713,'twister');st=pf_e2e_grid_init(8,.95,.07,0);
assert(numel(st.weights)==7 && abs(sum(st.weights)-1)<1e-12);
for t=1:100
 [ch,~,st]=pf_e2e_grid_choose(st,(t-1)*.002,0,.002);
 st=pf_e2e_grid_update(st,ch,(t-.5)*.002,mod(t,5)==0);
 assert(all(isfinite(st.weights)) && min(st.weights)>=0);
 assert(abs(sum(st.weights)-1)<1e-10);
 assert(max(abs(sum(st.beliefs,2)-1))<1e-10);
 assert(abs(sum(st.belief)-1)<1e-10);
 assert(all(isfinite(st.transitionProb(:))));
 assert(max(abs(sum(st.transitionProb,2)-1))<1e-10);
end
fprintf('PASS: hypothesis-grid Bayesian normalization over 100 alternating observations.\n');
end
