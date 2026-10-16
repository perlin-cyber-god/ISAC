function iq = make_hopping_tone(Fs, dur, hopFreq, snr_dB, sigma2)
    N = round(dur*Fs); t=(0:N-1).'/Fs; amp = sqrt(sigma2*10^(snr_dB/10));
    iq = amp*exp(1j*2*pi*hopFreq*t);
end
