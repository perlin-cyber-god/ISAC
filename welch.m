%% ========================================================================
%  WELCH'S METHOD, BUILT FROM SCRATCH
%  Goal: understand *why* Welch's method exists, not just how to call pwelch()
%  We go: raw IQ -> naive periodogram (see the problem) -> windowing (fix
%  leakage) -> segment+average (fix variance) -> calibrated PSD in proper
%  units -> validate against known injected SNR -> sanity-check vs pwelch.
% =========================================================================

clear; clc; close all;

%% ------------------------------------------------------------------
%  STEP 0: Build a synthetic IQ signal with a KNOWN answer
%  ------------------------------------------------------------------
%  Physics/motive:
%   We need ground truth to trust an estimator. So we inject a tone of
%   known power into known-power white noise, i.e. a known SNR. If our
%   PSD estimate can recover that SNR (peak power vs noise floor) to
%   within the theoretical accuracy, the estimator is doing its job.
%
%   Complex (IQ) baseband signal, sampled at Fs. A "tone" here is a
%   single complex sinusoid at frequency f0 (positive OR negative freq
%   is meaningful for IQ data, unlike real-only signals).

Fs      = 1e6;          % sample rate, Hz (1 MHz) -- sets Nyquist = Fs/2 or,
                        % for complex baseband, unambiguous range is [-Fs/2, Fs/2]
Ttotal  = 0.05;         % total record length, seconds
N       = round(Fs*Ttotal);   % total number of IQ samples
t       = (0:N-1).'/Fs;

f0      = 123.4e3;      % tone frequency, Hz (deliberately not a bin-centered
                         % value -- this is what causes leakage; realistic)
sigPow  = 1;            % desired signal power (linear, e.g. Watts into 1 ohm)
SNR_dB  = 10;           % target SNR
noisePow = sigPow / 10^(SNR_dB/10);

sigAmp  = sqrt(sigPow);                        % |A|^2 = sigPow for a complex tone
signal  = sigAmp * exp(1j*2*pi*f0*t);

noise   = sqrt(noisePow/2) * (randn(N,1) + 1j*randn(N,1)); % /2 splits power
                                                             % equally between I and Q
iq = signal + noise;

fprintf('--- Ground truth ---\n');
fprintf('Fs = %.0f Hz, N = %d samples, duration = %.3f ms\n', Fs, N, Ttotal*1e3);
fprintf('Tone at f0 = %.1f kHz, signal power = %.3f, noise power = %.3f, SNR = %.1f dB\n\n', ...
    f0/1e3, sigPow, noisePow, SNR_dB);

figure('Name','Step 0: Raw IQ data');
subplot(2,1,1);
plot(t*1e6, real(iq), 'b'); hold on; plot(t*1e6, imag(iq), 'r');
xlim([0 50]); xlabel('Time (\mus)'); ylabel('Amplitude');
legend('I','Q'); title('Raw IQ samples (first 50 \mus) -- you cannot see the tone by eye, buried in noise');
subplot(2,1,2);
plot(t*1e3, abs(iq));
xlabel('Time (ms)'); ylabel('|IQ|'); title('Envelope -- still no obvious structure');

