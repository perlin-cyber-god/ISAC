%% Quadrature Demodulator Demo
% Generates an FM signal from a message tone, demodulates it using the
% conjugate-multiply-and-angle method (same as GNU Radio's Quadrature
% Demod block), and compares recovered vs. original message.

clear; clc; close all;

%% 1. Parameters
fs    = 2.4e6;      % sample rate (Hz) - matches your GNU Radio flowgraph
T     = 0.01;       % duration (s)
t     = (0:1/fs:T-1/fs)';

fm_msg = 1000;       % message tone frequency (Hz) - e.g. 1 kHz audio
kf     = 75e3;       % frequency deviation constant (Hz/unit amplitude)
% 75 kHz matches real FM broadcast max deviation

%% 2. Create the message signal
m = sin(2*pi*fm_msg*t);   % simple single-tone "audio"

%% 3. FM-modulate to build the complex baseband (I/Q) signal
% theta(t) = 2*pi*kf*integral(m(tau)) dtau
% For a sine message, the integral of sin is -cos/omega, closed form used
% here for accuracy (avoids cumulative numerical drift from cumsum).
theta = 2*pi*kf * (-cos(2*pi*fm_msg*t) / (2*pi*fm_msg));

x = exp(1j*theta);   % unit-amplitude complex FM baseband signal, i.e. I+jQ

%% 4. Quadrature demodulation: conjugate-multiply-and-angle
% delta_theta[n] = angle( x[n] * conj(x[n-1]) )
x_delayed = [x(1); x(1:end-1)];      % x[n-1], pad first sample
dtheta    = angle(x .* conj(x_delayed));

% Convert phase difference per sample to instantaneous frequency deviation
freq_dev = dtheta * fs / (2*pi);     % Hz

% Recover message: freq_dev is proportional to kf*m(t), so scale back down
m_recovered = freq_dev / kf;

%% 5. Plot original vs recovered message
figure('Position',[100 100 900 600]);

subplot(3,1,1);
plot(t*1e3, m, 'b','LineWidth',1.2);
xlabel('Time (ms)'); ylabel('Amplitude');
title('Original message m(t)');
grid on;

subplot(3,1,2);
plot(t*1e3, real(x), 'r'); hold on;
plot(t*1e3, imag(x), 'g');
legend('I (real)','Q (imag)');
xlabel('Time (ms)'); ylabel('Amplitude');
title('FM baseband signal x(t) = e^{j\theta(t)}  (what the SDR gives you)');
grid on;

subplot(3,1,3);
plot(t*1e3, m_recovered, 'b','LineWidth',1.2); hold on;
plot(t*1e3, m, 'k--','LineWidth',0.8);
legend('Recovered (quad demod)','Original m(t)');
xlabel('Time (ms)'); ylabel('Amplitude');
title('Demodulated output vs. original message');
grid on;

sgtitle('Quadrature Demodulator: conjugate-multiply-and-angle method');

%% 6. Quick numeric sanity check
err = m_recovered - m;
fprintf('RMS error between recovered and original message: %.6f\n', rms(err));
fprintf('(A tiny residual error near t=0 is expected: dtheta[1] uses a\n');
fprintf(' padded/duplicated first sample since there is no true x[-1].)\n');f