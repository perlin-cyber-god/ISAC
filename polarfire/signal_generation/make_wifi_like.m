function iq = make_wifi_like(Fs, dur, bw, snr_dB, sigma2)
    N = round(dur*Fs); nCarriers = 32;
    carrierFreqs = linspace(-bw/2, bw/2, nCarriers);
    t = (0:N-1).'/Fs; sigPow = sigma2*10^(snr_dB/10); ampPer = sqrt(sigPow/nCarriers);
    iq = zeros(N,1);
    for c = 1:nCarriers
        iq = iq + ampPer*exp(1j*(2*pi*carrierFreqs(c)*t + 2*pi*rand));
    end
end
