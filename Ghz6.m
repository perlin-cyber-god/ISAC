%% Step 1: TRUE 6G SUB-THZ ISAC Environment (Corrected)
clear; clc; close all;

c = 3e8;
fc = 140e9;             % Carrier: 140 GHz (Sub-THz D-Band)
lambda = c / fc;        % ~2.14 mm
fs = 400e6;             % Bandwidth: 400 MHz

N_sc = 4096;
N_sym = 14;

% FIX: Cyclic Prefix. OFDM's "FFT turns delay into a clean phase ramp"
% property only holds if the channel delay is a CIRCULAR shift within
% the symbol. Without a CP, delayseq()'s linear time shift misaligns
% every received symbol against the transmitted grid, and reciprocal
% filtering (rxFreqGrid ./ ofdmGrid) can't recover a clean result no
% matter how correct the math is. N_cp must exceed the expected delay
% in samples (~161 here); 512 gives comfortable margin.
N_cp = 512;

delta_f = fs / N_sc;                       % ~97.66 kHz
T_sym = 1 / delta_f;                       % ~10.24 us (useful symbol duration)
max_unambiguous_range = c / (2 * delta_f); % ~1536 m (from subcarrier spacing)
max_cp_range = c * N_cp / fs;              % max delay the CP can actually absorb
max_unambiguous_velocity = lambda / (4 * T_sym);

fprintf('--- 6G SUB-THZ ISAC Environment Initialized ---\n');
fprintf('Carrier Frequency: %.1f GHz | Wavelength: %.2f mm\n', fc/1e9, lambda*1e3);
fprintf('Max Unambiguous Range (FFT window): %.2f meters\n', max_unambiguous_range);
fprintf('Max CP-Protected Range: %.2f meters\n', max_cp_range);
fprintf('Max Unambiguous Radial Velocity: %.2f m/s\n', max_unambiguous_velocity);

%% Step 2: Joint ISAC Waveform Generation (with Cyclic Prefix)
numBits = N_sc * N_sym * 2;
txBits = randi([0 1], numBits, 1);
qamData = qammod(txBits, 4, 'InputType', 'bit', 'UnitAveragePower', true);
ofdmGrid = reshape(qamData, N_sc, N_sym);

% IFFT each symbol to time domain (still N_sc x N_sym, no CP yet)
ofdmSymbolsTime = ifft(ofdmGrid, N_sc);

% Prepend the last N_cp samples of each symbol as its cyclic prefix
cpPortion = ofdmSymbolsTime(end-N_cp+1:end, :);
txSymbolsWithCP = [cpPortion; ofdmSymbolsTime];   % (N_sc+N_cp) x N_sym

txSignalStream = txSymbolsWithCP(:);
nSamples = length(txSignalStream);
t = (0:nSamples-1)' / fs;

fprintf('--- Waveform Generation Complete ---\n');
fprintf('Symbol length with CP: %d samples (%d useful + %d CP)\n', N_sc+N_cp, N_sc, N_cp);
fprintf('Total transmission duration: %.2f microseconds\n', t(end)*1e6);
fprintf('Total samples generated: %d\n', nSamples);

%% Step 3: Transmit Antenna Array & Spatial Beamforming
numElements = 64;
elementSpacing = lambda / 2;
ulaArray = phased.ULA('NumElements', numElements, 'ElementSpacing', elementSpacing);

targetAngle = [30; 0];
userAngle = [-15; 0];

sv = phased.SteeringVector('SensorArray', ulaArray, 'PropagationSpeed', c);
w_tx = conj(sv(fc, targetAngle));
steeredSignal = txSignalStream * w_tx.';

fprintf('--- Antenna & Beamforming Complete ---\n');
fprintf('Antenna Elements: %d\n', numElements);
fprintf('Physical Array Length: %.1f mm\n', (numElements-1)*elementSpacing*1e3);
fprintf('Beam Steered Towards: %d degrees Azimuth\n', targetAngle(1));
fprintf('Steered Signal Matrix Size: %d x %d\n', size(steeredSignal, 1), size(steeredSignal, 2));

