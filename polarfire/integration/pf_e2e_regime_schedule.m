function [modes,switchSlot,initialMode]=pf_e2e_regime_schedule(truthMode,nSlots)
% Ground-truth simulator ONLY. Never supply 'modes' or 'switchSlot' to a policy.
% The first floor(nSlots/2) slots obey the initial transition law.
% Transition into slot floor(nSlots/2)+1 uses the second transition law.
allowed={'ring','reverse','static','iid'};
mode=char(truthMode);
parts=strsplit(mode,'_to_');
assert(numel(parts)<=2 && all(ismember(parts,allowed)), ...
    'Unknown truthMode / regime-change specification');
initialMode=parts{1};
modes=repmat({initialMode},nSlots,1);
switchSlot=0;
if numel(parts)==2
 switchSlot=floor(nSlots/2)+1;
 modes(switchSlot:end)={parts{2}};
end
end
