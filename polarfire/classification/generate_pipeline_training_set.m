function [X,Y,info] = generate_pipeline_training_set(nScenes, seed, snrRange, includeChirp, ...
        Fs, sigma2, Nguard, Nref, Pfa, minBurstCells)
%GENERATE_PIPELINE_TRAINING_SET  Labelled burst features produced by the REAL detection chain.
%   Builds nScenes random 20 ms scenes (3 hops, 1 WiFi-like, 1 drone-ctrl-like, and
%   optionally 1 chirp), runs STFT -> CA-CFAR -> connected regions -> size filter ->
%   extract_features_from_burst exactly as Parts C-F do, and labels each detected region by
%   its largest time-overlap with the injected ground truth.
%   Why: the old training set used clean, noise-free isolated signals, so training features
%   (flat ridge, BW=3.9 kHz) never resembled scene features (noisy, padded regions).
%   Y labels: 'Hopping-tone','WiFi-like','Drone-ctrl-like','CHIRP','(no overlap)'.
%   info: per-class ground-truth event counts and how many were detected (recall).
%   The caller's RNG state is restored on exit.
    s0 = rng; cleaner = onCleanup(@() rng(s0)); %#ok<NASGU>
    rng(seed);
    segLen = 512; hop = segLen/4; win = hann(segLen); U = sum(win.^2);
    segLenF = 256; winF = hann(segLenF); UF = sum(winF.^2);
    N = round(Fs*20e-3); nCols = floor((N-segLen)/hop)+1;
    timeAxis = ((0:nCols-1)*hop + segLen/2)/Fs;
    NrefTot = 2*Nref; alpha = NrefTot*(Pfa^(-1/NrefTot)-1);
    winL = Nguard+Nref; iRows = (winL+1:segLen-winL)';
    classes = {'Hopping-tone','WiFi-like','Drone-ctrl-like','CHIRP'};
    info.classes = classes; info.tot = zeros(1,4); info.hit = zeros(1,4); info.nSpurious = 0;
    X = zeros(0,5); Y = cell(0,1);
    for sc = 1:nScenes
        iq = sqrt(sigma2/2)*(randn(N,1)+1j*randn(N,1));
        kinds = [1 1 1 2 3]; if includeChirp, kinds = [kinds 4]; end
        kinds = kinds(randperm(numel(kinds)));
        cur = round(1.5e-3*Fs); truth = zeros(0,3);
        for kk = kinds
            snr = snrRange(1) + (snrRange(2)-snrRange(1))*rand;
            switch kk
                case 1, s = make_hopping_tone(Fs,1e-3,(rand-0.5)*400e3,snr,sigma2);
                case 2, s = make_wifi_like(Fs,(0.5+rand)*1e-3,(200+300*rand)*1e3,snr,sigma2);
                case 3, s = make_drone_ctrl_like(Fs,(2+2*rand)*1e-3,(rand-0.5)*300e3,(3+4*rand)*1e3,snr,sigma2);
                case 4, s = make_chirp(Fs,3e-3,-100e3,250e3,snr,sigma2);
            end
            n = numel(s); if cur+n >= N-500, break; end
            iq(cur+1:cur+n) = iq(cur+1:cur+n) + s;
            truth(end+1,:) = [kk cur/Fs (cur+n)/Fs]; %#ok<AGROW>
            cur = cur + n + round(500+1000*rand);
        end
        % STFT PSD (same as compute_stft.m)
        P = zeros(segLen,nCols);
        for c = 1:nCols
            P(:,c) = abs(fftshift(fft(iq((c-1)*hop+(1:segLen)).*win))).^2/(Fs*U);
        end
        % Vectorised CA-CFAR, identical rule to ca_cfar_1d.m (cumsum window sums)
        cs = [zeros(1,nCols); cumsum(P,1)];
        refSum = cs(iRows-Nguard,:) - cs(iRows-winL,:) + cs(iRows+winL+1,:) - cs(iRows+Nguard+1,:);
        det = false(segLen,nCols); det(iRows,:) = P(iRows,:) > alpha*refSum/NrefTot;
        labels = label4(det);
        ids = unique(labels(labels>0)); spans = zeros(0,2);
        for id = ids(:)'
            [~,cIdx] = find(labels==id);
            if numel(cIdx) < minBurstCells, continue; end
            tSpan = [min(timeAxis(cIdx)) max(timeAxis(cIdx))] + [-segLen/2 segLen/2]/Fs;
            i0 = max(1,round(tSpan(1)*Fs)); i1 = min(N,round(tSpan(2)*Fs));
            f = extract_features_from_burst(iq(i0:i1), Fs, segLenF, winF, UF);
            best = 0; bo = 0;
            for t = 1:size(truth,1)
                o = min(tSpan(2),truth(t,3)) - max(tSpan(1),truth(t,2));
                if o > bo, bo = o; best = truth(t,1); end
            end
            if best == 0, lab = '(no overlap)'; info.nSpurious = info.nSpurious+1; else, lab = classes{best}; end
            X(end+1,:) = f; Y{end+1,1} = lab; spans(end+1,:) = tSpan; %#ok<AGROW>
        end
        for t = 1:size(truth,1)
            info.tot(truth(t,1)) = info.tot(truth(t,1)) + 1;
            ov = min(spans(:,2),truth(t,3)) - max(spans(:,1),truth(t,2));
            if ~isempty(ov) && any(ov > 0.2*(truth(t,3)-truth(t,2))), info.hit(truth(t,1)) = info.hit(truth(t,1)) + 1; end
        end
    end
end

function labels = label4(mask)
    [nR,nC] = size(mask); labels = zeros(nR,nC); cur = 0;
    for r0 = 1:nR
        for c0 = 1:nC
            if mask(r0,c0) && labels(r0,c0)==0
                cur = cur+1; stack = [r0 c0]; labels(r0,c0) = cur;
                while ~isempty(stack)
                    rc = stack(end,:); stack(end,:) = [];
                    nb = [rc(1)-1 rc(2); rc(1)+1 rc(2); rc(1) rc(2)-1; rc(1) rc(2)+1];
                    for q = 1:4
                        rr = nb(q,1); cc = nb(q,2);
                        if rr>=1 && rr<=nR && cc>=1 && cc<=nC && mask(rr,cc) && labels(rr,cc)==0
                            labels(rr,cc) = cur; stack = [stack; rr cc]; %#ok<AGROW>
                        end
                    end
                end
            end
        end
    end
end
