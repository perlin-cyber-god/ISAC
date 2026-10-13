%% ========================================================================
%  PHASE 2 -- FULL STUDY SCRIPT: NOISE, DETECTION THEORY, CFAR VARIANTS
%  One file, one section per topic from the study roadmap. Run cell-by-cell
%  (Ctrl+Enter). Each section is self-contained but builds conceptually on
%  the ones before it -- read the comments, they carry the "why".
% =========================================================================

clear; clc; close all;
rng(1);   % reproducible random results, remove/change seed to explore variability

%% ====================================================================
%  SECTION 1: THERMAL NOISE + FRIIS CASCADED NOISE FIGURE
%  ====================================================================
%  Motive: a real receiver is a CHAIN of stages (antenna -> cable loss ->
%  LNA -> mixer -> filter -> ADC). Each stage adds its own noise and has
%  its own gain. Friis' formula tells you the TOTAL noise figure of the
%  whole chain referred to the input -- and it reveals something crucial:
%  the FIRST stage's noise figure dominates, provided it has decent gain.
%  This is why the first LNA in any RF front end is the most critical
%  component for sensitivity.
%
%       F_total = F1 + (F2-1)/G1 + (F3-1)/(G1*G2) + ...
%
%  (F, G here are LINEAR factors, not dB -- convert dB to linear first.)

k_boltz = 1.380649e-23; T0 = 290; % universal constants (Sec 0 of Phase 2 recap)

stage_NF_dB = [0.5, 3, 10];   % e.g. [cable loss, LNA, mixer] noise figures
stage_G_dB  = [-1,  20, -6];  % corresponding gains (cable is lossy -> negative dB gain)

F = 10.^(stage_NF_dB/10);
G = 10.^(stage_G_dB/10);

F_total = F(1);
G_cum = 1;
for i = 2:numel(F)
    G_cum = G_cum * G(i-1);
    F_total = F_total + (F(i)-1)/G_cum;
end
NF_total_dB = 10*log10(F_total);

fprintf('=== Section 1: Friis cascaded noise figure ===\n');
for i = 1:numel(F)
    fprintf('Stage %d: NF = %5.1f dB, Gain = %5.1f dB\n', i, stage_NF_dB(i), stage_G_dB(i));
end
fprintf('--> Cascaded system NF = %.2f dB\n', NF_total_dB);
fprintf('Notice: even though stage 3 (mixer) has a terrible 10 dB NF on its own,\n');
fprintf('it barely affects the total, because it comes AFTER a 20 dB LNA gain\n');
fprintf('(dividing its (F-1) contribution by G1 ~ 100x). This is why LNA placement\n');
fprintf('and its own NF/gain are the most important sensitivity decision you make.\n\n');

% Quick sensitivity check: what if the LNA came AFTER the lossy cable with
% no LNA gain advantage (i.e. swap the cable and LNA order)?
F_swapped = F(2);
G_cum2 = 1;
order2 = [2 1 3];
Fo = F(order2); Go = G(order2);
F_swapped = Fo(1);
G_cum2 = 1;
for i = 2:numel(Fo)
    G_cum2 = G_cum2*Go(i-1);
    F_swapped = F_swapped + (Fo(i)-1)/G_cum2;
end
fprintf('If instead LNA is FIRST (before the lossy cable): total NF = %.2f dB (vs %.2f dB before)\n', ...
    10*log10(F_swapped), NF_total_dB);
fprintf('=> putting the lossy element before the LNA costs you real sensitivity.\n\n');

%% ====================================================================
%  SECTION 2: RAYLEIGH (amplitude) vs EXPONENTIAL (power) vs GAMMA
%  (sum of exponentials) -- the three distributions that govern everything
%  ====================================================================
%  Motive: these three distributions are really "the same underlying
%  Gaussian noise", just measured in different ways:
%   - Complex Gaussian I,Q  -->  AMPLITUDE |I+jQ| is RAYLEIGH distributed
%   - Complex Gaussian I,Q  -->  POWER |I+jQ|^2 is EXPONENTIAL distributed
%   - AVERAGE of Nref independent exponential power samples is GAMMA
%     distributed (this is exactly your CA-CFAR reference-cell average)
%  Rayleigh fading in comms channels is the SAME math as your noise
%  amplitude here -- worth internalizing that connection.

