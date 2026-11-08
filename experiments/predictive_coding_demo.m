% PREDICTIVE_CODING_DEMO Educational models, NOT standards-compliant codecs.
% Base MATLAB; no G.711/G.726, ADPCM, ADM, dither, analog noise, or file output.
% Run from project root: run('experiments/predictive_coding_demo.m')
% Error sign: input minus reconstructed output. Startup included in metrics.
Fs = 8000; Fdm = 64000;       % PCM/DPCM and DM sample rates, samples/s
T = 0.1; f0 = 200; A = 0.6; % duration s, tone Hz, peak V
N = round(T*Fs); Nd = round(T*Fdm);
t = (0:N-1)/Fs; td = (0:Nd-1)/Fdm;
x = A*sin(2*pi*f0*t); xd = A*sin(2*pi*f0*td);
% PCM: 256 midpoint bins, span [-1,1] V, clamped floor indices.
Mpcm = 256; dp = 2/Mpcm;
pcmCode = min(max(floor((x+1)/dp),0),Mpcm-1);
pcm = -1+(pcmCode+0.5)*dp;
assert(all(abs(x-pcm)<=dp/2+64*eps));
% DPCM: 16 midpoint residual bins, span [-0.16,0.16] V.
% Zero residual lies on a boundary; upper bin is selected at exact ties.
R = 0.16; Mdpcm = 16; de = 2*R/Mdpcm;
dpcm = zeros(1,N); residual = zeros(1,N); dpcmCode = zeros(1,N);
localState = 0; overloadCount = 0;
for k = 1:N
    prediction = localState;
    residual(k) = x(k)-prediction;
    overloadCount = overloadCount + (abs(residual(k))>R);
    dpcmCode(k) = min(max(floor((residual(k)+R)/de),0),Mdpcm-1);
    rq = -R+(dpcmCode(k)+0.5)*de;
    dpcm(k) = prediction+rq;
    localState = dpcm(k);
end
% Independent remote receiver: only codes and declared initial state/rules.
remote = zeros(1,N); receiverState = 0;
for k = 1:N
    rq = -R+(dpcmCode(k)+0.5)*de;
    remote(k) = receiverState+rq;
    receiverState = remote(k);
end
assert(max(abs(remote-dpcm))<1e-12,'DPCM encoder/decoder mismatch.');
assert(all(dpcmCode>=0 & dpcmCode<Mdpcm));
% DM: one bit per sample, current sample uses previous reconstruction.
Delta = 0.02;               % fixed step, V
bits = false(1,Nd); dm = zeros(1,Nd); localState = 0;
for k = 1:Nd
    bits(k) = xd(k)>=localState; % equality chooses upward step
    localState = localState+Delta*(2*double(bits(k))-1);
    dm(k) = localState;
end
remoteDM = zeros(1,Nd); receiverState = 0;
for k = 1:Nd
    receiverState = receiverState+Delta*(2*double(bits(k))-1);
    remoteDM(k) = receiverState;
end
assert(max(abs(remoteDM-dm))<1e-12,'DM encoder/decoder mismatch.');
assert(max(abs(abs(diff([0 dm]))-Delta))<1e-12,'DM step mismatch.');
% Verify README integer sequence: exact integer residual quantization.
seq = [100 102 105 107 108 110];
seqOut = zeros(size(seq)); seqOut(1) = seq(1); % eight-bit anchor
seqResidual = zeros(1,numel(seq)-1);
for k = 2:numel(seq)
    e = seq(k)-seqOut(k-1);
    eq = min(max(floor(e+0.5),-8),7); % four-bit signed unit-step residual
    seqResidual(k-1) = eq;
    seqOut(k) = seqOut(k-1)+eq;
end
assert(isequal(seqResidual,[2 3 2 1 2]) && isequal(seqOut,seq));
stairInput = [0.2 1.4 2.2 1.6 0.4 -0.3];
stair = zeros(size(stairInput)); stairState = 0;
for k = 1:numel(stairInput)
    stairState = stairState+(2*double(stairInput(k)>=stairState)-1);
    stair(k) = stairState;
end
assert(isequal(stair,[1 2 3 2 1 0]));
labels = {'PCM 8 bit at 8 ksample/s','DPCM 4 bit at 8 ksample/s', ...
          'DM 1 bit at 64 ksample/s'};
inputs = {x,x,xd}; outputs = {pcm,dpcm,dm}; times = {t,t,td};
rates = [8*Fs 4*Fs Fdm]; mse = zeros(1,3); sqnr = zeros(1,3);
fprintf('Educational models, NOT G.711 or G.726. No DM output filter.\n');
fprintf('DPCM residual overload samples: %d of %d\n',overloadCount,N);
fprintf('DM slope capacity %.3f V/s; sine peak slope %.3f V/s\n', ...
        Delta*Fdm,2*pi*f0*A);
figure('Name','Educational PCM DPCM DM: waveforms and raw errors');
for method = 1:3
    err = inputs{method}-outputs{method};
    mse(method) = mean(err.^2);
    sqnr(method) = 10*log10(mean(inputs{method}.^2)/mse(method));
    fprintf('%s: %.0f bit/s, MSE %.8g V^2, SQNR %.3f dB\n', ...
        labels{method},rates(method),mse(method),sqnr(method));
    show = times{method}<0.015;
    ts = times{method}; original = inputs{method}; reconstructed = outputs{method};
    subplot(3,2,2*method-1);
    plot(ts(show)*1e3,original(show),'k.-'); hold on;
    stairs(ts(show)*1e3,reconstructed(show),'r-'); grid on;
    xlabel('Time (ms)'); ylabel('Voltage (V)'); title(labels{method});
    legend('Input','Reconstructed samples','Location','best');
    subplot(3,2,2*method);
    plot(ts(show)*1e3,err(show)*1e3); grid on;
    xlabel('Time (ms)'); ylabel('Input minus output (mV)');
    title(sprintf('Raw discrete-record SQNR %.2f dB',sqnr(method)));
end
% DM statistics use a different sampling rate and no low-pass reconstruction;
% these are not bandwidth-matched perceptual audio quality measurements.
