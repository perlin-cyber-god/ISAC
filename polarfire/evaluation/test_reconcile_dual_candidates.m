function test_reconcile_dual_candidates()
[a,i]=reconcile_dual_candidates([1 2],[1.1 2.1],.2);
assert(size(a,1)==1 && i.duplicatesRemoved==1);
[a,i]=reconcile_dual_candidates([1 2;3 4],[1 4],.2);
assert(size(a,1)==2 && i.ambiguousEnergy==1);
[a,i]=reconcile_dual_candidates(zeros(0,2),[1 2],.2);
assert(size(a,1)==1 && i.unpairedEnergy==1);
[a,i]=reconcile_dual_candidates([1 2],zeros(0,2),.2);
assert(size(a,1)==1 && i.duplicatesRemoved==0);
fprintf('Dual-candidate reconciliation structural tests passed.\n');
end
