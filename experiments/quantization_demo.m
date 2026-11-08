% QUANTIZATION_DEMO Uniform midpoint quantization: 8-bit versus 12-bit.
% Self-contained script; uses base MATLAB only. No measured hardware data.
% Run from the ISAC root: run('experiments/quantization_demo.m')
% No files are written. Workspace variables are left available for inspection.

Fs = 48000;                  % sample rate, samples/s
L = 65536;                   % record length, samples
cycles = 997;                % integer cycles, coherent finite record
f0 = cycles*Fs/L;            % sinusoid frequency, Hz (below Nyquist)
n = 0:L-1;
t = n/Fs;
Vmin = -1; Vmax = 1;         % quantizer span boundaries, V
Afs = (Vmax-Vmin)/2;         % full-scale sine peak, V
amplitude = 0.9*Afs;         % same input/headroom for both resolutions
x = amplitude*sin(2*pi*f0*t);
bits = [8 12];
xq = zeros(numel(bits),L);
eq = zeros(numel(bits),L);
sqnrMeasured = zeros(size(bits));
sqnrModel = zeros(size(bits));
Ps = mean(x.^2);             % empirical mean-square signal voltage

fprintf('Ideal quantizer simulation: Fs = %.0f Hz, f0 = %.6f Hz\n',Fs,f0);
fprintf('Error convention: e_q = x - Q(x); no dither or analog noise.\n');
fprintf('Bits   LSB (V)        Empirical SQNR (dB)   Model SQNR (dB)\n');
for k = 1:numel(bits)
    N = bits(k);
    M = 2^N;
    Delta = (Vmax-Vmin)/M;
    idx = floor((x-Vmin)/Delta);
    idx = min(max(idx,0),M-1);   % clamp, never wrap out-of-range codes
    xq(k,:) = Vmin+(idx+0.5)*Delta;
    eq(k,:) = x-xq(k,:);
    Pq = mean(eq(k,:).^2);       % includes any error mean, not just variance
    sqnrMeasured(k) = 10*log10(Ps/Pq);
    sqnrModel(k) = 6.020599913279624*N+1.760912590556812 ...
                  +20*log10(amplitude/Afs);
    tol = 64*eps(max(1,Afs));
    assert(all(abs(eq(k,:)) <= Delta/2+tol), ...
           'In-range midpoint quantization exceeded half-LSB error.');
    assert(all(idx >= 0 & idx < M),'Quantizer code is outside its range.');
    fprintf('%2d     %.10g     %10.4f             %10.4f\n', ...
            N,Delta,sqnrMeasured(k),sqnrModel(k));
end
% The statistical model need not match the deterministic finite record exactly.

show = 1:200;
figure('Name','8-bit versus 12-bit uniform quantization');
for k = 1:numel(bits)
    subplot(2,2,2*k-1);
    plot(t(show)*1e3,x(show),'k.-'); hold on;
    stairs(t(show)*1e3,xq(k,show),'r-'); grid on;
    xlabel('Time (ms)'); ylabel('Voltage (V)');
    title(sprintf('%d-bit input and reconstruction',bits(k)));
    legend('Input samples','Quantized samples','Location','best');
    subplot(2,2,2*k);
    plot(t(show)*1e3,eq(k,show)*1e3); grid on;
    xlabel('Time (ms)'); ylabel('e_q (mV)');
    title(sprintf('%d-bit quantization error',bits(k)));
end

figure('Name','Empirical SQNR comparison');
bar(bits,[sqnrMeasured(:) sqnrModel(:)]);
xlabel('Bits per sample'); ylabel('SQNR (dB)'); grid on;
legend('Finite-record SQNR','Amplitude-corrected noise model', ...
       'Location','best');

% Transfer curves: eight-level finite midrise and infinite-rule midtread.
% Midtread shown without finite saturation: it includes a zero level and
% should not be mistaken for a symmetric eight-code finite quantizer.
u = linspace(-1,1,4001);
d = 2/8;
i = min(max(floor((u+1)/d),0),7);
yMidrise = -1+(i+0.5)*d;
yMidtread = d*floor(u/d+0.5);   % half-up ties, including negative inputs
figure('Name','Midrise and midtread transfer characteristics');
plot(u,u,'k--'); hold on;
plot(u,yMidrise,'b-',u,yMidtread,'r-'); grid on;
xlabel('Input (V)'); ylabel('Reconstructed value (V)');
legend('Identity','8-level saturated midrise','Midtread rule with zero level', ...
       'Location','best');
title('Delta = 0.25 V; finite midrise versus unsaturated midtread rule');
