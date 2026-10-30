function [groups,diag] = residual_gated_line_groups(P,mask,tAxis,nfft,Fs,minCells,opts)
%RESIDUAL_GATED_LINE_GROUPS Conservative spectral-line/residual model selection.
% Exploratory, source-blind two-model comparison. First obtain one time-only
% group; a split proposed by spectral_line_separate_groups is accepted ONLY
% if the line is outside the central energy-bearing residual frequency band.
% Uses observed PSD and CFAR mask only; NO clean source or oracle SNR.
% This prevents mistaking internal multitone carriers for distinct emitters.
% It does not separate co-channel waveforms and is not sample cancellation.
if nargin<7, opts=struct(); end
if ~isfield(opts,'marginHz'), opts.marginHz=12e3; end
if ~isfield(opts,'tailFraction'), opts.tailFraction=0.025; end
if ~isfield(opts,'minTimeOverlap'), opts.minTimeOverlap=0.6; end
if ~isfield(opts,'minResidualHz'), opts.minResidualHz=100e3; end
[groups,~]=tf_band_merge_cfar_regions(mask,tAxis,nfft,Fs,minCells,0,Inf);
diag=struct('attempted',0,'accepted',0,'rejectedEnvelope',0,'rejectedTime',0,'rejectedShape',0);
[proposal,info]=spectral_line_separate_groups(P,mask,tAxis,nfft,Fs,minCells);
if info.accepted==0 || isempty(groups),return;end
% We intentionally preserve time-only groups unless each proposed split
% corresponds to exactly one current group. This is a conservative gate.
for j=numel(groups):-1:1
 basePix=groups(j).pixelIdx(:);
 hits=[];
 for k=1:numel(proposal)
  if all(ismember(proposal(k).pixelIdx(:),basePix))
   hits(end+1)=k; %#ok<AGROW>
  end
 end
 if numel(hits)~=2,continue;end
 diag.attempted=diag.attempted+1;
 a=proposal(hits(1));b=proposal(hits(2));
 if (a.frequencyRows(2)-a.frequencyRows(1)) > (b.frequencyRows(2)-b.frequencyRows(1))
  tmp=a;a=b;b=tmp;
 end
 [lineR,lineC]=ind2sub(size(P),a.pixelIdx);
 [resR,resC]=ind2sub(size(P),b.pixelIdx);
 binHz=Fs/nfft;
 if (max(resR)-min(resR))*binHz < opts.minResidualHz || (max(lineR)-min(lineR))>4
  diag.rejectedShape=diag.rejectedShape+1;continue;
 end
 intersectFrames=numel(intersect(unique(lineC),unique(resC)));
 overlap=intersectFrames/max(1,numel(unique(lineC)));
 if overlap < opts.minTimeOverlap
  diag.rejectedTime=diag.rejectedTime+1;continue;
 end
 % Power-weighted residual spectral support. A conservative tail excludes
 % sparse CFAR leakage, but includes persistent broadband carrier energy.
 weights=accumarray(resR,P(b.pixelIdx),[size(P,1) 1],@sum,0);
 weights=max(weights,0);
 if sum(weights)<=0,diag.rejectedShape=diag.rejectedShape+1;continue;end
 cw=cumsum(weights)/sum(weights);
 lo=find(cw>=opts.tailFraction,1,'first');
 hi=find(cw>=1-opts.tailFraction,1,'first');
 lineCenter=median(lineR);
 guard=opts.marginHz/binHz;
 if lineCenter>=lo-guard && lineCenter<=hi+guard
  diag.rejectedEnvelope=diag.rejectedEnvelope+1;continue;
 end
 groups(j)=[];
 groups(end+1)=a;groups(end+1)=b;
 diag.accepted=diag.accepted+1;
end
if numel(groups)>1
 [~,ord]=sort(arrayfun(@(g)g.timeFrames(1),groups));groups=groups(ord);
end
end
