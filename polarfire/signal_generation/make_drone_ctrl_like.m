function iq = make_drone_ctrl_like(Fs, dur, carrierFreq, beaconRate, snr_dB, sigma2)
    N = round(dur*Fs); t=(0:N-1).'/Fs; amp = sqrt(sigma2*10^(snr_dB/10));
    keyPeriod = 1/beaconRate; dutyOn = 0.4;
    keying = mod(t, keyPeriod) < (dutyOn*keyPeriod);
    iq = amp*keying.*exp(1j*2*pi*carrierFreq*t);
end
