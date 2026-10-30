function [spans, info] = reconcile_dual_candidates(osSpans, energySpans, minOverlap)
%RECONCILE_DUAL_CANDIDATES Conservative temporal deduplication of two branches.
% This is NOT source separation: time-only candidates cannot distinguish
% simultaneous co-channel or frequency-separated emitters. Preserve OS
% candidates when multiple separate OS spans overlap one energy span;
% record the ambiguity. Independent energy spans are kept.
if nargin<3,minOverlap=0.20;end
if isempty(osSpans),osSpans=zeros(0,2);end
if isempty(energySpans),energySpans=zeros(0,2);end
spans=osSpans;
info=struct('duplicatesRemoved',0,'ambiguousEnergy',0,'unpairedEnergy',0);
for j=1:size(energySpans,1)
 e=energySpans(j,:); duration=max(e(2)-e(1),eps);
 if isempty(osSpans),hits=[];
 else
  common=max(0,min(osSpans(:,2),e(2))-max(osSpans(:,1),e(1)));
  osDur=max(osSpans(:,2)-osSpans(:,1),eps);
  hits=find(common./min(osDur,duration)>=minOverlap);
 end
 if isempty(hits)
  spans(end+1,:)=e;info.unpairedEnergy=info.unpairedEnergy+1; %#ok<AGROW>
 elseif numel(hits)==1
  % Replace the OS span with the inclusive energy envelope. In an isolated
  % event this avoids counting the same emitter twice, but can over-merge
  % overlapped transmissions; this is tested by the separate overlap audit.
  k=hits(1);spans(k,:)=[min(spans(k,1),e(1)),max(spans(k,2),e(2))];
  info.duplicatesRemoved=info.duplicatesRemoved+1;
 else
  % A broadband energy interval cannot assign ownership of several OS
  % detections. Do not erase them or assume they are one emitter.
  info.ambiguousEnergy=info.ambiguousEnergy+1;
 end
end
spans=sortrows(spans,1);
end
