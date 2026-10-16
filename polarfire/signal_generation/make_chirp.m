function iq = make_chirp(Fs, dur, f_start, f_end, snr_dB, sigma2)
    N = round(dur*Fs); t=(0:N-1).'/Fs; amp = sqrt(sigma2*10^(snr_dB/10));
    kchirp = (f_end-f_start)/dur;
    iq = amp*exp(1j*2*pi*(f_start*t + 0.5*kchirp*t.^2));
end
