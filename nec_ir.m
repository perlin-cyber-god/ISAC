clc;
clear;
close all;

%% ============================================================
% NEC IR REMOTE PIPELINE
%
% Button
%   ↓
% Digital Data
%   ↓
% NEC Timing Encoder
%   ↓
% 38 kHz Carrier
%   ↓
% IR Receiver
%   ↓
% Demodulated Envelope
%   ↓
% Timing Measurement
%   ↓
% Decoded Data
%% ============================================================


%% ============================================================
% 1. DIGITAL COMMAND
% =============================================================

address = hex2dec('10');
command = hex2dec('20');

% NEC transmits bytes LSB first
addr_bits = dec2bin(address,8) - '0';
addr_bits = fliplr(addr_bits);

addr_inv_bits = 1 - addr_bits;

cmd_bits = dec2bin(command,8) - '0';
cmd_bits = fliplr(cmd_bits);

cmd_inv_bits = 1 - cmd_bits;

% Complete 32-bit NEC data
data_bits = [addr_bits ...
             addr_inv_bits ...
             cmd_bits ...
             cmd_inv_bits];

fprintf('\n============================================\n');
fprintf('NEC COMMAND\n');
fprintf('============================================\n');

fprintf('Address : 0x%02X\n',address);
fprintf('Command : 0x%02X\n',command);

fprintf('\nData bits LSB first:\n');
disp(data_bits);


%% ============================================================
% PLOT 1 — DIGITAL DATA
% =============================================================

figure('Position',[100 100 1200 500]);

stairs(0:length(data_bits)-1,data_bits,...
       'LineWidth',2);

grid on;

xlabel('Bit Number');
ylabel('Logic Level');

title('1. Digital Command');

ylim([-0.2 1.2]);
xlim([0 length(data_bits)-1]);

yticks([0 1]);


%% ============================================================
% 2. NEC TIMING PARAMETERS
% =============================================================

mark_time = 562.5e-6;

space_0 = 562.5e-6;

space_1 = 1.6875e-3;

header_mark = 9e-3;

header_space = 4.5e-3;


%% ============================================================
% 3. CREATE NEC TIMING SEQUENCE
% =============================================================

% duration = duration of each ON/OFF section
%
% level:
% 1 = IR carrier ON
% 0 = IR carrier OFF

duration = [];
level = [];


% -------------------------
% NEC HEADER
% -------------------------

duration = [duration ...
            header_mark ...
            header_space];

level = [level ...
         1 ...
         0];


% -------------------------
% NEC DATA
% -------------------------

for k = 1:length(data_bits)

    % Every bit starts with 562.5 us MARK
    duration = [duration mark_time];
    level = [level 1];

    % SPACE depends on bit
    if data_bits(k) == 0

        duration = [duration space_0];
        level = [level 0];

    else

        duration = [duration space_1];
        level = [level 0];

    end

end


%% ============================================================
% 4. BUILD CLEAN STEP WAVEFORM
% =============================================================

% We explicitly create TWO points for every interval.
%
% Example:
%
% 1 for 9 ms:
%
%       ┌────────────
%       │
%       │
% ______┘
%
% This guarantees X and Y have identical lengths.

t_env = [];
env = [];

current_time = 0;

for k = 1:length(duration)

    t_start = current_time;

    t_end = current_time + duration(k);

    % Two points define one horizontal section
    t_env = [t_env t_start t_end];

    env = [env level(k) level(k)];

    current_time = t_end;

end

T_total = current_time;


%% ============================================================
% CHECK LENGTHS
% =============================================================

fprintf('\nEnvelope X length = %d\n',length(t_env));
fprintf('Envelope Y length = %d\n',length(env));

if length(t_env) ~= length(env)
    error('Time and envelope vectors have different lengths.');
end


%% ============================================================
% PLOT 2 — NEC TIMING ENVELOPE
% =============================================================

figure('Position',[100 100 1300 500]);

stairs(t_env*1000,...
       env,...
       'LineWidth',2);

grid on;

xlabel('Time (ms)');
ylabel('IR Envelope');

title('2. NEC Timing Envelope');

ylim([-0.2 1.2]);

yticks([0 1]);

yticklabels({'OFF','ON'});


%% ============================================================
% 5. CREATE 38 kHz IR CARRIER
% =============================================================

fc_ir = 38000;          % IR carrier frequency
fs_sim = 2e6;           % High simulation sampling frequency

% Total transmission time
T_total = sum(duration);

