function w=pf_e2e_topology_family_weights(st)
% Family posterior mass ordered [static, iid, clockwise, reverse].
name={'static','iid','clockwise','reverse'};
w=zeros(1,4);
for j=1:4
 w(j)=sum(st.weights(strcmp(st.family,name{j})));
end
assert(abs(sum(w)-1)<1e-8 && all(w>=0),'Topology posterior mass invalid');
end
