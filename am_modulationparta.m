clear; clc; close all;

%% Parameters
fm = 1000;          % message frequency (Hz)
fc = 10000;          % carrier frequency (Hz)
Ac = 1;              % carrier amplitude (V)
fs = 200000;         % sampling frequency (Hz)
T  = 3e-3;           % duration (s)
t  = 0:1/fs:T-1/fs;

Am_list = [0.5*Ac, 1.0*Ac, 2.0*Ac];
labels  = {"Low", "Normal", "High"};

results = zeros(3,7); % Am,Ac,theorMax,theorMin,measMax,measMin,error

figure('Position',[100 100 900 700]);
for i = 1:3
    Am = Am_list(i);
    m = Am*cos(2*pi*fm*t);
    c = Ac*cos(2*pi*fc*t);
    s = m.*c;

    theorMax = Am*Ac; theorMin = -Am*Ac;
    measMax  = max(s); measMin = min(s);
    err = abs(theorMax-measMax)/theorMax*100;

    results(i,:) = [Am, Ac, theorMax, theorMin, measMax, measMin, err];

    subplot(3,1,i);
    plot(t*1e3, m, 'b', 'LineWidth',1); hold on;
    plot(t*1e3, c, 'Color',[0.7 0.7 0.7],'LineWidth',0.5);
    plot(t*1e3, s, 'r', 'LineWidth',1.2);
    plot(t*1e3, m, 'k--', t*1e3, -m, 'k--','LineWidth',0.6);
    title(sprintf('%s input level: Am = %.2f V', labels{i}, Am));
    xlabel('Time (ms)'); ylabel('Amplitude (V)');
    legend('m(t)','c(t)','s(t) DSB-SC','Envelope');
    grid on;
end

sgtitle('DSB-SC Timing Diagrams for Varying Message Amplitude');
saveas(gcf,'dsbsc_timing_diagrams_matlab.png');

%% Observation Table
fprintf('%-10s%8s%8s%10s%10s%10s%10s\n','Condition','Am','Ac','TheorMax','TheorMin','MeasMax','Error%%');
for i = 1:3
    fprintf('%-10s%8.2f%8.2f%10.4f%10.4f%10.5f%10.4f\n', labels{i}, results(i,1), results(i,2), ...
        results(i,3), results(i,4), results(i,5), results(i,7));
end