function spans = fuse_candidate_spans(a,b)
%FUSE_CANDIDATE_SPANS Preserve competing branches: do not time-merge them.
% Concatenate only, so an independent broadband detection cannot erase a
% frequency-specific CFAR candidate. Scoring deduplicates event hits by truth.
if isempty(a),a=zeros(0,2);end
if isempty(b),b=zeros(0,2);end
spans=[a;b];
end
