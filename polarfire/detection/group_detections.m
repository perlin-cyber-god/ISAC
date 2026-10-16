%% Connected-component grouping and size filtering
% Refactored from the corresponding block of the original 1496-line script.
%% ====================================================================
%  PART E: CONNECTED-REGION GROUPING -- detections into discrete bursts
%  ====================================================================
[nRows,nColsMask] = size(detMask);
labels = zeros(nRows,nColsMask); curLabel=0;
for r0=1:nRows
    for c0=1:nColsMask
        if detMask(r0,c0) && labels(r0,c0)==0
            curLabel=curLabel+1; stack=[r0 c0]; labels(r0,c0)=curLabel;
            while ~isempty(stack)
                rc=stack(end,:); stack(end,:)=[];
                neigh=[rc(1)-1 rc(2); rc(1)+1 rc(2); rc(1) rc(2)-1; rc(1) rc(2)+1];
                for nn=1:4
                    rr=neigh(nn,1); cc=neigh(nn,2);
                    if rr>=1&&rr<=nRows&&cc>=1&&cc<=nColsMask&&detMask(rr,cc)&&labels(rr,cc)==0
                        labels(rr,cc)=curLabel; stack=[stack;rr cc]; %#ok<AGROW>
                    end
                end
            end
        end
    end
end
minBurstCells = 6;
burstIDs = unique(labels(labels>0));
validBursts = burstIDs(histc(labels(labels>0), burstIDs) >= minBurstCells); %#ok<HISTC>
fprintf('=== Part E ===\nRaw regions: %d | kept as real bursts: %d\n\n', numel(burstIDs), numel(validBursts));

%% ---- E1: which connected regions survived the size filter ----
%  Motive: shows exactly what got kept as a "real burst" (green) vs
%  thrown out as an isolated false-alarm speck (red) -- the direct
%  visual outcome of the CFAR+grouping steps combined.
keptMask = ismember(labels, validBursts) & labels>0;
discardedMask = labels>0 & ~keptMask;
figure('Name','Part E1: kept bursts (green) vs discarded specks (red)');
overlay = zeros(nRows,nColsMask,3);
overlay(:,:,1) = discardedMask; overlay(:,:,2) = keptMask;
image(timeAxis*1e3, freqAxis/1e3, overlay); axis xy;
xlabel('Time (ms)'); ylabel('Frequency (kHz)');
title('Green = kept as a real burst | Red = discarded (< min cell count, isolated false alarm)');
subtitle(sprintf('Size filter: keep connected regions with >= %d cells', minBurstCells));

