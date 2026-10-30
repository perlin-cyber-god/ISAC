"""Static source and interface checks only; NOT a MATLAB execution test."""
from pathlib import Path
import re, subprocess, sys
root=Path(__file__).resolve().parents[1]
files = [
 'run_polarfire_end_to_end.m',
 'evaluation/calibrate_e2e_observation_model.m',
 'evaluation/run_e2e_snr_stress_audit.m',
 'evaluation/test_e2e_snr_controls.m',
 'run_polarfire_snr_verification.m',
 'SNR_ROBUSTNESS_VALIDATION.md'
]
for file in files:
 p=root/file
 assert p.is_file(),file
 s=p.read_text()
 assert len(s)>250,file
 if p.suffix=='.m':
  assert s.lstrip().startswith('function '),file
  assert s.rstrip().endswith('end'),file
main=(root/files[0]).read_text()
cal=(root/files[1]).read_text()
stress=(root/files[2]).read_text()
test=(root/files[3]).read_text()
runner=(root/files[4]).read_text()
assert "addParameter(p,'signalSNRDbRange',[8 12]" in main
assert "addParameter(p,'signalSNRDbRange',[8 12]" in cal
assert main.count('pf_e2e_generate_record(Fs,sigma2,N,ch==truthCh(s)')==1
assert 'snrDb,(rand-0.5)*280e3' in main
assert 'truthSNRDb(s)=snrDb' in main
assert "'truthSNRDb',truthSNRDb" in main
assert 'r.truthSNRDb' in stress
assert 'calibrate_e2e_observation_model(' in stress
assert "'signalSNRDbRange',band" in stress
assert "'signalSNRDbRange',[0 0]" in test
assert "'signalSNRDbRange',[10 10]" in test
assert "'signalSNRDbRange',[4 0]" in test
assert "'policySpecs',specs" in stress
assert "'saveOutputs',false" in stress
assert "'makePlots',false" in stress
assert "'memoryGuardGiB',5" in stress
assert "'nSeeds',6" in runner
assert 'run_e2e_snr_stress_audit(' in runner
assert "pf_e2e_switch_advance(" not in stress
assert 'truthCh(' not in stress
assert 'iqBank' not in stress
# Budget sanity: 3 bands * 4 scenarios * 2 rates * 6 seeds * 240 slots * 6 policies.
assert 3*4*2*6*240*6==207360
# Cross-check new MATLAB function names against filenames.
for rel in files:
 if not rel.endswith('.m'):continue
 src=(root/rel).read_text().splitlines()[0]
 fname=Path(rel).stem
 assert re.search(r'\b'+re.escape(fname)+r'\s*\(',src), (rel,src)
subprocess.run([sys.executable,str(root/'analysis/test_reference_switching_math.py')],check=True)
print('PASS: SNR sweep static interfaces, causality guard, defaults, memory guards, policy count')
print('NOTE: No MATLAB installed; runtime and measured robustness remain unverified.')
