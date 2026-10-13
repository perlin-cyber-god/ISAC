clear; clc; close all;
Ac=1; fc=10000; fs=500000; T=0.02;
t = 0:1/fs:T-1/fs; N=length(t);

function [mixed, rec] = coherent_demod(s, fc, fs, cutoff, t)
    local_carrier = cos(2*pi*fc*t);
    mixed = s .* local_carrier;
    [b,a] = butter(6, cutoff/(fs/2), 'low');
    rec = filtfilt(b, a, mixed) * 2;   % gain correction
end

function [amp, freq] = estimate_amp_freq(sig, fs)
    N = length(sig);
    steady = sig(round(0.2*N):round(0.8*N));
    amp = sqrt(2)*sqrt(mean(steady.^2));
    Nfft = length(steady);
    win = hann(Nfft)';
    S = abs(fft(steady.*win));
    S = S(1:floor(Nfft/2));
    freqs = (0:floor(Nfft/2)-1)*(fs/Nfft);
    [~, idx] = max(S(2:end)); idx = idx+1;
    freq = freqs(idx);
end

results = {};

% --- C.1: amplitude variation ---
fm = 1000;
Am_list = [1.0 2.0 0.5]; labels1 = {'Normal amplitude','High amplitude','Low amplitude'};
for i=1:3
    Am = Am_list(i);
    m = Am*cos(2*pi*fm*t); c = Ac*cos(2*pi*fc*t); s = m.*c;
    [mixed, rec] = coherent_demod(s, fc, fs, 1.5*fm, t);
    [amp_est, freq_est] = estimate_amp_freq(rec, fs);
    amp_err = abs(Am-amp_est)/Am*100;
    freq_err = abs(fm-freq_est)/fm*100;
    fprintf('%-20s Am=%.2f fm=%.2fkHz -> RecAmp=%.4f RecFreq=%.4fkHz AmpErr=%.3f%% FreqErr=%.3f%%\n', ...
        labels1{i}, Am, fm/1000, amp_est, freq_est/1000, amp_err, freq_err);
end

% --- C.2: frequency variation ---
Am = 1.0;
fm_list = [10000 15000]; labels2 = {'Equal frequency','Higher message frequency'};
for i=1:2
    fm = fm_list(i);
    m = Am*cos(2*pi*fm*t); c = Ac*cos(2*pi*fc*t); s = m.*c;
    if fm < fc
        cutoff = min(1.5*fm, 0.9*fc);
    else
        cutoff = 0.9*fc;
    end
    [mixed, rec] = coherent_demod(s, fc, fs, cutoff, t);
    [amp_est, freq_est] = estimate_amp_freq(rec, fs);
    amp_err = abs(Am-amp_est)/Am*100;
    freq_err = abs(fm-freq_est)/fm*100;
    fprintf('%-25s fm=%.2fkHz cutoff=%.2fkHz -> RecAmp=%.4f RecFreq=%.4fkHz AmpErr=%.3f%% FreqErr=%.3f%%\n', ...
        labels2{i}, fm/1000, cutoff/1000, amp_est, freq_est/1000, amp_err, freq_err);
end