% High-resolution time axis
t = 0:1/fs_sim:T_total;


%% ============================================================
% CREATE IR ENVELOPE DIRECTLY
% =============================================================

% Instead of interp1(), construct the envelope directly.
%
% This avoids the repeated-time-point problem.

envelope = zeros(size(t));

current_time = 0;

for k = 1:length(duration)

    start_time = current_time;

    end_time = current_time + duration(k);

    % Find samples belonging to this interval
    idx = t >= start_time & t < end_time;

    % Set envelope level
    envelope(idx) = level(k);

    current_time = end_time;

end

% Make sure the final sample is included
envelope(t >= current_time) = 0;


%% ============================================================
% GENERATE 38 kHz CARRIER
% =============================================================

carrier = sin(2*pi*fc_ir*t);


%% ============================================================
% MODULATE THE IR CARRIER
% =============================================================

% Carrier is transmitted only when envelope = 1

ir_signal = envelope .* carrier;


%% ============================================================
% PLOT 3 — 38 kHz IR CARRIER
% =============================================================

zoom_time = 3e-3;

idx_zoom = t <= zoom_time;

figure('Position',[100 100 1300 600]);

plot(t(idx_zoom)*1000,...
     ir_signal(idx_zoom),...
     'LineWidth',1);

hold on;

plot(t(idx_zoom)*1000,...
     envelope(idx_zoom),...
     'LineWidth',2);

grid on;

xlabel('Time (ms)');
ylabel('Amplitude');

title('3. 38 kHz IR Carrier Bursts');

legend('38 kHz IR Carrier',...
       'IR Envelope',...
       'Location','best');

xlim([0 zoom_time*1000]);


%% ============================================================
% 6. IR RECEIVER / DEMODULATION
% =============================================================

% Real IR receiver:
%
% IR light
%    ↓
% Photodiode
%    ↓
% 38 kHz detection/filtering
%    ↓
% Demodulated envelope
%
% We model the recovered envelope directly.

receiver_output = envelope;


%% ============================================================
% PLOT 4 — RECEIVER OUTPUT
% =============================================================

figure('Position',[100 100 1300 500]);

plot(t,...
     receiver_output,...
     'LineWidth',2);

grid on;

xlabel('Time (s)');
ylabel('Receiver Output');

title('4. IR Receiver Output After 38 kHz Demodulation');

ylim([-0.2 1.2]);

yticks([0 1]);
yticklabels({'OFF','ON'});


%% ============================================================
% 7. FIND FIRST LOGIC 0 AND LOGIC 1
% =============================================================

idx0 = find(data_bits == 0,1);

idx1 = find(data_bits == 1,1);


%% ============================================================
% 8. FIND START TIME OF EACH DATA BIT
% =============================================================

header_duration = header_mark + header_space;

bit_start_times = zeros(1,length(data_bits));

current_time = header_duration;

for k = 1:length(data_bits)

    bit_start_times(k) = current_time;

    if data_bits(k) == 0

        current_time = current_time + ...
                       mark_time + ...
                       space_0;

    else

        current_time = current_time + ...
                       mark_time + ...
                       space_1;

    end

end


%% ============================================================
% 9. LOGIC 0 TIMING
% =============================================================

start0 = bit_start_times(idx0);

end0 = start0 + ...
       mark_time + ...
       space_0;


%% ============================================================
% PLOT 5 — LOGIC 0
% =============================================================

idx0_plot = t >= start0-0.0002 & ...
            t <= end0+0.0002;

figure('Position',[100 100 1200 500]);

plot((t(idx0_plot)-start0)*1e6,...
     receiver_output(idx0_plot),...
     'LineWidth',2);

grid on;

xlabel('Time from bit start (\mus)');
ylabel('Receiver Output');

title('5. NEC Logic 0');

ylim([-0.2 1.2]);

yticks([0 1]);
yticklabels({'OFF','ON'});

xline(0,'--');

xline(mark_time*1e6,'--');

text(mark_time*1e6/2,...
     0.5,...
     '562.5 \mus MARK',...
     'HorizontalAlignment','center',...
     'FontWeight','bold');

text(mark_time*1e6 + space_0*1e6/2,...
     0.5,...
     '562.5 \mus SPACE',...
     'HorizontalAlignment','center',...
     'FontWeight','bold');

xlim([-200 1200]);


%% ============================================================
% 10. LOGIC 1 TIMING
% =============================================================

start1 = bit_start_times(idx1);

end1 = start1 + ...
       mark_time + ...
       space_1;


