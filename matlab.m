%% Step 1: 6G ISAC Basic Environment & System Parameters
clear; clc; close all;

% --- 1. Physical Constants ---
c = 3e8;                % Speed of light in a vacuum (m/s)

% --- 2. RF Carrier & Bandwidth ---
fc = 28e9;              % Carrier Frequency: 28 GHz (mmWave band)
lambda = c / fc;        % Wavelength (approx 1.07 cm)
fs = 100e6;             % System Sampling Rate / Bandwidth: 100 MHz

% --- 3. OFDM Waveform Parameters ---
N_sc = 1024;            % Number of Subcarriers
N_sym = 14;             % Number of OFDM symbols per slot (standard cell structure)

% --- 4. Derived System Capabilities ---
delta_f = fs / N_sc;    % Subcarrier spacing (~97.6 kHz)
T_sym = 1 / delta_f;    % Useful symbol duration (~10.24 us)

max_unambiguous_range = c / (2 * delta_f); % Max radar range before aliasing occurs

% --- Console Output for Verification ---
fprintf('--- 6G ISAC Environment Initialized ---\n');
fprintf('Carrier Frequency: %.1f GHz\n', fc/1e9);
fprintf('Wavelength: %.2f mm\n', lambda*1e3);
fprintf('Subcarrier Spacing: %.2f kHz\n', delta_f/1e3);
fprintf('Theoretical Max Radar Range: %.2f meters\n', max_unambiguous_range);
%% Step 2: Joint ISAC Waveform Generation
% The dual-purpose signal: Downlink data + Radar pulses

% --- 1. Communication Payload ---
% Generate random bits for a connected mobile user (2 bits per symbol for 4-QAM)
numBits = N_sc * N_sym * 2;
txBits = randi([0 1], numBits, 1); 

% Modulate bits into complex symbols (4-QAM / QPSK)
qamData = qammod(txBits, 4, 'InputType', 'bit', 'UnitAveragePower', true);

% --- 2. OFDM Time-Frequency Grid ---
% Reshape the 1D QAM data into a 2D matrix
% Rows = Frequency (Subcarriers), Columns = Time (OFDM Symbols)
ofdmGrid = reshape(qamData, N_sc, N_sym);

% --- 3. Baseband Time-Domain Conversion (IFFT) ---
% Transform frequency-domain subcarriers to a time-domain waveform
txWaveform = ifft(ofdmGrid, N_sc);

% Serialize the 2D matrix into a continuous 1D transmission stream
txSignalStream = txWaveform(:);
nSamples = length(txSignalStream);

% --- 4. Simulation Time Vector ---
% Create an absolute time vector for tracking physics and delays
t = (0:nSamples-1)' / fs; 

fprintf('--- Waveform Generation Complete ---\n');
fprintf('Total transmission duration: %.2f microseconds\n', t(end)*1e6);
fprintf('Total samples generated: %d\n', nSamples);

%% Step 3: Transmit Antenna Array & Spatial Beamforming
% Modeling the 6G Base Station (Tx) antenna array

% --- 1. Array Geometry ---
numElements = 16;
elementSpacing = lambda / 2; % Standard half-wavelength spacing
ulaArray = phased.ULA('NumElements', numElements, 'ElementSpacing', elementSpacing);

% --- 2. Define Spatial Angles ---
% Angles are defined as [Azimuth; Elevation] in degrees
targetAngle = [30; 0];  % Non-cooperative Drone is at 30 degrees azimuth
userAngle = [-15; 0];   % Mobile Comms User is at -15 degrees azimuth

% --- 3. Compute Steering Weights ---
% We calculate the complex phase shifts required to steer the beam to 30 degrees.
sv = phased.SteeringVector('SensorArray', ulaArray, 'PropagationSpeed', c);
w_tx = sv(fc, targetAngle); % Extract the 16x1 complex weight vector

% --- 4. Apply Spatial Scaling ---
% Multiply our 1D time-domain signal by the 16x1 weight vector.
% The result is a matrix where each column is the signal fed to a specific antenna element.
steeredSignal = txSignalStream * w_tx.';

fprintf('--- Antenna & Beamforming Complete ---\n');
fprintf('Antenna Elements: %d\n', numElements);
fprintf('Beam Steered Towards: %d degrees Azimuth\n', targetAngle(1));
fprintf('Steered Signal Matrix Size: %d x %d\n', size(steeredSignal, 1), size(steeredSignal, 2));

