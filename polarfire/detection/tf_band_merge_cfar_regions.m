function [groups, nOriginalComponents] = tf_band_merge_cfar_regions(mask, tAxis, fftLen, Fs, minCells, maxGapFrames, maxFreqGapHz)
%TF_BAND_MERGE_CFAR_REGIONS Experimental frequency-aware CFAR grouping.
%   [groups,nComponents] = tf_band_merge_cfar_regions(mask,tAxis,nfft,Fs,6,0,75000)
%
% Binary CFAR mask -> 4-connected retained components -> graph grouping.
% Components are linked only when BOTH time-frame intervals overlap (or are
% within maxGapFrames) AND frequency-bin intervals overlap (or are within
% maxFreqGapHz). Connected graph components merge transitively.
%
% maxGapFrames=-1: return each original retained component individually.
% maxFreqGapHz=Inf: time-only merger control (reproduces gap=0 association).
%
% WARNING: Bounding-box linkage is a heuristic. Transitive bridges can still
% connect different emitters. This is not source separation. No clean signal,
% class labels or emitter truth are used by this function.
%
% Output struct fields: pixelIdx, timeFrames, frequencyRows, tSpanSeconds,
% fSpanHz, nPixels, nOriginalComponents. Group pixels are the actual detected
% CFAR cells; bounding boxes are metadata and do not fill gaps.

if nargin~=7, error('Expected seven arguments.'); end
[nR,nC]=size(mask);
if numel(tAxis)~=nC || fftLen~=nR || Fs<=0
    error('Invalid CFAR mask, STFT axis or sample rate.');
end
if minCells<1 || minCells~=floor(minCells)
    error('minCells must be a positive integer.');
end
if maxGapFrames< -1 || maxGapFrames~=floor(maxGapFrames)
    error('maxGapFrames must be -1, 0, 1, ...');
end
if maxFreqGapHz<0 || isnan(maxFreqGapHz)
    error('maxFreqGapHz must be nonnegative or Inf.');
end
emptyGroup=struct('pixelIdx',{},'timeFrames',{},'frequencyRows',{}, ...
    'tSpanSeconds',{},'fSpanHz',{},'nPixels',{},'nOriginalComponents',{});
groups=emptyGroup;

% Extract 4-connected components from the mask; no Image Processing Toolbox.
occupied=find(mask);
visited=false(nR,nC);
queue=zeros(numel(occupied),1);
components=struct('pixelIdx',{},'timeFrames',{},'frequencyRows',{});
for i=1:numel(occupied)
    first=occupied(i);
    if visited(first), continue; end
    visited(first)=true;
    head=1;tail=1;queue(1)=first;
    colFirst=floor((first-1)/nR)+1;
    rowFirst=first-(colFirst-1)*nR;
    minC=colFirst;maxC=colFirst;minR=rowFirst;maxR=rowFirst;
    while head<=tail
        u=queue(head);head=head+1;
        c=floor((u-1)/nR)+1;r=u-(c-1)*nR;
        minC=min(minC,c);maxC=max(maxC,c);
        minR=min(minR,r);maxR=max(maxR,r);
        % Explicit 4-connectivity, matching temporal_merge_cfar_regions.m
        neighbors=zeros(4,1); nn=0;
        if r>1, nn=nn+1;neighbors(nn)=u-1; end
        if r<nR,nn=nn+1;neighbors(nn)=u+1;end
        if c>1,nn=nn+1;neighbors(nn)=u-nR;end
        if c<nC,nn=nn+1;neighbors(nn)=u+nR;end
        for j=1:nn
            v=neighbors(j);
            if mask(v) && ~visited(v)
                visited(v)=true;tail=tail+1;queue(tail)=v;
            end
        end
    end
    if tail>=minCells
        components(end+1).pixelIdx=queue(1:tail); %#ok<AGROW>
        components(end).timeFrames=[minC,maxC];
        components(end).frequencyRows=[minR,maxR];
    end
end
nOriginalComponents=numel(components);
if nOriginalComponents==0,return;end

% Determine which component pairs could belong to one event.
nCpt=nOriginalComponents;
adjacency=false(nCpt,nCpt);
if maxGapFrames>=0
    if isinf(maxFreqGapHz), maxGapBins=Inf;
    else, maxGapBins=ceil(maxFreqGapHz*nR/Fs);end
    for a=1:nCpt-1
        A=components(a);
        for b=a+1:nCpt
            B=components(b);
            tTouch=(A.timeFrames(1)<=B.timeFrames(2)+maxGapFrames) && ...
                (B.timeFrames(1)<=A.timeFrames(2)+maxGapFrames);
            fTouch=(A.frequencyRows(1)<=B.frequencyRows(2)+maxGapBins+1) && ...
                (B.frequencyRows(1)<=A.frequencyRows(2)+maxGapBins+1);
            if tTouch && fTouch
                adjacency(a,b)=true;adjacency(b,a)=true;
            end
        end
    end
end

% Group the adjacency graph using a simple work queue.
visitedComp=false(nCpt,1);
for a=1:nCpt
    if visitedComp(a),continue;end
    members=zeros(nCpt,1);
    head=1;tail=1;members(1)=a;visitedComp(a)=true;
    while head<=tail
        u=members(head);head=head+1;
        found=find(adjacency(u,:) & ~visitedComp.');
        for b=found
            visitedComp(b)=true;tail=tail+1;members(tail)=b;
        end
    end
    members=members(1:tail);
    pixels=vertcat(components(members).pixelIdx);
    frameBounds=vertcat(components(members).timeFrames);
    rowBounds=vertcat(components(members).frequencyRows);
    tRange=[min(frameBounds(:,1)),max(frameBounds(:,2))];
    fRange=[min(rowBounds(:,1)),max(rowBounds(:,2))];
    halfWindow=fftLen/(2*Fs);
    next=struct();
    next.pixelIdx=pixels;
    next.timeFrames=tRange;
    next.frequencyRows=fRange;
    next.tSpanSeconds=[tAxis(tRange(1))-halfWindow, tAxis(tRange(2))+halfWindow];
    next.fSpanHz=(fRange-1-floor(nR/2))*Fs/nR;
    next.nPixels=numel(pixels);
    next.nOriginalComponents=numel(members);
    groups(end+1)=next; %#ok<AGROW>
end
if numel(groups)>1
    tStart=arrayfun(@(x)x.timeFrames(1),groups);
    fStart=arrayfun(@(x)x.frequencyRows(1),groups);
    [~,order]=sortrows([tStart(:),fStart(:)],[1 2]);
    groups=groups(order);
end
end