%% Step 4: Realistic Sub-THz Bistatic Geometry
pos_SiteA = [0; 0; 0];
pos_SiteB = [100; 0; 0];
pos_Drone = [50; 30; 15];

v_Drone = [-15; 5; 0];

d_TxToTarget = norm(pos_Drone - pos_SiteA);
d_TargetToRx = norm(pos_SiteB - pos_Drone);
total_Bistatic_Distance = d_TxToTarget + d_TargetToRx;
tau_bistatic = total_Bistatic_Distance / c;

u_TargetToTx = (pos_SiteA - pos_Drone) / d_TxToTarget;
u_TargetToRx = (pos_SiteB - pos_Drone) / d_TargetToRx;
v_radial_total = dot(v_Drone, u_TargetToTx) + dot(v_Drone, u_TargetToRx);
f_doppler = v_radial_total / lambda;

fprintf('--- 3D Geometry & Physics Complete ---\n');
fprintf('Total Signal Path Distance: %.2f meters\n', total_Bistatic_Distance);
fprintf('Total Radial Velocity: %.2f m/s\n', v_radial_total);
fprintf('Bistatic Doppler Shift: %.2f Hz\n', f_doppler);
fprintf('Delay in samples: %.1f (CP length: %d)\n', tau_bistatic*fs, N_cp);

if total_Bistatic_Distance > max_cp_range
    warning('Target distance (%.1f m) exceeds max CP-protected range (%.1f m) — CP too short, ISI will occur.', ...
        total_Bistatic_Distance, max_cp_range);
end
if abs(v_radial_total) > max_unambiguous_velocity
    warning('Radial velocity (%.1f m/s) exceeds max unambiguous velocity (%.1f m/s) — Doppler will alias.', ...
        abs(v_radial_total), max_unambiguous_velocity);
end

%% Step 5: Propagation Channel & Hardware Impairments
txSignalBaseline = steeredSignal(:, 1);
rxSignalDoppler = txSignalBaseline .* exp(1i * 2 * pi * f_doppler * t);
rxSignalDelayed = delayseq(rxSignalDoppler, tau_bistatic, fs);

clock_jitter_rms = 25e-12;
cfo = 150;

jitter_noise = clock_jitter_rms * randn(size(t));
phase_error_mask = (2 * pi * fc * jitter_noise) + (2 * pi * cfo * t);
rxSignalCorrupted = rxSignalDelayed .* exp(1i * phase_error_mask);

rxFinal = awgn(rxSignalCorrupted, 15, 'measured');

fprintf('--- Channel & Impairments Complete ---\n');
fprintf('Injected Clock Jitter: %.1f ps RMS\n', clock_jitter_rms * 1e12);
fprintf('Injected CFO: %d Hz\n', cfo);
fprintf('Receiver SNR: 15 dB\n');

%% Step 6: Signal Processing & Spectrum Extraction
% FIX: Strip the cyclic prefix before FFT. This is what converts the
% physical linear delay back into the circular shift OFDM math assumes,
% making the reciprocal-filtering division valid again.
rxMatrixCP = reshape(rxFinal, N_sc + N_cp, N_sym);
rxMatrix = rxMatrixCP(N_cp+1:end, :);      % discard CP, keep N_sc useful samples

rxFreqGrid = fft(rxMatrix, N_sc, 1);
channelResponse = rxFreqGrid ./ ofdmGrid;  % reciprocal filtering: strip known data

radarImage = fftshift(fft(ifft(channelResponse, N_sc, 1), N_sym, 2), 2);

rangeAxis = linspace(0, c * N_sc / fs, N_sc);
T_sym_total = (N_sc + N_cp) / fs;
dopplerAxis = linspace(-0.5, 0.5, N_sym) * (1 / T_sym_total) * (c / fc);
%% Step 7: Graphical Metric Display (The Radar Screen)
figure('Name', '6G ISAC Simulator', 'Color', [1 1 1]);
imagesc(dopplerAxis, rangeAxis, 20*log10(abs(radarImage)));
axis xy;
colormap('jet');
colorbar;

