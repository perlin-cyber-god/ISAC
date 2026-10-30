function specs=pf_e2e_regime_specs(pd,pfa)
% Truth-blind controls with matched sensor calibration and policy randomness.
% Identity below is only a construction placeholder for the EXCLUDED
% oracle_transition policy. None of the returned policies receives truth.
allSpecs=pf_e2e_topology_specs(pd,pfa,eye(8));
sel={'random','topology_bayes','topology_eps05','topology_share01'};
specs=allSpecs(cellfun(@(x)find(strcmp({allSpecs.name},x),1),sel));
proto=allSpecs(strcmp({allSpecs.name},'topology_bayes'));
q=proto;q.name='topology_share01_noeps';q.fixedShare=.01;
specs(end+1)=q;
q=proto;q.name='topology_share03_noeps';q.fixedShare=.03;
specs(end+1)=q;
q=proto;q.kind='topology_switch';q.name='switch01_noeps';q.fixedShare=.01;
specs(end+1)=q;
q=proto;q.kind='topology_switch';q.name='switch01_eps05';q.fixedShare=.01;
q.exploreWeight=.05;specs(end+1)=q;
q=proto;q.kind='topology_switch';q.name='switch03_noeps';q.fixedShare=.03;
specs(end+1)=q;
assert(numel(unique({specs.name}))==numel(specs));
assert(~any(strcmp({specs.name},'oracle_transition')),...
 'No truth-matrix oracle may enter a changing-regime benchmark');
assert(all(cellfun(@isempty,{specs.T})) || ...
 all(cellfun(@(x)isempty(x)||all(isfinite(x(:))),{specs.T}))); % no NaN oracle
end
