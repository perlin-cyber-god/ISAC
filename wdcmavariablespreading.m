%% WCDMA Variable Spreading Factor Demo
%  Core philosophy: SHORT codes -> HIGH data rate (video), LONG codes -> LOW data rate (voice)
%  Same chip rate for everyone, but spreading factor (SF) changes with service.
clear; clc; close all;

%% 1. Parameters
chip_rate = 3.84e6;      % WCDMA chip rate (chips/sec) - fixed for everyone
num_symbols = 8;         % how many data symbols we simulate per user

% Spreading factors (must be powers of 2, this is the OVSF principle)
SF_voice = 64;   % LONG code -> low rate service (voice)
SF_video = 4;    % SHORT code -> high rate service (video)

data_rate_voice = chip_rate / SF_voice;   % bits/sec effectively carried
data_rate_video = chip_rate / SF_video;

fprintf('Voice service: SF = %d -> effective data rate = %.2f kbps\n', SF_voice, data_rate_voice/1e3);
fprintf('Video service: SF = %d -> effective data rate = %.2f kbps\n', SF_video, data_rate_video/1e3);

%% 2. Generate OVSF-style orthogonal codes at each spreading factor
% Using Hadamard matrices - rows are mutually orthogonal, exactly the OVSF principle
H_voice = hadamard(SF_voice);
H_video = hadamard(SF_video);

code_voice = H_voice(5,:);   % pick one row as this user's long code
code_video = H_video(2,:);   % pick one row as this user's short code

%% 3. Generate random data bits for each service
bits_voice = 2*randi([0 1],1,num_symbols) - 1;   % bipolar
bits_video = 2*randi([0 1],1,num_symbols) - 1;

%% 4. Spread each bit with its respective code (kron: repeat code per bit)
spread_voice = kron(bits_voice, code_voice);   % long spreading -> low rate, high processing gain
spread_video = kron(bits_video, code_video);   % short spreading -> high rate, low processing gain

t_voice = (0:length(spread_voice)-1) / chip_rate * 1e6;  % time axis in microseconds
t_video = (0:length(spread_video)-1) / chip_rate * 1e6;

%% 5. Frequency domain (FFT) of each spread signal - shows bandwidth occupied
Nfft = 4096;
spec_voice = fftshift(fft(spread_voice, Nfft));
spec_video = fftshift(fft(spread_video, Nfft));
f_axis = (-Nfft/2:Nfft/2-1) * (chip_rate/Nfft) / 1e6;   % MHz

mag_voice_dB = 20*log10(abs(spec_voice)/max(abs(spec_voice)) + eps);
mag_video_dB = 20*log10(abs(spec_video)/max(abs(spec_video)) + eps);

%% 6. Combine both users on the same 5 MHz carrier (this is the key 3G idea)
% Pad shorter-length signals is not needed here since we compare full bursts separately,
% but to show simultaneous transmission, align by symbol period:
composite = zeros(1, max(length(spread_voice), length(spread_video)));
composite(1:length(spread_voice)) = composite(1:length(spread_voice)) + spread_voice;
composite(1:length(spread_video)) = composite(1:length(spread_video)) + spread_video;

%% 7. Despread each service from the composite using its own code
% Voice despreading (block size = SF_voice)
decoded_voice = zeros(1, num_symbols);
for k = 1:num_symbols
    idxStart = (k-1)*SF_voice + 1;
    idxEnd = k*SF_voice;
    if idxEnd <= length(composite)
        block = composite(idxStart:idxEnd);
        decoded_voice(k) = sum(block .* code_voice) / SF_voice;
    end
end
decoded_voice_bits = decoded_voice > 0;

% Video despreading (block size = SF_video)
decoded_video = zeros(1, num_symbols);
for k = 1:num_symbols
    idxStart = (k-1)*SF_video + 1;
    idxEnd = k*SF_video;
    block = composite(idxStart:idxEnd);
    decoded_video(k) = sum(block .* code_video) / SF_video;
end
decoded_video_bits = decoded_video > 0;

fprintf('\nVoice original bits : %s\n', mat2str(bits_voice>0));
fprintf('Voice decoded bits  : %s | Errors: %d\n', mat2str(decoded_voice_bits), sum((bits_voice>0)~=decoded_voice_bits));
fprintf('Video original bits : %s\n', mat2str(bits_video>0));
fprintf('Video decoded bits  : %s | Errors: %d\n', mat2str(decoded_video_bits), sum((bits_video>0)~=decoded_video_bits));