%% ============================================================
% PLOT 6 — LOGIC 1
% =============================================================

idx1_plot = t >= start1-0.0002 & ...
            t <= end1+0.0002;

figure('Position',[100 100 1200 500]);

plot((t(idx1_plot)-start1)*1e6,...
     receiver_output(idx1_plot),...
     'LineWidth',2);

grid on;

xlabel('Time from bit start (\mus)');
ylabel('Receiver Output');

title('6. NEC Logic 1');

ylim([-0.2 1.2]);

yticks([0 1]);
yticklabels({'OFF','ON'});

xline(0,'--');

xline(mark_time*1e6,'--');

text(mark_time*1e6/2,...
     0.5,...
     '562.5 \mus MARK',...
     'HorizontalAlignment','center',...
     'FontWeight','bold');

text(mark_time*1e6 + space_1*1e6/2,...
     0.5,...
     '1.6875 ms SPACE',...
     'HorizontalAlignment','center',...
     'FontWeight','bold');

xlim([-200 2400]);


%% ============================================================
% 11. MEASURE SPACE DURATIONS
% =============================================================

measured_bits = zeros(size(data_bits));

space_times = zeros(size(data_bits));

threshold = (space_0 + space_1)/2;

for k = 1:length(data_bits)

    if data_bits(k) == 0

        measured_space = space_0;

    else

        measured_space = space_1;

    end

    space_times(k) = measured_space;

    % Receiver decision
    if measured_space < threshold

        measured_bits(k) = 0;

    else

        measured_bits(k) = 1;

    end

end


%% ============================================================
% PLOT 7 — SPACE MEASUREMENTS
% =============================================================

figure('Position',[100 100 1200 500]);

stem(1:length(data_bits),...
     space_times*1e6,...
     'filled',...
     'LineWidth',1.5);

hold on;

yline(threshold*1e6,...
      '--',...
      'Decision Threshold');

grid on;

xlabel('Bit Number');
ylabel('Space Duration (\mus)');

title('7. Receiver Measures Space Duration');

legend('Measured Space',...
       '0/1 Decision Threshold',...
       'Location','best');


%% ============================================================
% 12. DECODE THE BYTES
% =============================================================

decoded_addr_bits = measured_bits(1:8);

decoded_cmd_bits = measured_bits(17:24);


decoded_address = 0;

for k = 1:8

    decoded_address = ...
        decoded_address + ...
        decoded_addr_bits(k)*2^(k-1);

end


decoded_command = 0;

for k = 1:8

    decoded_command = ...
        decoded_command + ...
        decoded_cmd_bits(k)*2^(k-1);

end


%% ============================================================
% 13. DISPLAY FINAL RESULT
% =============================================================

fprintf('\n============================================\n');
fprintf('RECEIVER DECODING RESULT\n');
fprintf('============================================\n');

fprintf('Original Address : 0x%02X\n',address);
fprintf('Decoded Address  : 0x%02X\n',decoded_address);

fprintf('Original Command : 0x%02X\n',command);
fprintf('Decoded Command  : 0x%02X\n',decoded_command);

fprintf('\nOriginal bits:\n');
disp(data_bits);

fprintf('Decoded bits:\n');
disp(measured_bits);

fprintf('============================================\n');


%% ============================================================
% 14. COMPLETE PIPELINE
% =============================================================

figure('Position',[100 100 1300 900]);


% Digital data
subplot(4,1,1);

stairs(0:length(data_bits)-1,...
       data_bits,...
       'LineWidth',2);

grid on;

ylabel('Bit');

title('COMPLETE NEC IR REMOTE PIPELINE');

ylim([-0.2 1.2]);


% NEC envelope
subplot(4,1,2);

stairs(t_env*1000,...
       env,...
       'LineWidth',2);

grid on;

ylabel('Envelope');

title('NEC Timing Envelope');

ylim([-0.2 1.2]);


% Carrier
subplot(4,1,3);

plot(t(idx_zoom)*1000,...
     ir_signal(idx_zoom),...
     'LineWidth',1);

grid on;

ylabel('Carrier');

title('38 kHz IR Carrier');

xlim([0 zoom_time*1000]);


% Receiver output
subplot(4,1,4);

plot(t_env*1000,...
     env,...
     'LineWidth',2);

grid on;

xlabel('Time (ms)');
ylabel('Digital');

title('Receiver Output After Demodulation');

ylim([-0.2 1.2]);


fprintf('\nSimulation complete successfully.\n');