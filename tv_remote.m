clc;
clear;
close all;

%% PARAMETERS

initial_volume = 45;       % Starting TV volume
repeat_interval = 110e-3;  % Repeat code every 110 ms
num_repeats = 8;           % Number of repeat codes

% Time axis
T_total = 1.0;             % 1 second
fs = 10000;
t = 0:1/fs:T_total;

%% ---------------------------------------------------------
% 1. REMOTE TRANSMISSION: INITIAL COMMAND + REPEAT PULSES
% ----------------------------------------------------------

% Initial full command at t = 0
% Repeat codes occur every 110 ms
repeat_times = (1:num_repeats) * repeat_interval;

% Create pulse signal
remote_signal = zeros(size(t));

% Initial command pulse
initial_width = 20e-3;      % Represent full command as 20 ms packet
remote_signal(t >= 0 & t < initial_width) = 1;

% Repeat pulses
repeat_width = 5e-3;       % Short repeat-code packet

for k = 1:length(repeat_times)

    start_time = repeat_times(k);
    end_time = start_time + repeat_width;

    remote_signal(t >= start_time & t < end_time) = 1;

end

%% PLOT 1: Remote transmission

figure;

stairs(t*1000, remote_signal, 'LineWidth', 2);

xlabel('Time (ms)');
ylabel('IR Transmission');
title('1. Remote: Initial Command + Repeat Codes');

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'OFF','IR Pulse'});
grid on;


%% ---------------------------------------------------------
% 2. TV RECEIVES EACH PULSE
% ----------------------------------------------------------

% Every received pulse is interpreted as VOLUME+
received_events = zeros(size(t));

% Initial command
received_events(t >= 0 & t < initial_width) = 1;

% Repeat codes
for k = 1:length(repeat_times)

    start_time = repeat_times(k);
    end_time = start_time + repeat_width;

    received_events(t >= start_time & t < end_time) = 1;

end

%% PLOT 2: Receiver events

figure;

stairs(t*1000, received_events, 'LineWidth', 2);

xlabel('Time (ms)');
ylabel('Received Event');
title('2. TV IR Receiver: Discrete Command Events');

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'No Event','VOLUME+'});
grid on;


%% ---------------------------------------------------------
% 3. TV DIGITAL VOLUME REGISTER
% ----------------------------------------------------------

% Initial command causes one increment
num_events = num_repeats + 1;

event_times = [0 repeat_times];

volume_values = initial_volume + (0:num_events);

% Create staircase volume signal
volume = initial_volume * ones(size(t));

for k = 1:num_events

    volume(t >= event_times(k)) = initial_volume + k;

end

%% PLOT 3: Digital volume register

figure;

stairs(t*1000, volume, 'LineWidth', 2);

xlabel('Time (ms)');
ylabel('Volume Level');
title('3. TV Digital Volume Register');

ylim([initial_volume-1 initial_volume+num_events+1]);
yticks(initial_volume:initial_volume+num_events);
grid on;


%% ---------------------------------------------------------
% 4. SHOW THE COMPLETE PHENOMENON
% ----------------------------------------------------------

figure;

% Remote pulses
subplot(2,1,1);

stairs(t*1000, remote_signal, 'LineWidth', 2);

xlabel('Time (ms)');
ylabel('IR Pulse');
title('Remote Transmission');

ylim([-0.2 1.2]);
yticks([0 1]);
yticklabels({'OFF','ON'});
grid on;


% Volume staircase
subplot(2,1,2);

stairs(t*1000, volume, 'LineWidth', 2);

xlabel('Time (ms)');
ylabel('Volume');
title('TV Volume: Discrete Step-by-Step Increase');

ylim([initial_volume-1 initial_volume+num_events+1]);
yticks(initial_volume:initial_volume+num_events);
grid on;


%% DISPLAY RESULTS

fprintf('Initial Volume = %d\n', initial_volume);
fprintf('Repeat Interval = %.0f ms\n', repeat_interval*1000);
fprintf('\n');

for k = 1:num_events
    fprintf('Event %d at %.0f ms  --> Volume = %d\n', ...
        k, event_times(k)*1000, initial_volume+k);
end