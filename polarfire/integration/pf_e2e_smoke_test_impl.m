function pf_e2e_smoke_test_impl()
% End-to-end smoke test, actual IQ observations and no truth in scheduler API.
% Regression: constructors must produce 1536 samples, not billions.
for cls=1:3
    x=pf_e2e_generate_record(1e6,1,1536,true,cls,10,40e3);
    assert(numel(x)==1536 && all(isfinite(x)), ...
        'PolarFire:RecordLength','Invalid generated IQ record length');
end
fprintf('[E2E] Waveform duration-units regression passed (3 signal classes).\n');
r=run_polarfire_end_to_end('nSlots',18,'seed',94110,'makePlots',false);
assert(numel(r.truthCh)==18);
assert(all(r.truthCh>=1 & r.truthCh<=r.nCh));
names={'roundrobin','random','predictive'};
for k=1:numel(names)
 q=r.policies.(names{k});
 assert(numel(q.trace.chosenCh)==18);
 assert(all(q.trace.chosenCh>=1 & q.trace.chosenCh<=r.nCh));
 assert(~any(q.trace.trueHit & q.trace.falseAlarm));
 assert(all(q.trace.trueHit<=q.trace.observed));
 assert(all(q.trace.falseAlarm<=q.trace.observed));
 assert(q.hitCount==sum(q.trace.trueHit));
end
fprintf('E2E smoke test passed: IQ sensing, detection, classification, scheduler updates, and conservation of outcomes.\n');
end