%% Step 4: Bistatic Geometry & Target Physics Model
% Modeling the 3D spatial layout and the resulting physical signal shifts

% --- 1. 3D Coordinate Setup (meters) ---
% Format: [X; Y; Z]
pos_SiteA = [0; 0; 0];         % Transmitter (Macro-gNB) at origin
pos_SiteB = [800; 0; 0];       % Receiver (RSU) located 800m down the road
pos_Drone = [400; 300; 150];   % Drone flying midway, offset by 300m, altitude 150m

% --- 2. Target Dynamics ---
% Drone velocity vector [Vx; Vy; Vz] in m/s (e.g., flying mostly along -X)
v_Drone = [-15; 5; 0];         

% --- 3. Geometric Path & Delay Calculations ---
% Calculate Euclidean distances
d_TxToTarget = norm(pos_Drone - pos_SiteA);
d_TargetToRx = norm(pos_SiteB - pos_Drone);
total_Bistatic_Distance = d_TxToTarget + d_TargetToRx;

% Calculate absolute propagation delay (tau)
tau_bistatic = total_Bistatic_Distance / c;

% --- 4. Bistatic Doppler Shift Calculation ---
% Calculate the unit vectors from the drone to both sites
u_TargetToTx = (pos_SiteA - pos_Drone) / d_TxToTarget;
u_TargetToRx = (pos_SiteB - pos_Drone) / d_TargetToRx;

% Radial velocity is the projection of the drone's velocity onto these vectors
% Positive radial velocity means closing the distance (higher frequency)
v_radial_tx = dot(v_Drone, u_TargetToTx);
v_radial_rx = dot(v_Drone, u_TargetToRx);
v_radial_total = v_radial_tx + v_radial_rx;

% Calculate the resulting Doppler shift in Hz
f_doppler = v_radial_total / lambda; 

fprintf('--- 3D Geometry & Physics Complete ---\n');
fprintf('Total Signal Path Distance: %.2f meters\n', total_Bistatic_Distance);
fprintf('Propagation Delay: %.2f microseconds\n', tau_bistatic * 1e6);
fprintf('Total Radial Velocity: %.2f m/s\n', v_radial_total);
fprintf('Bistatic Doppler Shift: %.2f Hz\n', f_doppler);
%% Step 5: Propagation Channel & Hardware Impairments
% Modeling the over-the-air flight and Site B's unsynchronized receiver crystal

% --- 1. Apply Doppler Shift ---
% For simplicity in this baseband model, we extract the signal from the first 
% transmit antenna element to represent our primary spatial path.
txSignalBaseline = steeredSignal(:, 1);
rxSignalDoppler = txSignalBaseline .* exp(1i * 2 * pi * f_doppler * t);

% --- 2. Apply Propagation Delay ---
% Physically shift the waveform in time by our calculated bistatic tau
rxSignalDelayed = delayseq(rxSignalDoppler, tau_bistatic, fs);

% --- 3. Inject Hardware Synchronization Errors ---
% Site B operates an independent Local Oscillator (LO)
clock_jitter_rms = 25e-12; % 25 picoseconds RMS timing noise
cfo = 150;                 % Carrier Frequency Offset: 150 Hz mismatch

% Construct the compound error phase mask
% Jitter causes random phase walks; CFO causes a linear phase ramp over time
jitter_noise = clock_jitter_rms * randn(size(t));
phase_error_mask = (2 * pi * fc * jitter_noise) + (2 * pi * cfo * t);

% Corrupt the incoming signal with Site B's internal phase errors
rxSignalCorrupted = rxSignalDelayed .* exp(1i * phase_error_mask);

% --- 4. Thermal Channel Noise ---
% Mix down with additive white Gaussian thermal channel noise (SNR = 15 dB)
rxFinal = awgn(rxSignalCorrupted, 15, 'measured');

fprintf('--- Channel & Impairments Complete ---\n');
fprintf('Injected Clock Jitter: %.1f ps RMS\n', clock_jitter_rms * 1e12);
fprintf('Injected CFO: %d Hz\n', cfo);
fprintf('Receiver SNR: 15 dB\n');
%% Step 6: Signal Processing & Spectrum Extraction
% Acting as the radar DSP to decode the raw voltage into physical metrics

% --- 1. Frame Reshaping ---
% Reshape the 1D received stream back into the 2D OFDM grid (Subcarriers x Symbols)
rxMatrix = reshape(rxFinal, N_sc, N_sym);