%% ================= PLOTS =================

figure('Position',[50 50 1000 950]);

% 1. Original bits - voice vs video (narrowband, before spreading)
subplot(4,2,1);
stairs(kron(bits_voice, ones(1,SF_voice)), 'LineWidth',1.5,'Color','#0072BD');
title('1a. Voice: Original Bits (before spreading)');
xlabel('Chip index'); ylabel('Amplitude'); grid on; ylim([-1.5 1.5]);

subplot(4,2,2);
stairs(kron(bits_video, ones(1,SF_video)), 'LineWidth',1.5,'Color','#D95319');
title('1b. Video: Original Bits (before spreading)');
xlabel('Chip index'); ylabel('Amplitude'); grid on; ylim([-1.5 1.5]);

% 2. The spreading codes themselves - LONG vs SHORT
subplot(4,2,3);
stairs(code_voice, 'LineWidth',1.5,'Color','#0072BD');
title(sprintf('2a. Voice Spreading Code (LONG, SF=%d)', SF_voice));
xlabel('Chip index'); ylabel('Code value'); grid on; ylim([-1.5 1.5]);

subplot(4,2,4);
stairs(code_video, 'LineWidth',1.5,'Color','#D95319');
title(sprintf('2b. Video Spreading Code (SHORT, SF=%d)', SF_video));
xlabel('Chip index'); ylabel('Code value'); grid on; ylim([-1.5 1.5]);

% 3. Spread signals in time domain
subplot(4,2,5);
plot(t_voice, spread_voice, 'LineWidth',1.2,'Color','#0072BD');
title('3a. Voice: Spread Signal (Time Domain) - low rate, high gain');
xlabel('Time (\mus)'); ylabel('Amplitude'); grid on;

subplot(4,2,6);
plot(t_video, spread_video, 'LineWidth',1.2,'Color','#D95319');
title('3b. Video: Spread Signal (Time Domain) - high rate, low gain');
xlabel('Time (\mus)'); ylabel('Amplitude'); grid on;

% 4. Frequency domain - spectrum occupied by each
subplot(4,2,7);
plot(f_axis, mag_voice_dB, 'LineWidth',1.5,'Color','#0072BD');
title('4a. Voice: Frequency Spectrum (narrower main lobe)');
xlabel('Frequency (MHz)'); ylabel('Magnitude (dB)'); grid on; ylim([-60 5]);

subplot(4,2,8);
plot(f_axis, mag_video_dB, 'LineWidth',1.5,'Color','#D95319');
title('4b. Video: Frequency Spectrum (wider main lobe)');
xlabel('Frequency (MHz)'); ylabel('Magnitude (dB)'); grid on; ylim([-60 5]);

sgtitle('WCDMA Variable Spreading Factor: Long Code (Voice) vs Short Code (Video)');

%% Figure 2: Composite transmission + despreading recovery
figure('Position',[50 50 950 750]);

subplot(3,1,1);
plot(composite, 'LineWidth',1,'Color','k');
title('5. Composite Signal on Shared 5 MHz Carrier (Voice + Video overlapped)');
xlabel('Chip index'); ylabel('Amplitude'); grid on;

subplot(3,1,2);
stem(decoded_voice, 'filled', 'Color','#0072BD'); hold on;
yline(0,'--r');
title('6a. Despread Voice Correlator Output (using LONG code)');
xlabel('Symbol index'); ylabel('Correlation value'); grid on;

subplot(3,1,3);
stem(decoded_video, 'filled', 'Color','#D95319'); hold on;
yline(0,'--r');
title('6b. Despread Video Correlator Output (using SHORT code)');
xlabel('Symbol index'); ylabel('Correlation value'); grid on;

sgtitle('Recovering Each Service from the Shared Composite Signal');

%% Figure 3: Bandwidth-vs-datarate intuition summary plot
figure('Position',[50 50 700 400]);
SF_list = [4 8 16 32 64 128 256];
rate_list = chip_rate ./ SF_list / 1e3;  % kbps
bar(rate_list);
set(gca,'XTickLabel',string(SF_list));
xlabel('Spreading Factor (SF)'); ylabel('Effective Data Rate (kbps)');
title('Core Philosophy: Shorter Spreading Factor => Higher Data Rate');
grid on;