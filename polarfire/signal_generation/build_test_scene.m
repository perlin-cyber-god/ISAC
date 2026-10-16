%% Build synthetic test scene and raw-IQ reference plots
% Refactored from the corresponding block of the original 1496-line script.
%% ====================================================================
%  PART B: BUILD THE TEST SCENE -- what the pipeline will actually see
%  ====================================================================
%  Deliberately includes: 3 hops (class = Hopping-tone), 1 WiFi-like
%  burst (class = WiFi-like), 1 drone-ctrl-like burst (class =
%  Drone-ctrl-like), AND 1 CHIRP -- which the classifier was NEVER
%  trained on. The chirp is included on purpose: it's your out-of-
%  distribution sanity check, showing what a shallow classifier does
%  when it meets something genuinely unfamiliar (it will NOT say "I
%  don't know" -- it will confidently pick its nearest trained class,
%  which is exactly the honest limitation worth seeing directly).

Ttotal = 20e-3; N = round(Fs*Ttotal); t=(0:N-1).'/Fs;
iq = sqrt(sigma2/2)*(randn(N,1)+1j*randn(N,1));

trueScene = struct('name',{},'t0',{},'t1',{},'trueClass',{});

hopFreqs = [80e3, -150e3, 30e3]; hopDur=1e-3; hopGap=0.6e-3; tCursor=2e-3;
for h=1:numel(hopFreqs)
    i0=round(tCursor*Fs)+1; i1=i0+round(hopDur*Fs)-1;
    iq(i0:i1) = iq(i0:i1) + make_hopping_tone(Fs,hopDur,hopFreqs(h),11,sigma2);
    trueScene(end+1) = struct('name',sprintf('Hop%d(%.0fkHz)',h,hopFreqs(h)/1e3),'t0',t(i0),'t1',t(i1),'trueClass','Hopping-tone'); %#ok<SAGROW>
    tCursor = tCursor + hopDur + hopGap;
end

wifiStart=6.5e-3; wifiDur=0.8e-3; wifiBW=350e3;
i0w=round(wifiStart*Fs)+1; i1w=i0w+round(wifiDur*Fs)-1;
iq(i0w:i1w) = iq(i0w:i1w) + make_wifi_like(Fs,wifiDur,wifiBW,13,sigma2);
trueScene(end+1) = struct('name','WiFi-like burst','t0',t(i0w),'t1',t(i1w),'trueClass','WiFi-like');

chirpStart=9e-3; chirpDur=3e-3; f_start=-100e3; f_end=250e3;
i0c=round(chirpStart*Fs)+1; i1c=i0c+round(chirpDur*Fs)-1;
iq(i0c:i1c) = iq(i0c:i1c) + make_chirp(Fs,chirpDur,f_start,f_end,12,sigma2);
trueScene(end+1) = struct('name','CHIRP (unseen by classifier!)','t0',t(i0c),'t1',t(i1c),'trueClass','(none - OOD)');

droneStart=14e-3; droneDur=4e-3; droneCF=-50e3; droneBR=6e3;
i0d=round(droneStart*Fs)+1; i1d=i0d+round(droneDur*Fs)-1;
iq(i0d:i1d) = iq(i0d:i1d) + make_drone_ctrl_like(Fs,droneDur,droneCF,droneBR,13,sigma2);
trueScene(end+1) = struct('name','Drone-ctrl-like burst','t0',t(i0d),'t1',t(i1d),'trueClass','Drone-ctrl-like');

fprintf('=== Part B: scene built ===\n');
for s=1:numel(trueScene)
    fprintf('%-24s : %.2f - %.2f ms | true class: %s\n', trueScene(s).name, trueScene(s).t0*1e3, trueScene(s).t1*1e3, trueScene(s).trueClass);
end
fprintf('\n');

%% ---- B1: raw time-domain IQ, with every ground-truth span marked ----
%  Motive: this is what the receiver actually sees before ANY processing
%  -- pure time-domain amplitude. At this level none of the five signals
%  are visually distinguishable from noise or from each other. This plot
%  exists purely to make that fact visible, motivating everything that
%  follows (STFT, CFAR, features, classifier).
figure('Name','Part B1: raw time-domain IQ with ground truth spans marked');
subplot(2,1,1);
plot(t*1e3, real(iq), 'Color',[0.3 0.3 0.8]); hold on;
cols = lines(numel(trueScene));
for s=1:numel(trueScene)
    xline(trueScene(s).t0*1e3, '--', 'Color', cols(s,:));
    xline(trueScene(s).t1*1e3, '--', 'Color', cols(s,:));
end
xlabel('Time (ms)'); ylabel('I (real part)');
title('Real (I) component of the full 20 ms recording');
subtitle('Dashed colored lines = true start/end of each injected signal (see legend-by-color in Part B2)');
subplot(2,1,2);
plot(t*1e3, abs(iq), 'Color',[0.15 0.15 0.15]); hold on;
for s=1:numel(trueScene)
    xline(trueScene(s).t0*1e3, '--', 'Color', cols(s,:));
    xline(trueScene(s).t1*1e3, '--', 'Color', cols(s,:));
end
xlabel('Time (ms)'); ylabel('|IQ| envelope');
title('Envelope -- notice how little of this is visually obvious even knowing exactly where to look');

%% ---- B2: one clean example of each SIGNAL TYPE, isolated, no noise mixing ----
%  Motive: before hunting for these signals inside the noisy 20 ms scene,
%  see each one in isolation -- clean time domain AND frequency domain --
%  so you know exactly what shape you're later trying to detect/classify.
demo_wifi  = make_wifi_like(Fs, 1e-3, 350e3, 15, sigma2);
demo_hop   = make_hopping_tone(Fs, 1e-3, 80e3, 15, sigma2);
demo_drone = make_drone_ctrl_like(Fs, 3e-3, -50e3, 6e3, 15, sigma2);
demo_chirp = make_chirp(Fs, 2e-3, -100e3, 200e3, 15, sigma2);
demoSigs = {demo_wifi, demo_hop, demo_drone, demo_chirp};
demoNames = {'WiFi-like (multi-carrier, wideband)','Hopping-tone (single narrowband tone)', ...
             'Drone-ctrl-like (ON-OFF keyed carrier)','Chirp (linear frequency sweep -- classifier will NEVER see this class)'};
figure('Name','Part B2: one clean isolated example of every signal type used anywhere in this script');
for k=1:4
    subplot(4,2,2*k-1);
    plot((0:numel(demoSigs{k})-1)/Fs*1e6, real(demoSigs{k}));
    xlabel('Time (\mus)'); ylabel('I'); title([demoNames{k} ' -- time domain'],'FontSize',8);
    subplot(4,2,2*k);
    Xk = fftshift(fft(demoSigs{k}.*hann(numel(demoSigs{k}))));
    fax = (-numel(demoSigs{k})/2:numel(demoSigs{k})/2-1).'*(Fs/numel(demoSigs{k}));
    plot(fax/1e3, 10*log10(abs(Xk).^2+eps));
    xlabel('Frequency (kHz)'); ylabel('Power (dB)'); title([demoNames{k} ' -- spectrum'],'FontSize',8);
end
sgtitle('Reference gallery: what each signal TYPE looks like in isolation, clean SNR, before anything gets mixed into noise');

