% Sampling Theorem Demonstration using Sine Waves
f1 = 5;   % Frequency of first sine wave (Hz)
f2 = 12;  % Frequency of second sine wave (Hz - highest frequency fm = 12)
fm = f2;  
fs_correct = 50; % Sampling frequency > 2*fm (50 > 24)
fs_aliasing = 20; % Sampling frequency < 2*fm (20 < 24 - causes aliasing)

t_cont = 0:0.001:1; % Continuous time vector
x_cont = cos(2*pi*f1*t_cont) + cos(2*pi*f2*t_cont);

% 1. Proper Sampling (fs > 2fm)
t_samp1 = 0:(1/fs_correct):1;
x_samp1 = cos(2*pi*f1*t_samp1) + cos(2*pi*f2*t_samp1);

figure;
subplot(2,1,1);
plot(t_cont, x_cont, 'b-', 'LineWidth', 1.5); hold on;
stem(t_samp1, x_samp1, 'r', 'LineWidth', 1.2);
title(['Proper Sampling: fs = ', num2str(fs_correct), ' Hz (> 2fm)']);
xlabel('Time (s)'); ylabel('Amplitude');
legend('Continuous Signal', 'Samples');

% 2. Undersampling / Aliasing (fs < 2fm)
t_samp2 = 0:(1/fs_aliasing):1;
x_samp2 = cos(2*pi*f1*t_samp2) + cos(2*pi*f2*t_samp2);

subplot(2,1,2);
plot(t_cont, x_cont, 'b-', 'LineWidth', 1.5); hold on;
stem(t_samp2, x_samp2, 'r', 'LineWidth', 1.2);
title(['Aliasing Effect: fs = ', num2str(fs_aliasing), ' Hz (< 2fm)']);
xlabel('Time (s)'); ylabel('Amplitude');
legend('Continuous Signal', 'Distorted Samples');

% Add this code below your existing script to visualize the "Fake" wave

% Reconstruct the aliased wave by simply connecting the dots linearly (or using spline)
t_recon = 0:0.001:1;
x_recon_bad = interp1(t_samp2, x_samp2, t_recon, 'spline');

figure;
plot(t_cont, x_cont, 'b-', 'LineWidth', 1.5); hold on;
plot(t_recon, x_recon_bad, 'r--', 'LineWidth', 2);
stem(t_samp2, x_samp2, 'ro', 'LineWidth', 1.2);
title('What the Computer Sees vs Reality (Aliasing)');
xlabel('Time (s)'); ylabel('Amplitude');
legend('True Continuous Signal', 'Reconstructed "Fake" Signal', 'Samples Taken');