% --- 2. 2D Fast Fourier Transform (FFT) ---
% The 1st FFT extracts the Range (Time Delay)
% The 2nd FFT extracts the Doppler (Velocity) over the 14 symbols
radarImage = fftshift(fft2(rxMatrix), 2);

% --- 3. Axis Generation for Plotting ---
% Calculate the physical bounds for our graph based on our system parameters
rangeAxis = linspace(0, c * N_sc / fs, N_sc);
dopplerAxis = linspace(-fs/2, fs/2, N_sym) * (c / fc) / N_sc;


%% Step 7: Graphical Metric Display (The Radar Screen)
figure('Name', '6G ISAC Simulator', 'Color', [1 1 1]);

% Plot the 2D matrix as a heatmap
imagesc(dopplerAxis, rangeAxis, 20*log10(abs(radarImage)));
axis xy;
colormap('jet');
colorbar;

% Formatting
xlabel('Estimated Radial Velocity (Doppler shift equivalent)', 'FontSize', 11, 'FontWeight', 'bold');
ylabel('Estimated Bistatic Range (meters)', 'FontSize', 11, 'FontWeight', 'bold');
title('6G ISAC Range-Doppler Profile (with Hardware Impairments)', 'FontSize', 12);
grid on;

% Add a target marker to show where the drone *should* be based on our physics math
hold on;
plot(f_doppler * (c/fc) / N_sc, total_Bistatic_Distance, 'wo', 'MarkerSize', 10, 'LineWidth', 2);
legend('Radar Heatmap', 'True Target Location', 'Location', 'best');

fprintf('--- Processing Complete. Check the popup figure! ---\n');
%% Task 1: Mapping the Synchronization Breakpoint Boundary
fprintf('--- Running Task 1: Sweeping Clock Jitter (1 to 200 ps) ---\n');

% 1. Setup the Sweep Parameters
jitter_sweep_ps = 1:5:200; % Sweep from 1 ps to 200 ps in steps of 5
range_error = zeros(size(jitter_sweep_ps));

% 2. Execute the Loop
for i = 1:length(jitter_sweep_ps)
    % Inject current jitter level
    current_jitter_rms = jitter_sweep_ps(i) * 1e-12;
    jitter_noise_loop = current_jitter_rms * randn(size(t));

    % Reconstruct Phase Mask & Corrupt Signal
    phase_error_mask_loop = (2 * pi * fc * jitter_noise_loop) + (2 * pi * cfo * t);
    rxCorruptedLoop = rxSignalDelayed .* exp(1i * phase_error_mask_loop);
    rxFinalLoop = awgn(rxCorruptedLoop, 15, 'measured'); % 15 dB SNR

    % Process Radar Matrix
    rxMatrixLoop = reshape(rxFinalLoop, N_sc, N_sym);
    radarImageLoop = fftshift(fft2(rxMatrixLoop), 2);

    % Locate the maximum energy peak (Radar's best guess of target location)
    [~, max_idx] = max(abs(radarImageLoop(:)));
    [peak_row, ~] = ind2sub(size(radarImageLoop), max_idx);

    % Calculate absolute error in meters
    estimated_range = rangeAxis(peak_row);
    range_error(i) = abs(estimated_range - total_Bistatic_Distance);
end

% 3. Plot the Breakpoint Boundary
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

% 1. Extended Observation Window
% A single 143us frame is too short to see an 83 Hz rotation.
% We simulate an extended 50 ms observation window to capture multiple rotations.
t_extended = (0 : (50e-3 * fs) - 1)' / fs; 

% 2. Drone Rotor Parameters
rpm = 5000;                     % Rotor speed in RPM
f_rot = rpm / 60;               % Rotation frequency (~83.3 Hz)
omega = 2 * pi * f_rot;         % Angular velocity
L_blade = 0.15;                 % Rotor blade length (15 cm)

% 3. Micro-Doppler Physics Modeling
% Main body Doppler shift (constant radial velocity)
phase_body = 2 * pi * f_doppler * t_extended;

% Rotor phase modulation (sinusoidal displacement of the spinning blades)
phase_rotor = (4 * pi / lambda) * L_blade * cos(omega * t_extended);

% Combine reflections: Main body (strong) + Rotor blades (weaker)
% We use an unmodulated carrier baseline here to cleanly isolate the Doppler spectrum
rx_extended = exp(1i * phase_body) + 0.3 * exp(1i * (phase_body + phase_rotor));

% Mix with channel noise
rx_extended = awgn(rx_extended, 15, 'measured');

% 4. Signal Processing: Decimation & Spectrogram
% Decimate the 100 MHz signal down to 20 kHz to zoom tightly into the audible Doppler range
fs_decimated = 20e3; 
rx_decimated = decimate(rx_extended, fs / fs_decimated);

% Generate the Short-Time Fourier Transform (STFT) Spectrogram
figure('Name', 'Micro-Doppler Signature', 'Color', [1 1 1]);
spectrogram(rx_decimated, kaiser(256, 10), 240, 1024, fs_decimated, 'centered', 'yaxis');
colormap('jet');
title('Micro-Doppler Signature: Drone Rotors at 5000 RPM', 'FontSize', 12);

fprintf('--- Task 2 Complete. Look for the sinusoidal pattern flanking the main Doppler! ---\n');

%% Step 8: ISAC Multi-Objective Precoding (Spatial Nulling)
fprintf('--- Calculating Zero-Forcing ISAC Precoder ---\n');

% 1. Extract Steering Vectors for both paths
sv = phased.SteeringVector('SensorArray', ulaArray, 'PropagationSpeed', c);
a_ue = sv(fc, userAngle);    % Vector for Direct Path to UE (-15 deg)
a_tgt = sv(fc, targetAngle); % Vector for Radar Target (30 deg)

% 2. Construct Channel Matrix and Zero-Forcing Precoder
% H represents the spatial channels we want to interact with
H_matrix = [a_ue.'; a_tgt.']; 

% Calculate the ZF Precoding Matrix: P = H^H * inv(H * H^H)
P_zf = H_matrix' * inv(H_matrix * H_matrix');