xlabel('Estimated Radial Velocity (Doppler shift equivalent)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Estimated Bistatic Range (meters)', 'FontSize', 11, 'FontWeight', 'bold');
title('6G ISAC Range-Doppler Profile (with Hardware Impairments)', 'FontSize', 12);
grid on;

hold on;
plot(v_radial_total, total_Bistatic_Distance, 'wo', 'MarkerSize', 10, 'LineWidth', 2);
plot(f_doppler * (c/fc) / N_sc, total_Bistatic_Distance, 'wo', 'MarkerSize', 10, 'LineWidth', 2);
legend('Radar Heatmap', 'True Target Location', 'Location', 'best');

fprintf('--- Processing Complete. Check the popup figure! ---\n');

%% Task 1: Mapping the Synchronization Breakpoint Boundary
fprintf('--- Running Task 1: Sweeping Clock Jitter (1 to 200 ps) ---\n');

jitter_sweep_ps = 1:5:200;
range_error = zeros(size(jitter_sweep_ps));

for i = 1:length(jitter_sweep_ps)
    current_jitter_rms = jitter_sweep_ps(i) * 1e-12;
    jitter_noise_loop = current_jitter_rms * randn(size(t));

    phase_error_mask_loop = (2 * pi * fc * jitter_noise_loop) + (2 * pi * cfo * t);
    rxCorruptedLoop = rxSignalDelayed .* exp(1i * phase_error_mask_loop);
    rxFinalLoop = awgn(rxCorruptedLoop, 15, 'measured');

    % Same CP-stripping + reciprocal filtering as Step 6
    rxMatrixCPLoop = reshape(rxFinalLoop, N_sc + N_cp, N_sym);
    rxMatrixLoop = rxMatrixCPLoop(N_cp+1:end, :);
    rxFreqGridLoop = fft(rxMatrixLoop, N_sc, 1);
    channelResponseLoop = rxFreqGridLoop ./ ofdmGrid;
    radarImageLoop = fftshift(fft(ifft(channelResponseLoop, N_sc, 1), N_sym, 2), 2);

    [~, max_idx] = max(abs(radarImageLoop(:)));
    [peak_row, ~] = ind2sub(size(radarImageLoop), max_idx);

    estimated_range = rangeAxis(peak_row);
    range_error(i) = abs(estimated_range - total_Bistatic_Distance);
end

figure('Name', 'Hardware Limits', 'Color', [1 1 1]);
plot(jitter_sweep_ps, range_error, 'r-o', 'LineWidth', 2, 'MarkerFaceColor', 'r');
grid on;
xlabel('Receiver Clock Jitter RMS (picoseconds)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Absolute Tracking Error (meters)', 'FontSize', 11, 'FontWeight', 'bold');
title('6G ISAC: Radar Tracking Failure Threshold', 'FontSize', 12);
yline(10, 'k--', '10m Error Threshold', 'LineWidth', 1.5, 'LabelHorizontalAlignment', 'left');

fprintf('--- Task 1 Complete. Check the new performance graph! ---\n');

%% Task 2: Micro-Doppler Extraction (Drone Rotor Simulation)
fprintf('--- Running Task 2: Micro-Doppler Target Identification ---\n');

t_extended = (0 : (50e-3 * fs) - 1)' / fs;

rpm = 5000;
f_rot = rpm / 60;
omega = 2 * pi * f_rot;
L_blade = 0.15;

phase_body = 2 * pi * f_doppler * t_extended;
phase_rotor = (4 * pi / lambda) * L_blade * cos(omega * t_extended);

rx_extended = exp(1i * phase_body) + 0.3 * exp(1i * (phase_body + phase_rotor));
rx_extended = awgn(rx_extended, 15, 'measured');

f_rotor_max = 2 * L_blade * omega / lambda;
fs_decimated = max(20e3, ceil(3 * f_rotor_max / 1000) * 1000);
fprintf('Expected peak micro-Doppler: %.1f kHz -> using fs_decimated = %.0f kHz\n', ...
    f_rotor_max/1e3, fs_decimated/1e3);