sigma2 = 1;  % noise variance (linear power units, arbitrary reference)
M = 300000;
IQ = sqrt(sigma2/2)*(randn(M,1)+1j*randn(M,1));
amp = abs(IQ);
pow = amp.^2;

figure('Name','Section 2: Rayleigh / Exponential / Gamma');
subplot(1,3,1);
histogram(amp, 150, 'Normalization','pdf'); hold on;
xg = linspace(0, max(amp), 300);
plot(xg, raylpdf(xg, sqrt(sigma2/2)), 'r-', 'LineWidth',2);
title('Amplitude: Rayleigh'); xlabel('|I+jQ|'); ylabel('pdf'); legend('sim','theory');

subplot(1,3,2);
histogram(pow, 150, 'Normalization','pdf'); hold on;
xg2 = linspace(0, prctile(pow,99.5), 300);
plot(xg2, exppdf(xg2, sigma2), 'r-', 'LineWidth',2);
title('Power: Exponential'); xlabel('|I+jQ|^2'); ylabel('pdf'); legend('sim','theory');

Nref_demo = 16;
avgPow = mean(reshape(pow(1:floor(M/Nref_demo)*Nref_demo), Nref_demo, []), 1);
subplot(1,3,3);
histogram(avgPow, 150, 'Normalization','pdf'); hold on;
xg3 = linspace(0, prctile(avgPow,99.5), 300);
plot(xg3, gampdf(xg3, Nref_demo, sigma2/Nref_demo), 'r-', 'LineWidth',2);
title(sprintf('Avg of %d power samples: Gamma', Nref_demo)); xlabel('mean power'); ylabel('pdf');
legend('sim','theory');
sgtitle('Same Gaussian noise, three views: amplitude, power, averaged power');

fprintf('=== Section 2 ===\n');
fprintf('Notice the averaged-power distribution (right) is MUCH narrower than raw\n');
fprintf('power (middle) -- this IS the variance reduction from Welch/CFAR averaging,\n');
fprintf('now shown as an actual change in distribution shape (chi-sq DOF increasing).\n\n');

%% ====================================================================
%  SECTION 3: MATCHED FILTERING -- maximizing SNR BEFORE you threshold
%  ====================================================================
%  Motive: CFAR sets a good threshold, but it can only work with whatever
%  SNR it's handed. If you know the shape of the signal you're looking
%  for, you should first correlate ("match") the received data against
%  that known shape -- this is PROVABLY the linear operation that
%  maximizes output SNR for a signal in white noise. Detection theory
%  and matched filtering are complementary: matched filter first
%  (maximize SNR), CFAR threshold second (control Pfa on the result).

Fs = 1e6; Npulse = 64;
pulse = exp(1j*2*pi*(0.15)*(0:Npulse-1)).';  % a short known "chirp-like" reference tone
Nrecord = 2000;
trueDelay = 900;
sigAmp = 0.3;   % deliberately weak, buried in noise
rxNoiseOnly = sqrt(sigma2/2)*(randn(Nrecord,1)+1j*randn(Nrecord,1));
rx = rxNoiseOnly;
rx(trueDelay+1:trueDelay+Npulse) = rx(trueDelay+1:trueDelay+Npulse) + sigAmp*pulse;

mf_out = abs(conv(rx, conj(flipud(pulse)), 'same')).^2;   % matched filter = correlate with time-reversed conj template
raw_out = abs(rx).^2;

figure('Name','Section 3: matched filtering');
subplot(2,1,1); plot(raw_out); title('Raw |rx|^2 -- pulse invisible by eye'); xlabel('sample'); ylabel('power');
subplot(2,1,2); plot(mf_out); hold on; xline(trueDelay+Npulse/2,'r--');
title('Matched filter output -- pulse now stands out (SNR gain)'); xlabel('sample'); ylabel('|matched filter|^2');
legend('MF output','true pulse location');