% Extract the specific 16x1 weight vector for the radar transmission
% This vector shoots energy at 30 degrees, but mathematically forces a null at -15 degrees
w_radar_zf = P_zf(:, 2); 

% Normalize power to prevent hardware clipping
w_radar_zf = w_radar_zf / norm(w_radar_zf);

% 3. Visualize the Spatial Radiation Pattern
figure('Name', 'Spatial Nulling', 'Color', [1 1 1]);
pattern(ulaArray, fc, -90:90, 0, 'Weights', w_radar_zf, 'CoordinateSystem', 'rectangular');
title('ISAC Zero-Forcing Radiation Pattern', 'FontSize', 12);
xline(targetAngle(1), 'r--', 'Target (30^{\circ})', 'LineWidth', 1.5, 'LabelVerticalAlignment', 'bottom');
xline(userAngle(1), 'g--', 'UE Direct Path Null (-15^{\circ})', 'LineWidth', 1.5, 'LabelVerticalAlignment', 'bottom');

%% Step 9: Time-Varying Kinematics (Bird vs. Accelerating Drone)
fprintf('--- Simulating Variable Target Kinematics ---\n');

% 1. Extended Time Vector (100 ms to capture dynamic changes)
t_dyn = (0 : (100e-3 * fs) - 1)' / fs; 

% --- BIRD MODEL (Flapping to Gliding) ---
f_flap = 5; % Biological flapping frequency: 5 Hz
% Create a time-varying envelope: Flaps for first 50ms, then glides
flap_envelope = (t_dyn < 0.05); 
% Wing displacement creates slow, low-frequency phase shifts
phase_bird_wings = (4 * pi / lambda) * 0.3 * sin(2 * pi * f_flap * t_dyn) .* flap_envelope;
% Combine static body shift with dynamic wing shift
rx_bird = exp(1i * (2 * pi * f_doppler * t_dyn)) + 0.4 * exp(1i * ((2 * pi * f_doppler * t_dyn) + phase_bird_wings));
rx_bird = awgn(rx_bird, 15, 'measured');

% --- DRONE MODEL (Accelerating RPM) ---
% Drone accelerates from 2000 RPM to 6000 RPM over the 100ms window
rpm_start = 2000;
rpm_end = 6000;
rpm_dynamic = linspace(rpm_start, rpm_end, length(t_dyn))';
f_rot_dynamic = rpm_dynamic / 60;

% Integrate the changing frequency to get instantaneous phase
omega_dynamic = 2 * pi * f_rot_dynamic;
phase_drone_rotors = (4 * pi / lambda) * L_blade * cos(omega_dynamic .* t_dyn);
% Combine static body shift with dynamic rotor shift
rx_drone_dyn = exp(1i * (2 * pi * f_doppler * t_dyn)) + 0.3 * exp(1i * ((2 * pi * f_doppler * t_dyn) + phase_drone_rotors));
rx_drone_dyn = awgn(rx_drone_dyn, 15, 'measured');

