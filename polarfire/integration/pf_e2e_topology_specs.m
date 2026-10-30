function specs=pf_e2e_topology_specs(pd,pfa,truthT)
% Candidate policies under identical detector data. 'oracle_transition'
% receives truthT strictly as a diagnostic, never as a deployable model.
original=pf_e2e_audit_specs(pd,pfa,truthT);
selected={'roundrobin','random','legacy_em','calibrated_em',...
    'structured_prior','structured_learning','ring_grid','oracle_transition'};
order=cellfun(@(nm)find(strcmp({original.name},nm),1,'first'),selected);
specs=original(order);
for k=1:numel(specs)
 specs(k).fixedShare=0;
 specs(k).reverseEnabled=true;
end
proto=specs(1);proto.kind='topology_grid';proto.learn=false;
proto.T=[];proto.priorCounts=[];
proto.exploreMode='epsilon';proto.fixedShare=0;
proto.reverseEnabled=true;
q=proto;q.name='topology_bayes';q.exploreWeight=0;
specs(end+1)=q;
q=proto;q.name='topology_eps05';q.exploreWeight=.05;
specs(end+1)=q;
q=proto;q.name='topology_share01';q.exploreWeight=.05;q.fixedShare=.01;
specs(end+1)=q;
q=proto;q.name='topology_fwd_only';q.exploreWeight=.05;
q.reverseEnabled=false;
specs(end+1)=q;
assert(numel(unique({specs.name}))==numel(specs),'Duplicate diagnostic policies');
end