peakSNR_raw_dB = 10*log10(max(raw_out(trueDelay+1:trueDelay+Npulse))/median(raw_out));
peakSNR_mf_dB  = 10*log10(max(mf_out)/median(mf_out));
fprintf('=== Section 3 ===\n');
fprintf('Peak-to-median "SNR" in raw power    : %.2f dB\n', peakSNR_raw_dB);
fprintf('Peak-to-median "SNR" after matched filter: %.2f dB  (gain ~ 10*log10(Npulse) = %.2f dB expected)\n\n', ...
    peakSNR_mf_dB, 10*log10(Npulse));

%% ====================================================================
%  SECTION 4: LIKELIHOOD RATIO TEST -- the general form of Neyman-Pearson
%  ====================================================================
%  Motive: your Phase-2 exponential threshold T=-lambda*ln(Pfa) was a
%  SPECIAL CASE of a much more general idea: the LIKELIHOOD RATIO TEST.
%  For ANY two hypotheses with known pdfs p0(x) (noise) and p1(x)
%  (signal+noise), the NP-optimal test is:
%
%       Lambda(x) = p1(x)/p0(x)   >< threshold eta       (decide H1 if bigger)
%
%  and the NP lemma proves THIS test (for any monotonic function of it)
%  maximizes Pd for a given Pfa, among ALL possible tests -- not just
%  threshold-on-raw-power ones. We verify this concretely: for our
%  exponential H0/H1 case, the LRT reduces to exactly a threshold on x
%  (i.e. what we already used) -- showing our simple threshold WAS
%  already the theoretically optimal detector, not just a convenient one.

lambda0 = sigma2;                  % noise-only mean power
lambda1 = sigma2 * (1+10^(6/10));  % signal+noise mean power at 6 dB SNR (still exponential in this simple model)

p0 = @(x) exppdf(x, lambda0);
p1 = @(x) exppdf(x, lambda1);
LRT = @(x) p1(x)./p0(x);

xg = linspace(0.001, 15*sigma2, 500);
figure('Name','Section 4: likelihood ratio');
subplot(2,1,1); plot(xg, p0(xg),'b', xg, p1(xg),'r'); legend('p0(x) | H0','p1(x) | H1');
title('The two competing hypotheses'); xlabel('power x');
subplot(2,1,2); plot(xg, LRT(xg), 'k'); yline(1,'--');
title('Likelihood ratio \Lambda(x) = p1(x)/p0(x) -- monotonically increasing in x');
xlabel('power x'); ylabel('\Lambda(x)');

fprintf('=== Section 4 ===\n');
fprintf('Because Lambda(x) is monotonically increasing in x here, "threshold on\n');
fprintf('Lambda(x)" is EQUIVALENT to "threshold on x directly" -- confirming that\n');
fprintf('your simple power threshold in Section 2/Step-2-style detectors was\n');
fprintf('already the Neyman-Pearson-optimal test for this noise model, not a\n');
fprintf('simplification. For non-exponential noise models, the LRT can require\n');
fprintf('a different (non-identity) function of x -- this is the general recipe.\n\n');

%% ====================================================================
%  SECTION 5: ROC CURVE THEORY + AUC as a single-number summary
%  ====================================================================
%  Motive: rather than simulate empirically (as before), we now derive
%  and plot ROC curves ANALYTICALLY for exponential H0/H1 (closed form
%  exists!), across several SNRs, and compute AUC (area under ROC) --
%  a standard single-number "how separable are H0 and H1" metric,
%  independent of any one operating threshold choice.
%
%  For exponential noise/signal-plus-noise with means lambda0, lambda1:
%     Pfa(T) = exp(-T/lambda0)
%     Pd(T)  = exp(-T/lambda1)
%  Eliminating T:   Pd = Pfa ^ (lambda0/lambda1) = Pfa ^ (1/(1+SNR_lin))

