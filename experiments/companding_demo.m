% COMPANDING_DEMO Idealized mathematical model, NOT bit-exact G.711.
% Base MATLAB only. Run: run('experiments/companding_demo.m')
% Eight-bit midpoint bins over [-1,1], saturation, upper-bin boundary ties.
% No dither, analog noise, files written, or hardware measurements.
Fs = 8000;                    % sample rate, samples/s
L = 65536;                    % record length, samples
cycles = 4093;                % integer cycles for a coherent record
f0 = cycles*Fs/L;             % tone frequency, Hz
n = 0:L-1; t = n/Fs;          % sample index and time, s
Vpeak = 1;                    % physical full-scale peak reference, V
amplitudes = [0.01 0.05];     % dimensionless peaks relative to Vpeak
N = 8; M = 2^N; Delta = 2/M; % bits, levels, normalized bin width
mu = 255;                    % dimensionless compression parameter
sqnrMeasured = zeros(numel(amplitudes),2);
probe = linspace(-1,1,10001);
cprobe = sign(probe).*log1p(mu*abs(probe))/log1p(mu);
rprobe = sign(cprobe).*expm1(abs(cprobe)*log1p(mu))/mu;
assert(max(abs(probe-rprobe)) < 1e-12,'Inverse law check failed.');
fprintf('Idealized mu-law model; NOT bit-exact G.711.\n');
fprintf('Fs = %g samples/s, f0 = %.6f Hz; %d bits/sample for both.\n',Fs,f0,N);
fprintf('Peak (V)    Uniform SQNR (dB)    Ideal mu-law SQNR (dB)\n');
for aidx = 1:numel(amplitudes)
    x = amplitudes(aidx)*sin(2*pi*f0*t); % normalized input
    y = sign(x).*log1p(mu*abs(x))/log1p(mu);
    ku = min(max(floor((x+1)/Delta),0),M-1);
    km = min(max(floor((y+1)/Delta),0),M-1);
    xu = -1+(ku+0.5)*Delta;
    yq = -1+(km+0.5)*Delta;
    xm = sign(yq).*expm1(abs(yq)*log1p(mu))/mu;
    reconstructed = Vpeak*[xu; xm]; % physical voltage, V
    inputVoltage = Vpeak*x;
    errors = [inputVoltage; inputVoltage]-reconstructed; % x-Q(x), V
    Ps = mean(inputVoltage.^2);     % mean-square voltage, V^2
    Pq = mean(errors.^2,2);         % total MSE, including bias, V^2
    sqnrMeasured(aidx,:) = (10*log10(Ps./Pq)).';
    assert(all(ku>=0 & ku<M) && all(km>=0 & km<M));
    assert(all(abs(x-xu)<=Delta/2+64*eps));
    assert(all(abs(xm)<=1) && all(isfinite(Pq)) && all(Pq>0));
    fprintf('%.5f       %10.4f             %10.4f\n', ...
        Vpeak*amplitudes(aidx),sqnrMeasured(aidx,1),sqnrMeasured(aidx,2));
    figure('Name',sprintf('Ideal model, peak %.3f V',Vpeak*amplitudes(aidx)));
    show = 1:160;
    names = {'Uniform eight-bit','Ideal mu-law eight-bit'};
    for method = 1:2
        subplot(2,2,2*method-1);
        plot(t(show)*1e3,inputVoltage(show),'k.-'); hold on;
        stairs(t(show)*1e3,reconstructed(method,show),'r-'); grid on;
        xlabel('Time (ms)'); ylabel('Voltage (V)'); title(names{method});
        legend('Input','Reconstruction','Location','best');
        subplot(2,2,2*method);
        plot(t(show)*1e3,errors(method,show)*1e3); grid on;
        xlabel('Time (ms)'); ylabel('Error x-Q(x) (mV)');
        title(sprintf('Finite-record SQNR %.2f dB',sqnrMeasured(aidx,method)));
    end
end
figure('Name','Ideal model SQNR, not G.711 conformance');
bar(amplitudes*Vpeak,sqnrMeasured); grid on;
xlabel('Input sine peak (V)'); ylabel('Measured simulated SQNR (dB)');
legend('Uniform eight-bit','Ideal mu-law eight-bit','Location','best');