%% ====================================================================
%  STEP 1: THE NAIVE PERIODOGRAM  -- and why it's not good enough
%  ====================================================================
%  Motive: The most obvious thing to do is take the FFT of the WHOLE
%  N-sample record, magnitude-square it, and call that "the spectrum".
%  This is called the PERIODOGRAM. Physically it is an estimate of the
%  power spectral density (PSD), i.e. power per unit frequency (W/Hz).
%
%  Why magnitude-squared and not just the FFT?
%   Power ~ (amplitude)^2. FFT gives you a complex amplitude/frequency
%   coefficient per bin; you square its magnitude to get power in that bin.
%
%  Why divide by (Fs*N)?
%   This is where "PSD calibration" comes in. Parseval's theorem says
%   total energy in time domain = total energy in frequency domain.
%   To convert an FFT's raw bin energy into a POWER SPECTRAL DENSITY
%   (units of Watts/Hz, i.e. power per unit bandwidth, so that the
%   result doesn't change if you just record for longer or sample faster)
%   you must normalize by both N (FFT convention) and Fs (bin width in Hz
%   is Fs/N, so dividing by that spreads the energy correctly per Hz).
%
%   Periodogram formula (one-sided is for real signals; we have complex
%   IQ so we keep the full two-sided spectrum from -Fs/2 to +Fs/2):
%       P(f_k) = |X(f_k)|^2 / (Fs * N)
%   where X = fft(x).

X = fftshift(fft(iq));
f_axis = (-N/2:N/2-1).' * (Fs/N);     % frequency axis, Hz, centered at 0

P_periodogram = (abs(X).^2) / (Fs*N);  % units: W/Hz (assuming iq is in volts/sqrt(ohm) etc.)

figure('Name','Step 1: Naive periodogram');
plot(f_axis/1e3, 10*log10(P_periodogram));
xlabel('Frequency (kHz)'); ylabel('PSD (dB/Hz)');
title('Single-record periodogram: tone visible, but VERY noisy/spiky floor');
grid on;

%% THE PROBLEM WITH THE PERIODOGRAM: it's a noisy estimator
%  ------------------------------------------------------------------
%  Key statistical fact: the periodogram is an UNBIASED but
%  INCONSISTENT estimator of the true PSD. "Inconsistent" means: even
%  as you take more and more samples (bigger N), the VARIANCE of each
%  point in the periodogram does NOT go down. It stays at ~100% of the
%  true value (each bin's power estimate is chi-squared distributed
%  with only 2 degrees of freedom, regardless of N). More data just
%  gives you finer frequency RESOLUTION, not a smoother/more reliable
%  curve. You can see this yourself:

N1 = N; N2 = 4*N;
t2 = (0:N2-1).'/Fs;
iq2 = sigAmp*exp(1j*2*pi*f0*t2) + sqrt(noisePow/2)*(randn(N2,1)+1j*randn(N2,1));
X2 = fftshift(fft(iq2));
f2 = (-N2/2:N2/2-1).'*(Fs/N2);
P2 = abs(X2).^2/(Fs*N2);

figure('Name','Step 1b: more data does NOT reduce periodogram noise');
subplot(2,1,1); plot(f_axis/1e3, 10*log10(P_periodogram)); grid on;
title(sprintf('N = %d samples',N1)); xlabel('kHz'); ylabel('dB/Hz');
subplot(2,1,2); plot(f2/1e3, 10*log10(P2)); grid on;
title(sprintf('N = %d samples (4x more data)',N2)); xlabel('kHz'); ylabel('dB/Hz');
sgtitle('Same noise floor "roughness" despite 4x the data -- resolution improved, variance did not');

%% ====================================================================
%  STEP 2: WINDOWING -- fixing spectral leakage (a different problem)
%  ====================================================================
%  Motive: The FFT implicitly assumes your N-sample block repeats
%  periodically forever. If f0 doesn't fall exactly on an FFT bin
%  (Fs/N spacing), there's a discontinuity at the block edge when you
%  "wrap it around". That discontinuity's energy SPLATTERS across many
%  frequency bins -- this is LEAKAGE, and it's a bias/resolution issue,
%  completely separate from the periodogram's variance problem above.
%
%  Fix: multiply the segment by a taper (window) that goes smoothly to
%  zero at both ends, so there's no discontinuity to leak. Trade-off:
%  windows widen the main lobe (worse resolution) to suppress sidelobes
%  (less leakage). Rectangular (no window) = best resolution, worst
%  leakage. Hann/Hamming/Blackman = progressively more leakage
%  suppression, more main-lobe widening.

w_rect = ones(N,1);
w_hann = hann(N);

Xr = fftshift(fft(iq .* w_rect));
Xh = fftshift(fft(iq .* w_hann));

% Window power correction: multiplying by a window REMOVES average
% power (since a Hann window is mostly < 1). To keep the PSD amplitude
% calibrated correctly, you must normalize by the window's OWN power,
% not just by N. This correction factor is exactly what "ENBW" (next
% step) formalizes.
Pr = abs(Xr).^2 / (Fs * sum(w_rect.^2));
Ph = abs(Xh).^2 / (Fs * sum(w_hann.^2));

figure('Name','Step 2: Effect of windowing (leakage)');
plot(f_axis/1e3, 10*log10(Pr), 'DisplayName','Rectangular (no window)'); hold on;
plot(f_axis/1e3, 10*log10(Ph), 'DisplayName','Hann window');
xlim([f0/1e3-50, f0/1e3+50]);
xlabel('Frequency (kHz)'); ylabel('PSD (dB/Hz)'); legend;
title('Zoom near the tone: Hann has wider peak but MUCH lower sidelobes/leakage');
grid on;

%% ====================================================================
%  STEP 3: ENBW -- Equivalent Noise Bandwidth
%  ====================================================================
%  Motive: after windowing, "how many Hz wide is one FFT bin, EFFECTIVELY,
%  for the purpose of noise power"? A window spreads each bin's
%  sensitivity over a slightly wider range than the nominal Fs/N. ENBW
%  quantifies this, so that when we read off "noise floor in dB/Hz" and
%  multiply back up by a bandwidth to get total power, we get the RIGHT
%  answer regardless of which window we used.
%
%       ENBW = Fs * sum(w.^2) / (sum(w))^2      [in Hz]
%
%  For rectangular window, ENBW = Fs/N exactly (the nominal bin width).
%  For Hann, ENBW ~= 1.5 * (Fs/N) -- i.e. ~50% wider effective bin,
%  which is the "price" you pay for leakage suppression.

ENBW_rect = Fs * sum(w_rect.^2) / sum(w_rect)^2;
ENBW_hann = Fs * sum(w_hann.^2) / sum(w_hann)^2;
fprintf('ENBW (rectangular) = %.2f Hz  (nominal bin = %.2f Hz)\n', ENBW_rect, Fs/N);
fprintf('ENBW (Hann)        = %.2f Hz  (~1.5x wider, as expected)\n\n', ENBW_hann);

%% ====================================================================
%  STEP 4: WELCH'S METHOD -- fixing the VARIANCE problem, by hand
%  ====================================================================
%  Motive (this is the actual point of the whole exercise):
%   The periodogram (Step 1) has resolution but is noisy forever.
%   Windowing (Step 2) fixed leakage/bias but did nothing for variance.
%   Welch's insight: split the N-sample record into K overlapping
%   segments, window EACH segment, take a periodogram of each, and
%   AVERAGE the K periodograms together.
%
%   Why averaging reduces variance: averaging K independent (or nearly
%   independent, with overlap) noisy estimates of the same true PSD
%   value reduces the variance of the average by roughly a factor of K
%   (central limit theorem / chi-squared with 2K degrees of freedom
%   instead of 2). This is the classic BIAS-VARIANCE TRADEOFF:
%     - Each segment is SHORTER than the full record -> worse frequency
%       resolution (wider main lobe) AND, because it's a shorter
%       rectangular-ish chunk before windowing, technically the same
%       bias character as the periodogram of that short segment.
%     - But you gain K-fold reduction in variance from averaging.
%   You are trading frequency resolution for spectral smoothness/
%   reliability. This is a DELIBERATE, TUNABLE choice (segment length).
%
%   Overlap (typically 50%): without overlap, using K segments means
%   throwing away no data, but each sample is windowed only once, and
%   windows taper to ~0 at their edges, so much of each segment is
%   effectively "wasted" (down-weighted). With 50% overlap, each
%   sample gets a fair, higher-weight look at least once, and you also
%   get twice as many segments (K) from the same total record length,
%   for the same variance-reduction benefit, at the cost of the
%   overlapping segments being statistically somewhat correlated (not
%   perfectly independent, but still a large practical win).

segLen   = 4096;                 % samples per segment (choose based on desired resolution)
overlap  = 0.5;                  % 50% overlap, the conventional choice
step     = round(segLen*(1-overlap));
win      = hann(segLen);
U        = sum(win.^2)/segLen;   % window power normalization constant

nSeg = floor((N - segLen)/step) + 1;
fprintf('Welch setup: segment length = %d samples (%.1f us), %d segments, %.0f%% overlap\n', ...
    segLen, segLen/Fs*1e6, nSeg, overlap*100);
fprintf('Frequency resolution per segment (nominal) ~ Fs/segLen = %.1f Hz\n\n', Fs/segLen);

f_welch = (-segLen/2:segLen/2-1).'*(Fs/segLen);
P_accum = zeros(segLen,1);

for k = 1:nSeg
    startIdx = (k-1)*step + 1;
    seg = iq(startIdx : startIdx+segLen-1);
    segW = seg .* win;
    Xseg = fftshift(fft(segW));
    % Per-segment periodogram, window-power-corrected (as in Step 2/3)
    Pseg = abs(Xseg).^2 / (Fs * segLen * U);
    P_accum = P_accum + Pseg;
end
P_welch = P_accum / nSeg;    % <-- THE AVERAGING STEP: this is the entire idea of Welch's method

figure('Name','Step 4: Welch PSD, built by hand');
plot(f_welch/1e3, 10*log10(P_welch), 'LineWidth', 1.2);
xlabel('Frequency (kHz)'); ylabel('PSD (dB/Hz)');
title(sprintf('Hand-built Welch PSD: %d segments averaged, Hann window, %.0f%% overlap', nSeg, overlap*100));
grid on;

%% ------------------------------------------------------------------
%  Side-by-side: periodogram vs. Welch, same data
%  ------------------------------------------------------------------
figure('Name','Step 4b: Periodogram vs Welch, same record');
plot(f_axis/1e3, 10*log10(Pr), 'Color',[0.7 0.7 0.7], 'DisplayName','Full-length periodogram (rect)'); hold on;
plot(f_welch/1e3, 10*log10(P_welch), 'b', 'LineWidth',1.4, 'DisplayName','Welch (this script)');
xlabel('Frequency (kHz)'); ylabel('PSD (dB/Hz)'); legend;
title('Welch trades resolution for a MUCH smoother/more trustworthy noise floor');
grid on;

%% ====================================================================
%  STEP 5: VALIDATE against the known-injected SNR
%  ====================================================================
%  Motive: don't just trust that the curve "looks nice" -- check numbers.
%  Recovered SNR = (peak power above floor) integrated appropriately,
%  compared to the true 10 dB we injected.

noiseFloor_lin = median(P_welch);                       % robust floor estimate, W/Hz
[peakPow, peakIdx] = max(P_welch);
peakFreq = f_welch(peakIdx);

% Total signal power = integral of the "excess" PSD around the peak over
% frequency = (peak - floor) * ENBW_of_this_window, approximately, since
% a tone convolved with the window's main lobe spreads its total power
% across a band of width ~ENBW of the *segment* window.
ENBW_seg = Fs * sum(win.^2)/sum(win)^2;
recoveredSigPow = (peakPow - noiseFloor_lin) * ENBW_seg;
recoveredNoisePow = noiseFloor_lin * (Fs);  % total noise power = floor(W/Hz) * total BW(Hz)

recoveredSNR_dB = 10*log10(recoveredSigPow / (noiseFloor_lin*ENBW_seg + 1e-30) ...
                            / ( (noisePow) / (noisePow) )); %#ok<NASGU>
% Simpler, more standard check: compare peak-above-floor directly to
% (true signal power / ENBW) since PSD height = power/bandwidth.
expectedPeakHeight_dB = 10*log10(sigPow/ENBW_seg);
expectedFloor_dB      = 10*log10(noisePow/Fs);

fprintf('--- Validation vs ground truth ---\n');
fprintf('Detected peak at %.2f kHz (true f0 = %.2f kHz)\n', peakFreq/1e3, f0/1e3);
fprintf('Measured peak height : %6.2f dB/Hz | expected (~) : %6.2f dB/Hz\n', ...
    10*log10(peakPow), expectedPeakHeight_dB);
fprintf('Measured noise floor : %6.2f dB/Hz | expected (~) : %6.2f dB/Hz\n', ...
    10*log10(noiseFloor_lin), expectedFloor_dB);
fprintf('=> Measured SNR-related peak-to-floor gap: %.2f dB (true injected SNR = %.1f dB)\n\n', ...
    10*log10(peakPow) - 10*log10(noiseFloor_lin), SNR_dB);

%% ====================================================================
%  STEP 6: sanity check vs MATLAB's built-in pwelch
%  ====================================================================
%  Motive: now that you understand every line of the hand-built version,
%  confirm it agrees with the trusted library implementation. Small
%  differences (~fractions of a dB) are expected due to averaging
%  method / detrending / one-sided vs two-sided conventions.

[Pxx_builtin, f_builtin] = pwelch(iq, win, round(segLen*overlap), segLen, Fs, 'centered', 'psd');

figure('Name','Step 6: hand-built Welch vs MATLAB pwelch');
plot(f_welch/1e3, 10*log10(P_welch), 'b', 'LineWidth',1.4, 'DisplayName','Hand-built Welch'); hold on;
plot(f_builtin/1e3, 10*log10(Pxx_builtin), 'r--', 'LineWidth',1.2, 'DisplayName','MATLAB pwelch');
xlabel('Frequency (kHz)'); ylabel('PSD (dB/Hz)'); legend;
title('Agreement check: hand-built implementation vs pwelch()');
grid on;

fprintf('If the blue and red curves overlap closely, the hand-built estimator is correct.\n');
fprintf('Done. Explore: change segLen (resolution vs variance), overlap (0%% vs 50%% vs 75%%),\n');
fprintf('window type (rectwin/hann/hamming/blackman), and SNR_dB to build intuition.\n');