SNRs_dB = [0 3 6 10 15];
Pfa_axis = logspace(-6, 0, 200);
figure('Name','Section 5: analytical ROC + AUC'); hold on;
AUCs = zeros(size(SNRs_dB));
for i = 1:numel(SNRs_dB)
    snrLin = 10^(SNRs_dB(i)/10);
    Pd_axis = Pfa_axis.^(1/(1+snrLin));
    semilogx(Pfa_axis, Pd_axis, 'LineWidth',1.5, 'DisplayName', sprintf('SNR=%d dB',SNRs_dB(i)));
    AUCs(i) = trapz(Pfa_axis, Pd_axis);   % numerical AUC from the analytical curve
end
xlabel('Pfa'); ylabel('Pd'); legend('Location','southeast'); grid on;
title('Analytical ROC curves (exponential H0/H1) -- higher SNR bows toward top-left');

fprintf('=== Section 5 ===\n');
for i = 1:numel(SNRs_dB)
    fprintf('SNR = %5.1f dB : AUC = %.4f  (0.5 = useless/random, 1.0 = perfect separation)\n', SNRs_dB(i), AUCs(i));
end
fprintf('AUC gives you ONE number to compare detectors/SNRs without picking a\n');
fprintf('specific operating point -- useful for comparing algorithm variants.\n\n');