% 2. Decimate and Generate Spectrograms for Comparison
fs_decimated = 20e3; 
rx_bird_dec = decimate(rx_bird, fs / fs_decimated);
rx_drone_dec = decimate(rx_drone_dyn, fs / fs_decimated);

figure('Name', 'Target Classification', 'Color', [1 1 1], 'Position', [100, 100, 1000, 400]);

subplot(1,2,1);
spectrogram(rx_bird_dec, kaiser(256, 10), 240, 1024, fs_decimated, 'centered', 'yaxis');
title('Biological: Flapping to Glide Phase'); colormap('jet');

subplot(1,2,2);
spectrogram(rx_drone_dec, kaiser(256, 10), 240, 1024, fs_decimated, 'centered', 'yaxis');
title('Mechanical: Accelerating RPM Maneuver'); colormap('jet');

fprintf('--- Dynamic Simulation Complete. Check the radiation pattern and spectrograms! ---\n');

%% Step 10: UE Downlink Communication Decoding (The "C" in ISAC)
fprintf('--- Decoding UE Communication Link ---\n');

% 1. Transmit Data Beam to UE
% Steer the OFDM data stream directly to the UE at -15 degrees
w_ue_data = sv(fc, userAngle);
tx_ue_signal = txSignalStream * w_ue_data.';

% 2. UE Reception & Channel Noise
% The UE receives the signal via a direct Line-of-Sight path (no bistatic radar delay)
rx_ue_ideal = tx_ue_signal(:, 1); % Simplified single-antenna reception at the phone
rx_ue_noisy = awgn(rx_ue_ideal, 20, 'measured'); % 20 dB SNR for a clean direct path

% 3. Baseband OFDM Demodulation
% Reshape the 1D stream back into the Time-Frequency OFDM Grid
rx_ue_matrix = reshape(rx_ue_noisy, N_sc, N_sym);
% Fast Fourier Transform to extract the complex symbols from the subcarriers
rx_ue_freq = fft(rx_ue_matrix, N_sc); 

% 4. QAM Symbol Extraction & Bit Error Calculation
rx_symbols = rx_ue_freq(:);
% Demodulate the noisy complex symbols back into binary 1s and 0s
rxBits = qamdemod(rx_symbols, 4, 'OutputType', 'bit', 'UnitAveragePower', true);

% Compare received bits to the original txBits to find the Bit Error Rate (BER)
[number_of_errors, bit_error_rate] = biterr(txBits, rxBits);

% 5. Graphical Constellation Display
figure('Name', 'UE Data Constellation', 'Color', [1 1 1]);
plot(rx_symbols, 'b.', 'MarkerSize', 10);
hold on;
% Plot the 4 ideal mathematical center points for reference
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

% 1. Define the sweep sector bounds (-60 to +60 degrees)
scan_angles = -60:2:60; 

figure('Name', 'Active Electronic Scan', 'Color', [1 1 1]);

% 2. Execute the rapid electronic sweep
for i = 1:length(scan_angles)
    current_scan_angle = scan_angles(i);

    % Re-calculate the Steering Vector for the current sweep angle
    a_scan = sv(fc, [current_scan_angle; 0]);

    % Re-calculate the Zero-Forcing matrix to protect the UE (-15 deg)
    % while sweeping the radar beam
    H_scan = [a_ue.'; a_scan.']; 
    P_scan = H_scan' * inv(H_scan * H_scan');
    w_scan = P_scan(:, 2);
    w_scan = w_scan / norm(w_scan); % Normalize power

    % 3. Plot the instantaneous radiation pattern
    pattern(ulaArray, fc, -90:90, 0, 'Weights', w_scan, 'CoordinateSystem', 'rectangular');
    title(sprintf('ISAC Search Mode: Scanning %d^{\\circ}', current_scan_angle), 'FontSize', 14);

    % Keep the UE null marker stationary for visual reference
    xline(userAngle(1), 'g--', 'UE Direct Path Null (-15^{\circ})', 'LineWidth', 2, 'LabelVerticalAlignment', 'bottom');

    % Lock the Y-axis so the animation doesn't jitter
    ylim([-60 20]);

    % Force MATLAB to draw the frame instantly
    drawnow;

    % Pause briefly to make the sweeping animation visible to the human eye
    pause(0.05); 
end

fprintf('--- Sector Scan Complete. Waiting for Target Detection... ---\n');