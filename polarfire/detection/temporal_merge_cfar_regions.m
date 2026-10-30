function [spans, nComponents, groupSizes] = temporal_merge_cfar_regions(mask, tAxis, fftLen, Fs, minCells, maxGapFrames)
%TEMPORAL_MERGE_CFAR_REGIONS Group 4-connected CFAR components in time only.
% maxGapFrames=-1: no merging, historical post-size-filter regions.
% maxGapFrames= 0: merge components sharing an STFT time column.
% maxGapFrames= 1: also merge if their occupied columns are adjacent.
% maxGapFrames= 2: allow one empty time column between occupied supports.
% IMPORTANT: No frequency dilation. Simultaneous emitters CAN be merged;
% evaluate that explicitly using ground-truth labels at the scoring stage.
% The function has no access to ground truth, waveform class or IQ.
[nR,nC] = size(mask);
if numel(tAxis) ~= nC, error('tAxis length must match mask columns'); end
if maxGapFrames < -1 || maxGapFrames ~= round(maxGapFrames)
    error('maxGapFrames must be -1, 0, 1, ...');
end
visited = false(nR,nC);
pixels = find(mask);
queue = zeros(numel(pixels),1);
intervals = zeros(0,2);
for z = 1:numel(pixels)
    first = pixels(z);
    if visited(first), continue; end
    head = 1; tail = 1; queue(1) = first; visited(first) = true;
    colStart = floor((first-1)/nR)+1;
    colEnd = colStart;
    while head <= tail
        u = queue(head); head = head+1;
        c = floor((u-1)/nR)+1;
        r = u-(c-1)*nR;
        colStart = min(colStart,c); colEnd = max(colEnd,c);
        % 4-connected neighbors, checking each boundary explicitly.
        if r>1
            v=u-1;
            if mask(v) && ~visited(v), tail=tail+1; queue(tail)=v; visited(v)=true; end
        end
        if r<nR
            v=u+1;
            if mask(v) && ~visited(v), tail=tail+1; queue(tail)=v; visited(v)=true; end
        end
        if c>1
            v=u-nR;
            if mask(v) && ~visited(v), tail=tail+1; queue(tail)=v; visited(v)=true; end
        end
        if c<nC
            v=u+nR;
            if mask(v) && ~visited(v), tail=tail+1; queue(tail)=v; visited(v)=true; end
        end
    end
    if tail>=minCells
        intervals(end+1,:) = [colStart,colEnd]; %#ok<AGROW>
    end
end
nComponents = size(intervals,1);
if nComponents == 0
    spans=zeros(0,2); groupSizes=zeros(0,1); return;
end
if maxGapFrames == -1
    merged = intervals;
    groupSizes=ones(nComponents,1);
else
    intervals=sortrows(intervals,[1 2]);
    merged=zeros(0,2);
    groupSizes=zeros(0,1);
    current=intervals(1,:); nIn=1;
    for i=2:nComponents
        % E.g. gap=1 permits immediately adjacent occupied columns.
        if intervals(i,1) <= current(2)+maxGapFrames
            current(2)=max(current(2),intervals(i,2)); nIn=nIn+1;
        else
            merged(end+1,:)=current; %#ok<AGROW>
            groupSizes(end+1,1)=nIn; %#ok<AGROW>
            current=intervals(i,:); nIn=1;
        end
    end
    merged(end+1,:)=current;
    groupSizes(end+1,1)=nIn;
end
halfWindow=fftLen/(2*Fs);
tStart=tAxis(merged(:,1)); tEnd=tAxis(merged(:,2));
spans=[tStart(:)-halfWindow, tEnd(:)+halfWindow];
end
