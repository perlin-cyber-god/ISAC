function feat = extract_features(iqSeg, Fs, segLen, win, U)
%EXTRACT_FEATURES Public wrapper for the project's burst feature extractor.
feat = extract_features_from_burst(iqSeg, Fs, segLen, win, U);
end
%