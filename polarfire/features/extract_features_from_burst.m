function feat = extract_features_from_burst(iqSeg, Fs, segLen, win, U)
    Nb = numel(iqSeg);
    if Nb < segLen, iqSeg = [iqSeg; zeros(segLen-Nb,1)]; Nb = segLen; end
    hopF = max(round(segLen/4),1);
    nColsF = max(floor((Nb-segLen)/hopF)+1, 1);
    freqAxisF = (-segLen/2:segLen/2-1).'*(Fs/segLen);
    ridge = nan(nColsF,1);
    for c = 1:nColsF
        idx = (c-1)*hopF + (1:segLen);
        if idx(end) > Nb, idx = Nb-segLen+1:Nb; end
        X = fftshift(fft(iqSeg(idx).*win));
        [~,pkIdx] = max(abs(X).^2);
        ridge(c) = freqAxisF(pkIdx);
    end
    centerFreq = mean(ridge);
    BW = (max(ridge)-min(ridge)) + Fs/segLen;
    duration = numel(iqSeg)/Fs;
    instBW = std(ridge)*2;
    alphaCandidates = linspace(1e3, 20e3, 60);
    pow_n = abs(iqSeg).^2; nvec=(0:numel(iqSeg)-1).';
    Rmag = zeros(size(alphaCandidates));
    for ai=1:numel(alphaCandidates)
        Rmag(ai) = abs(sum(pow_n.*exp(-1j*2*pi*alphaCandidates(ai)*nvec/Fs)))/numel(iqSeg);
    end
    cyclicStrength = max(Rmag)/mean(pow_n);
    feat = [centerFreq/1e3, BW/1e3, duration*1e3, instBW/1e3, cyclicStrength];
end
