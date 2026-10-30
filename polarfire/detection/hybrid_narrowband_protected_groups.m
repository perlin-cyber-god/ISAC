function [groups,diagnostics] = hybrid_narrowband_protected_groups(mask,tAxis,fftLen,Fs,minCells,opts)
%HYBRID_NARROWBAND_PROTECTED_GROUPS Research-only CFAR mask grouping.
% Protect long, narrow 4-connected regions, then time-merge residual pixels.
% The grouping does NOT use clean-source signals, ground truth, or labels.
% Heuristic is deliberately conservative; multitone carriers can be mistaken
% for individual emitters. Never present output as verified source separation.
if nargin<6,opts=struct();end
if ~isfield(opts,'maxWidthHz'),opts.maxWidthHz=14000;end
if ~isfield(opts,'minDurationFrames'),opts.minDurationFrames=5;end
if ~isfield(opts,'minDominance'),opts.minDominance=0.70;end
if ~isfield(opts,'guardHz'),opts.guardHz=6000;end
if ~isfield(opts,'maxProtected'),opts.maxProtected=2;end
if ~islogical(mask),mask=logical(mask);end
[nr,nc]=size(mask);
if nr~=fftLen || numel(tAxis)~=nc,error('Mismatched mask geometry');end
[raw,~]=tf_band_merge_cfar_regions(mask,tAxis,fftLen,Fs,minCells,-1,0);
% Candidates must be narrow and persist across a large part of their time box.
selected=[]; merit=[];
for k=1:numel(raw)
 r=raw(k).frequencyRows; c=raw(k).timeFrames;
 width=(r(2)-r(1)+1)*Fs/fftLen;dur=c(2)-c(1)+1;
 pix=raw(k).pixelIdx;
 [~,cols]=ind2sub(size(mask),pix);
 occupancy=numel(unique(cols))/dur;
 if width<=opts.maxWidthHz && dur>=opts.minDurationFrames && occupancy>=opts.minDominance
   selected(end+1)=k; merit(end+1)=dur*occupancy; %#ok<AGROW>
 end
end
if ~isempty(selected)
 [~,ix]=sort(merit,'descend');selected=selected(ix(1:min(numel(ix),opts.maxProtected)));
end
protectedMask=false(size(mask));
for j=selected
 protectedMask(raw(j).pixelIdx)=true;
end
% Remove frequency-near pixels only inside the protected candidate's lifespan,
% preserving faraway packets and suppressing bridging pixels around a tone.
maskResidual=mask;
for j=selected
 c=raw(j).timeFrames;r=raw(j).frequencyRows;
 gb=ceil(opts.guardHz*fftLen/Fs);
 rr=max(1,r(1)-gb):min(nr,r(2)+gb);
 maskResidual(rr,c(1):c(2))=false;
end
% Use the native group schema for both branches.
[wide,~]=tf_band_merge_cfar_regions(maskResidual,tAxis,fftLen,Fs,minCells,0,Inf);
% Recover selected raw groups as separate objects.
groups=wide;
for j=selected
 groups(end+1)=raw(j); %#ok<AGROW>
end
if numel(groups)>1
 starts=arrayfun(@(g)g.timeFrames(1),groups);
 [~,ix]=sort(starts);groups=groups(ix);
end
diagnostics=struct('nProtected',numel(selected),'protectedRawIndices',selected,...
 'nResidual',numel(wide),'nRaw',numel(raw),'removedCells',nnz(mask & ~maskResidual));
end
