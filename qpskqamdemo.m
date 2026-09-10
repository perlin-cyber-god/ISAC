%% QPSK and 16-QAM: Numeric Walkthrough Matching the Mathematical Derivation
clear; clc; close all;

%% ===================== QPSK: step by step =====================
fprintf('========== QPSK ==========\n');
fprintf('Rule: pick angle theta from 4 choices, I = cos(theta), Q = sin(theta)\n\n');

bits_qpsk = ["00","01","10","11"];
theta_deg = [45 135 225 315];

I_qpsk = cosd(theta_deg);
Q_qpsk = sind(theta_deg);
amp_qpsk = sqrt(I_qpsk.^2 + Q_qpsk.^2);

fprintf('%-6s %-10s %-10s %-10s %-10s\n','Bits','Theta(deg)','I','Q','Amplitude');
for i=1:4
    fprintf('%-6s %-10d %-10.3f %-10.3f %-10.3f\n', bits_qpsk(i), theta_deg(i), I_qpsk(i), Q_qpsk(i), amp_qpsk(i));
end
fprintf('\n-> Notice: Amplitude is IDENTICAL (%.3f) for all 4 points. Only angle changes.\n\n', amp_qpsk(1));

%% ===================== 16-QAM: step by step =====================
fprintf('========== 16-QAM ==========\n');
fprintf('Rule: I and Q each independently chosen from {-3,-1,1,3}, normalized by sqrt(10)\n\n');

levels = [-3 -1 1 3];
[I_grid, Q_grid] = meshgrid(levels, levels);
I_raw = I_grid(:);
Q_raw = Q_grid(:);
I_qam = I_raw / sqrt(10);
Q_qam = Q_raw / sqrt(10);
amp_qam = sqrt(I_qam.^2 + Q_qam.^2);

fprintf('%-10s %-10s %-10s %-10s %-10s\n','I(raw)','Q(raw)','I(norm)','Q(norm)','Amplitude');
for i=1:16
    fprintf('%-10d %-10d %-10.3f %-10.3f %-10.3f\n', I_raw(i), Q_raw(i), I_qam(i), Q_qam(i), amp_qam(i));
end

fprintf('\n-> Notice: Amplitude VARIES across points (%.2f to %.2f).\n', min(amp_qam), max(amp_qam));
fprintf('   Points with same amplitude but different (I,Q) also exist - e.g. check the ones with amplitude = %.2f\n\n', amp_qam(1));

% Highlight the exact example from the walkthrough: I=1,Q=3
idx_example = find(I_raw==1 & Q_raw==3);
fprintf('Example from walkthrough: I_raw=1, Q_raw=3 -> I_norm=%.3f, Q_norm=%.3f, Amplitude=%.3f\n', ...
    I_qam(idx_example), Q_qam(idx_example), amp_qam(idx_example));

idx_compare = find(I_raw==-3 & Q_raw==-1);
fprintf('Compare: I_raw=-3, Q_raw=-1 -> I_norm=%.3f, Q_norm=%.3f, Amplitude=%.3f (SAME amplitude, different angle)\n', ...
    I_qam(idx_compare), Q_qam(idx_compare), amp_qam(idx_compare));

idx_diff = find(I_raw==1 & Q_raw==1);
fprintf('Compare: I_raw=1, Q_raw=1 -> I_norm=%.3f, Q_norm=%.3f, Amplitude=%.3f (DIFFERENT amplitude)\n\n', ...
    I_qam(idx_diff), Q_qam(idx_diff), amp_qam(idx_diff));

%% ===================== Build the actual waveform for one QPSK symbol =====================
fc = 5;          % carrier frequency (Hz)
sps = 200;
t = (0:sps-1)/sps;   % one symbol period

example_bit = "01";
idx = find(bits_qpsk == example_bit);
I_val = I_qpsk(idx);
Q_val = Q_qpsk(idx);

