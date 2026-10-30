"""Portable static release checks. These DO NOT execute MATLAB code."""
from pathlib import Path
import re
root=Path(__file__).resolve().parents[1]
needed={
    'run_polarfire_topology_verification.m':'run_polarfire_topology_verification',
    'run_polarfire_end_to_end.m':'run_polarfire_end_to_end',
    'scheduling/pf_e2e_topology_init.m':'pf_e2e_topology_init',
    'scheduling/pf_e2e_topology_choose.m':'pf_e2e_topology_choose',
    'scheduling/pf_e2e_topology_update.m':'pf_e2e_topology_update',
    'scheduling/pf_e2e_topology_advance.m':'pf_e2e_topology_advance',
    'scheduling/pf_e2e_topology_family_weights.m':'pf_e2e_topology_family_weights',
    'evaluation/test_e2e_topology_inference.m':'test_e2e_topology_inference',
    'evaluation/test_e2e_topology_exact_enumeration.m':'test_e2e_topology_exact_enumeration',
    'evaluation/test_e2e_topology_reproducibility.m':'test_e2e_topology_reproducibility',
    'evaluation/run_e2e_topology_audit.m':'run_e2e_topology_audit',
    'integration/pf_e2e_topology_specs.m':'pf_e2e_topology_specs',
}
for rel,name in needed.items():
 s=(root/rel).read_text()
 assert re.search(r'(?m)^function\b[^\n]*\b'+re.escape(name)+r'\b',s),(rel,name)
 assert '<<<<<<<' not in s and '>>>>>>>' not in s
 assert len(s)>90
print('PASS:',len(needed),'MATLAB interface declarations and files present')
s=(root/'run_polarfire_end_to_end.m').read_text()
for phrase in ["'topology_grid'",'pf_e2e_topology_choose', 'pf_e2e_topology_update',"'reverse'",'log.topologyFamilies']:
 assert phrase in s,phrase
assert 'pf_e2e_generate_record(Fs,sigma2,N' in s
print('PASS: integration branches, independent IQ generation, reverse scenario wired')
s=(root/'evaluation/run_e2e_topology_audit.m').read_text()
assert "'saveOutputs',false" in s and "'makePlots',false" in s
assert "'nSlots',o.nSlots" in s and "'nSeeds'" in s
assert 'oracle_transition' in s and 'topology_share01' in s
print('PASS: paired IQ evaluation, bounded output, negative controls included')
s=(root/'scheduling/pf_e2e_topology_init.m').read_text()
assert 'truthT' not in s and 'truthCh' not in s
print('PASS: no ground-truth channel/matrix parameter in topology initializer')
assert (root/'analysis/reference_topology_summary.csv').exists()
print('PASS: numerical reference results included')