g = gcd(round(fs_decimated), round(fs));
rx_decimated = resample(rx_extended, round(fs_decimated)/g, round(fs)/g);

figure('Name', 'Micro-Doppler Signature', 'Color', [1 1 1]);
spectrogram(rx_decimated, kaiser(256, 10), 240, 1024, fs_decimated, 'centered', 'yaxis');
colormap('jet');
title('Micro-Doppler Signature: Drone Rotors at 5000 RPM', 'FontSize', 12);

fprintf('--- Task 2 Complete. Look for the sinusoidal pattern flanking the main Doppler! ---\n');

%% Step 8: ISAC Multi-Objective Precoding (Spatial Nulling)
fprintf('--- Calculating Zero-Forcing ISAC Precoder ---\n');

sv = phased.SteeringVector('SensorArray', ulaArray, 'PropagationSpeed', c);
a_ue  = conj(sv(fc, userAngle));
a_tgt = conj(sv(fc, targetAngle));

H_matrix = [a_ue.'; a_tgt.'];
P_zf = H_matrix' * inv(H_matrix * H_matrix');
w_radar_zf = P_zf(:, 2);
w_radar_zf = w_radar_zf / norm(w_radar_zf);

figure('Name', 'Spatial Nulling', 'Color', [1 1 1]);
pattern(ulaArray, fc, -90:90, 0, 'Weights', w_radar_zf, 'CoordinateSystem', 'rectangular');
title('ISAC Zero-Forcing Radiation Pattern', 'FontSize', 12);
xline(targetAngle(1), 'r--', 'Target (30^{\circ})', 'LineWidth', 1.5, 'LabelVerticalAlignment', 'bottom');
xline(userAngle(1), 'g--', 'UE Direct Path Null (-15^{\circ})', 'LineWidth', 1.5, 'LabelVerticalAlignment', 'bottom');