I_component = I_val * cos(2*pi*fc*t);
Q_component = -Q_val * sin(2*pi*fc*t);
s_qpsk = I_component + Q_component;

fprintf('========== Waveform construction for QPSK bits=%s ==========\n', example_bit);
fprintf('I = %.3f, Q = %.3f\n', I_val, Q_val);
fprintf('s(t) = %.3f*cos(2*pi*%d*t) - (%.3f)*sin(2*pi*%d*t)\n\n', I_val, fc, Q_val, fc);

%% ===================== Same for one 16-QAM symbol =====================
I_val_qam = I_qam(idx_example);
Q_val_qam = Q_qam(idx_example);
I_component_qam = I_val_qam * cos(2*pi*fc*t);
Q_component_qam = -Q_val_qam * sin(2*pi*fc*t);
s_qam = I_component_qam + Q_component_qam;

fprintf('========== Waveform construction for 16-QAM I_raw=1,Q_raw=3 ==========\n');
fprintf('I(norm) = %.3f, Q(norm) = %.3f\n', I_val_qam, Q_val_qam);
fprintf('s(t) = %.3f*cos(2*pi*%d*t) - (%.3f)*sin(2*pi*%d*t)\n', I_val_qam, fc, Q_val_qam, fc);

%% ================= PLOTS =================

figure('Position',[50 50 1000 800]);

% 1. QPSK constellation with EXACT numeric labels
subplot(2,2,1);
plot(I_qpsk, Q_qpsk, 'o','MarkerSize',14,'MarkerFaceColor','#0072BD','Color','#0072BD'); hold on;
for i=1:4
    text(I_qpsk(i)*1.35, Q_qpsk(i)*1.35, sprintf('%s\n(%.2f,%.2f)',bits_qpsk(i),I_qpsk(i),Q_qpsk(i)), ...
        'HorizontalAlignment','center','FontSize',9);
end
theta_full = linspace(0,2*pi,100);
plot(cos(theta_full), sin(theta_full),'k--');
plot(I_val,Q_val,'rp','MarkerSize',18,'MarkerFaceColor','r');
title('QPSK: 4 points, all on unit circle, only ANGLE differs');
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-1.8 1.8]); ylim([-1.8 1.8]);

% 2. 16-QAM constellation with amplitude shown via color
subplot(2,2,2);
scatter(I_qam, Q_qam, 100, amp_qam, 'filled'); hold on;
colorbar; colormap(gca,'parula');
plot(I_val_qam, Q_val_qam, 'rp','MarkerSize',18,'MarkerFaceColor','r');
title('16-QAM: 16 points, color = amplitude (varies!)');
xlabel('I'); ylabel('Q'); grid on; axis equal; xlim([-1.8 1.8]); ylim([-1.8 1.8]);

% 3. I and Q components plotted separately for the QPSK example
subplot(2,2,3);
plot(t, I_component, 'LineWidth',1.5,'Color','#0072BD'); hold on;
plot(t, Q_component, 'LineWidth',1.5,'Color','#77AC30');
plot(t, s_qpsk, '--k','LineWidth',1.8);
title(sprintf('QPSK bits=%s: I-comp, Q-comp, and their SUM s(t)', example_bit));
xlabel('Time (s)'); ylabel('Amplitude'); grid on;
legend('I component','Q component','s(t) = sum','Location','best');

% 4. Same breakdown for the 16-QAM example
subplot(2,2,4);
plot(t, I_component_qam, 'LineWidth',1.5,'Color','#D95319'); hold on;
plot(t, Q_component_qam, 'LineWidth',1.5,'Color','#7E2F8E');
plot(t, s_qam, '--k','LineWidth',1.8);
title('16-QAM (I=1,Q=3 raw): I-comp, Q-comp, and their SUM s(t)');
xlabel('Time (s)'); ylabel('Amplitude'); grid on;
legend('I component','Q component','s(t) = sum','Location','best');

sgtitle('QPSK vs 16-QAM: Exact I/Q Values, Amplitude, and Resulting Waveform');