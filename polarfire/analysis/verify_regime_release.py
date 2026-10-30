"""Source and ZIP static checks only (does not execute MATLAB)."""
from pathlib import Path
import sys,subprocess
root=Path(__file__).resolve().parents[1]
needed=[
 'run_polarfire_end_to_end.m',
 'run_polarfire_regime_verification.m',
 'integration/pf_e2e_regime_schedule.m',
 'integration/pf_e2e_regime_specs.m',
 'scheduling/pf_e2e_switch_init.m',
 'scheduling/pf_e2e_switch_advance.m',
 'scheduling/pf_e2e_switch_update.m',
 'scheduling/pf_e2e_switch_sync.m',
 'scheduling/pf_e2e_switch_choose.m',
 'evaluation/run_e2e_regime_change_audit.m',
 'evaluation/test_e2e_regime_generation.m',
 'evaluation/test_e2e_switching_exact.m',
 'REGIME_CHANGE_VALIDATION.md',
]
for rel in needed:
    p=root/rel
    assert p.exists() and p.stat().st_size>100,rel
    if p.suffix=='.m':
        x=p.read_text()
        assert x.splitlines()[0].startswith('function '),rel
        assert x.strip().endswith('end'),rel
main=(root/'run_polarfire_end_to_end.m').read_text()
assert main.count('st=pf_e2e_switch_update(')==1
assert main.count('pf_e2e_switch_choose(')==1
assert "'truthSwitchSlot',switchSlot" in main
assert "'truthModeSchedule',{truthSchedule}" in main
assert 'iqBank{s,ch}' in main
sc=(root/'evaluation/run_e2e_regime_change_audit.m').read_text()
assert "'saveOutputs',false" in sc
assert "'makePlots',false" in sc
assert 'r.truthSwitchSlot' in sc
assert 'q.trace.trueHit' in sc
specs=(root/'integration/pf_e2e_regime_specs.m').read_text()
assert 'oracle_transition' in specs and 'switch01_noeps' in specs
assert 'switch03_noeps' in specs
for f in ['evaluation/test_e2e_switching_exact.m','evaluation/test_e2e_regime_generation.m']:
    assert f.split('/')[-1][:-2] in (root/'run_polarfire_regime_verification.m').read_text()
subprocess.run([sys.executable,str(root/'analysis/test_reference_switching_math.py')],check=True)
print('PASS: all new MATLAB source/interface/causality static checks')