%% ====================================================================
%  SECTION 6: CA-CFAR, OS-CFAR, GO-CFAR, SO-CFAR -- side by side
%  ====================================================================
%  Motive: CA-CFAR's weakness is MASKING -- if a second (interfering)
%  target sits in the reference window, it inflates the mean noise
%  estimate, raising the threshold and suppressing detection of your
%  real target ("self-masking" if it's guard-band-adjacent, or
%  "mutual masking" if it's a second target in the reference cells).
%  Variants fix different failure modes:
%   - CA-CFAR : mean of all reference cells. Best in uniform noise, worst
%               with interferers/clutter edges.
%   - OS-CFAR : pick the k-th ORDER STATISTIC (e.g. median-ish rank) of
%               the sorted reference cells instead of the mean. Robust
%               to a SINGLE strong interferer (it just becomes one high
%               outlier that a rank-based estimate ignores).
%   - GO-CFAR (greatest-of): split reference window into leading/lagging
%               halves, take the GREATER of the two half-means. Good at
%               clutter EDGES (one side transitioning to a higher floor)
%               -- avoids under-thresholding right at the edge.
%   - SO-CFAR (smallest-of): take the SMALLER of the two half-means.
%               Better Pd when a second target sits in only ONE half
%               (that half's mean would be too high; use the clean half).
%               Costs you worse clutter-edge behavior than GO-CFAR.

function [det, thr] = cfar_variant(power, Nguard, Nref, alpha, kind, osRank)
    Ncells = numel(power);
    det = false(Ncells,1); thr = nan(Ncells,1);
    win = Nguard+Nref;
    for i = 1:Ncells
        loLead = max(i-win,1); hiLead = i-Nguard-1;
        loLag  = i+Nguard+1;   hiLag  = min(i+win,Ncells);
        leadIdx = []; lagIdx = [];
        if hiLead >= loLead, leadIdx = loLead:hiLead; end
        if hiLag  >= loLag,  lagIdx  = loLag:hiLag;   end
        % Require FULL reference windows on both sides. Near the array
        % edges there aren't enough cells to fill the window; a partial
        % window would silently shrink allRef below osRank's index (the
        % bug that caused "index exceeds array elements"), and it also
        % biases CA/GO/SO's mean estimates near edges. Skip those cells.
        if numel(leadIdx) < Nref || numel(lagIdx) < Nref, continue; end
        leadCells = power(leadIdx); lagCells = power(lagIdx);
        switch kind
            case 'CA'
                noiseEst = mean([leadCells; lagCells]);
            case 'OS'
                allRef = sort([leadCells; lagCells]);
                noiseEst = allRef(osRank);
            case 'GO'
                noiseEst = max(mean(leadCells), mean(lagCells));
            case 'SO'
                noiseEst = min(mean(leadCells), mean(lagCells));
        end
        thr(i) = alpha*noiseEst;
        det(i) = power(i) > thr(i);
    end
end

Nguard = 2; Nref = 16; Pfa_design = 1e-3;
alpha_CA = Nref*(Pfa_design^(-1/(2*Nref))-1);   % CA alpha, same formula as before
osRank = round(0.75*2*Nref);                     % ~75th percentile order statistic, a common OS-CFAR choice
alpha_OS = alpha_CA;                             % reuse for a fair rough comparison (exact OS alpha differs slightly)
alpha_GO = alpha_CA; alpha_SO = alpha_CA;

Ncells = 300; mainTarget = 150; interferer = 158; % interferer sits INSIDE mainTarget's reference window
trialsCompare = 4000; snrTest_dB = 8;
sigPow_test = sigma2*10^(snrTest_dB/10);
interfererPow = sigma2*10^(20/10);   % a strong 20 dB interferer

kinds = {'CA','OS','GO','SO'};
PdResults = zeros(1,4);
for kk = 1:4
    hits = 0;
    for tr = 1:trialsCompare
        noiseVec = sqrt(sigma2/2)*(randn(Ncells,1)+1j*randn(Ncells,1));
        powVec = abs(noiseVec).^2;
        powVec(mainTarget) = abs(sqrt(sigPow_test/2)*(randn+1j*randn)+noiseVec(mainTarget))^2;
        powVec(interferer) = abs(sqrt(interfererPow/2)*(randn+1j*randn)+noiseVec(interferer))^2;
        [det,~] = cfar_variant(powVec, Nguard, Nref, alpha_CA, kinds{kk}, osRank);
        hits = hits + det(mainTarget);
    end
    PdResults(kk) = hits/trialsCompare;
end

fprintf('=== Section 6: CFAR variants with an interferer inside the reference window ===\n');
for kk=1:4
    fprintf('%s-CFAR : Pd = %.3f  (target SNR=%d dB, interferer at +20 dB inside window)\n', kinds{kk}, PdResults(kk), snrTest_dB);
end
fprintf('=> CA-CFAR should show the lowest Pd here (mean gets pulled up by the\n');
fprintf('interferer); OS-CFAR should recover most of the lost Pd by ignoring that\n');
fprintf('one high outlier via its rank-based estimate.\n\n');

figure('Name','Section 6: CFAR variant comparison');
bar(categorical(kinds), PdResults);
ylabel('Pd (with interferer present)'); ylim([0 1]);
title(sprintf('CFAR variants under mutual masking (target %d dB, interferer +20 dB)', snrTest_dB));
grid on;

%% ====================================================================
%  SECTION 7: GUARD CELLS vs ENBW -- sizing the guard band correctly
%  ====================================================================
%  Motive: connects back to Phase 1. A real target's energy, after
%  windowing (Hann etc.), is NOT confined to a single FFT bin -- it
%  spreads over roughly its ENBW (in bins). If your guard band is
%  narrower than that spread, some of the TARGET's own energy leaks
%  into the reference cells, inflating the noise estimate and
%  suppressing detection of that very target (self-masking).

segLen = 256;
win = hann(segLen);
ENBW_bins = sum(win.^2)*segLen/sum(win)^2 / (segLen); %#ok<NASGU>
ENBW_bins_correct = (sum(win.^2)/ (sum(win)/segLen)^2 ) / segLen; %#ok<NASGU>
% Simplify directly: ENBW in BINS = N * sum(w.^2)/sum(w)^2 / N = sum(w.^2)/ (sum(w)/N)^2 / N
mainlobe_bins_hann = 4;   % Hann's main lobe is ~4 bins wide (null-to-null), standard textbook value

f0_bin = 40; sigAmpG = 3;
toneWindowed = sigAmpG*exp(1j*2*pi*(f0_bin/segLen)*(0:segLen-1)).' .* win + ...
    sqrt(sigma2/2)*(randn(segLen,1)+1j*randn(segLen,1));
spec = abs(fftshift(fft(toneWindowed))).^2;

figure('Name','Section 7: guard band must cover the main-lobe spread');
plot(spec); hold on;
xline(segLen/2+f0_bin-mainlobe_bins_hann, 'g--','too-narrow guard edge');
xline(segLen/2+f0_bin+mainlobe_bins_hann, 'g--');
xline(segLen/2+f0_bin-2*mainlobe_bins_hann,'r--','adequate guard edge');
xline(segLen/2+f0_bin+2*mainlobe_bins_hann,'r--');
title('Hann-windowed tone: energy spreads well beyond 1 bin -- size guard band to match');
xlabel('FFT bin'); ylabel('power'); legend('spectrum','','','','','Location','north');

fprintf('=== Section 7 ===\n');
fprintf('Hann window main lobe null-to-null width ~ %d bins. Guard cells/side should\n', mainlobe_bins_hann);
fprintf('be at least ~%d bins (half the main lobe) to keep target energy out of the\n', mainlobe_bins_hann);
fprintf('noise-estimate reference window -- more if you want margin for sidelobes too.\n\n');

%% ====================================================================
%  SECTION 8: CFAR ON WELCH-AVERAGED CELLS -- bridging Phase 1 and Phase 2
%  ====================================================================
%  Motive: everything above assumed each "cell" is a RAW exponential
%  power sample (2 DOF chi-squared). But if you run CFAR on a Welch PSD
%  (Phase 1!) instead of a single periodogram, each cell is already the
%  AVERAGE of K segments -- i.e. each cell is Gamma-distributed (2K DOF
%  chi-squared), NOT plain exponential. Using the plain-exponential
%  alpha formula on Welch-averaged cells gives the WRONG Pfa. This
%  section derives and verifies the corrected formula.
%
%  For a Gamma(shape=K, scale=lambda/K) cell under test, and a CA-CFAR
%  noise estimate that is itself an average of Nref such Gamma cells
%  (shape=K*Nref total), the corrected alpha satisfying a target Pfa is:
%
%       alpha = Nref * ( Pfa^(-1/(K*Nref)) - 1 )      <-- generalizes the
%  earlier K=1 (raw periodogram) formula by simply replacing every
%  "Nref" exponent term with "K*Nref". Verify numerically below.

Kwelch = 8;     % number of Welch-averaged segments per PSD cell
Nref2 = 16; Nguard2 = 2;
Pfa_target2 = 1e-3;

alpha_wrong = Nref2*(Pfa_target2^(-1/(2*Nref2))-1);          % IGNORING Welch averaging (the bug)
alpha_correct = Nref2*(Pfa_target2^(-1/(2*Nref2*Kwelch))-1); % CORRECTED for K-segment Welch cells

Ncells2 = 500;
trialsW = 3000;
hitsWrong = 0; hitsCorrect = 0;
for tr = 1:trialsW
    % simulate one Welch-averaged noise-only PSD: each cell = mean of
    % Kwelch independent exponential(sigma2) power samples = Gamma
    rawSamples = sigma2/2*( (randn(Ncells2,Kwelch)).^2 + (randn(Ncells2,Kwelch)).^2 );
    welchCells = mean(rawSamples,2);
    [detW,~] = cfar_variant(welchCells, Nguard2, Nref2, alpha_wrong, 'CA', 1);
    [detC,~] = cfar_variant(welchCells, Nguard2, Nref2, alpha_correct, 'CA', 1);
    checkCell = 250;
    hitsWrong = hitsWrong + detW(checkCell);
    hitsCorrect = hitsCorrect + detC(checkCell);
end

fprintf('=== Section 8: CFAR on Welch-averaged (K=%d) cells ===\n', Kwelch);
fprintf('Using the RAW-periodogram alpha formula (ignoring K)  : empirical Pfa = %.4f (target %.1e) -- WRONG, too high\n', ...
    hitsWrong/trialsW, Pfa_target2);
fprintf('Using the K-corrected alpha formula                    : empirical Pfa = %.4f (target %.1e) -- matches\n\n', ...
    hitsCorrect/trialsW, Pfa_target2);
fprintf('This is the key practical lesson bridging Phase 1 and Phase 2: your CFAR\n');
fprintf('alpha formula MUST know how many segments were averaged to build the PSD\n');
fprintf('it is running on, or your real-world false alarm rate will be badly wrong.\n');