resp_at_UE = abs(a_ue.' * w_radar_zf);
fprintf('Response at UE angle (-15 deg): %.2f dB (should be very negative)\n', 20*log10(resp_at_UE));

%% Step 9: Time-Varying Kinematics (Bird vs. Accelerating Drone)
fprintf('--- Simulating Variable Target Kinematics ---\n');

t_dyn = (0 : (100e-3 * fs) - 1)' / fs;

f_flap = 5;
flap_envelope = (t_dyn < 0.05);
phase_bird_wings = (4 * pi / lambda) * 0.3 * sin(2 * pi * f_flap * t_dyn) .* flap_envelope;
rx_bird = exp(1i * (2 * pi * f_doppler * t_dyn)) + 0.4 * exp(1i * ((2 * pi * f_doppler * t_dyn) + phase_bird_wings));
rx_bird = awgn(rx_bird, 15, 'measured');

rpm_start = 2000;
rpm_end = 6000;
rpm_dynamic = linspace(rpm_start, rpm_end, length(t_dyn))';
f_rot_dynamic = rpm_dynamic / 60;
omega_dynamic = 2 * pi * f_rot_dynamic;
% Integrate the changing angular velocity to get the true instantaneous phase
integrated_theta = cumtrapz(t_dyn, omega_dynamic);
phase_drone_rotors = (4 * pi / lambda) * L_blade * cos(integrated_theta);rx_drone_dyn = exp(1i * (2 * pi * f_doppler * t_dyn)) + 0.3 * exp(1i * ((2 * pi * f_doppler * t_dyn) + phase_drone_rotors));
rx_drone_dyn = awgn(rx_drone_dyn, 15, 'measured');

f_rotor_max_dyn = 2 * L_blade * (2*pi*rpm_end/60) / lambda;
fs_decimated2 = max(20e3, ceil(3 * f_rotor_max_dyn / 1000) * 1000);
fprintf('Expected peak micro-Doppler (accelerating drone): %.1f kHz -> using fs_decimated = %.0f kHz\n', ...
    f_rotor_max_dyn/1e3, fs_decimated2/1e3);

g2 = gcd(round(fs_decimated2), round(fs));
rx_bird_dec = resample(rx_bird, round(fs_decimated2)/g2, round(fs)/g2);
rx_drone_dec = resample(rx_drone_dyn, round(fs_decimated2)/g2, round(fs)/g2);

figure('Name', 'Target Classification', 'Color', [1 1 1], 'Position', [100, 100, 1000, 400]);

subplot(1,2,1);
spectrogram(rx_bird_dec, kaiser(256, 10), 240, 1024, fs_decimated2, 'centered', 'yaxis');
title('Biological: Flapping to Glide Phase'); colormap('jet');

subplot(1,2,2);
spectrogram(rx_drone_dec, kaiser(256, 10), 240, 1024, fs_decimated2, 'centered', 'yaxis');
title('Mechanical: Accelerating RPM Maneuver'); colormap('jet');

fprintf('--- Dynamic Simulation Complete. Check the radiation pattern and spectrograms! ---\n');

%% Step 10: UE Downlink Communication Decoding (The "C" in ISAC)
fprintf('--- Decoding UE Communication Link ---\n');

w_ue_data = conj(sv(fc, userAngle));
tx_ue_signal = txSignalStream * w_ue_data.';

rx_ue_ideal = tx_ue_signal(:, 1);
rx_ue_noisy = awgn(rx_ue_ideal, 20, 'measured');

% FIX: UE reception must also strip the CP before FFT demod, since the
% transmitted stream now includes CP samples for every symbol.
rx_ue_matrixCP = reshape(rx_ue_noisy, N_sc + N_cp, N_sym);
rx_ue_matrix = rx_ue_matrixCP(N_cp+1:end, :);
rx_ue_freq = fft(rx_ue_matrix, N_sc);

rx_symbols = rx_ue_freq(:);
rxBits = qamdemod(rx_symbols, 4, 'OutputType', 'bit', 'UnitAveragePower', true);

[number_of_errors, bit_error_rate] = biterr(txBits, rxBits);

figure('Name', 'UE Data Constellation', 'Color', [1 1 1]);
plot(rx_symbols, 'b.', 'MarkerSize', 10);
hold on;
ideal_const = qammod([0 1 2 3]', 4, 'UnitAveragePower', true);
plot(ideal_const, 'r+', 'MarkerSize', 12, 'LineWidth', 2);

title(sprintf('UE Received 4-QAM Constellation\nBER: %.2e | SNR: 20 dB', bit_error_rate), 'FontSize', 12);
xlabel('In-Phase (I)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Quadrature (Q)', 'FontSize', 11, 'FontWeight', 'bold');
grid on; axis square;

fprintf('UE Downlink Successful. Bit Error Rate: %f\n', bit_error_rate);
fprintf('--- Full 6G ISAC Simulation Complete! ---\n');

%% Step 11: Electronic Sector Scanning (Search & Detect Mode)
fprintf('--- Initiating Electronic Beam Sweep ---\n');

scan_angles = -60:2:60;

figure('Name', 'Active Electronic Scan', 'Color', [1 1 1]);

for i = 1:length(scan_angles)
    current_scan_angle = scan_angles(i);

    a_scan = conj(sv(fc, [current_scan_angle; 0]));

    H_scan = [a_ue.'; a_scan.'];
    P_scan = H_scan' * inv(H_scan * H_scan');
    w_scan = P_scan(:, 2);
    w_scan = w_scan / norm(w_scan);

    pattern(ulaArray, fc, -90:90, 0, 'Weights', w_scan, 'CoordinateSystem', 'rectangular');
    title(sprintf('ISAC Search Mode: Scanning %d^{\\circ}', current_scan_angle), 'FontSize', 14);

    xline(userAngle(1), 'g--', 'UE Direct Path Null (-15^{\circ})', 'LineWidth', 2, 'LabelVerticalAlignment', 'bottom');

    ylim([-60 20]);
    drawnow;
    pause(0.05);
end

fprintf('--- Sector Scan Complete. Waiting for Target Detection... ---\n');