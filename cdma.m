%% CDMA Spread Spectrum Demo: Multiple Users Sharing One Band via Codes
clear; clc; close all;

%% 1. System Parameters
chip_rate_factor = 16;    % how much each data bit is "spread" (chips per bit)
num_data_bits    = 8;     % length of each user's message

%% 2. User Data (narrowband bit streams, bipolar +-1)
bitsA = 2*randi([0 1], 1, num_data_bits) - 1;
bitsB = 2*randi([0 1], 1, num_data_bits) - 1;
bitsC = 2*randi([0 1], 1, num_data_bits) - 1;

fprintf('User A original bits: %s\n', mat2str((bitsA+1)/2));
fprintf('User B original bits: %s\n', mat2str((bitsB+1)/2));
fprintf('User C original bits: %s\n', mat2str((bitsC+1)/2));

%% 3. Unique Spreading Codes (Walsh-like orthogonal codes, length = chip_rate_factor)
% Using Hadamard matrix rows as orthogonal codes (same principle as IS-95 Walsh codes)
H = hadamard(chip_rate_factor);
codeA = H(2,:);   % unique code for user A
codeB = H(3,:);   % unique code for user B
codeC = H(5,:);   % unique code for user C

%% 4. Upsample bits to chip rate (narrowband -> hold each bit for chip_rate_factor samples)
narrowbandA = kron(bitsA, ones(1,chip_rate_factor));
narrowbandB = kron(bitsB, ones(1,chip_rate_factor));
narrowbandC = kron(bitsC, ones(1,chip_rate_factor));

%% 5. SPREADING: multiply each bit's chip-duration hold by that user's code, repeated per bit
spreadA = kron(bitsA, codeA);
spreadB = kron(bitsB, codeB);
spreadC = kron(bitsC, codeC);

%% 6. Channel: all three users transmit simultaneously in the same band (simple sum)
composite = spreadA + spreadB + spreadC;

%% 7. DESPREADING at receiver: correlate composite signal against each user's own code
% Reshape composite into blocks of chip_rate_factor (one block per original bit)
numBits = length(bitsA);
decodedA = zeros(1, numBits);
decodedB = zeros(1, numBits);
decodedC = zeros(1, numBits);

for k = 1:numBits
    block = composite((k-1)*chip_rate_factor + 1 : k*chip_rate_factor);
    % correlate = multiply by code and sum (dot product), then normalize
    decodedA(k) = sum(block .* codeA) / chip_rate_factor;
    decodedB(k) = sum(block .* codeB) / chip_rate_factor;
    decodedC(k) = sum(block .* codeC) / chip_rate_factor;
end

decodedA_bits = decodedA > 0;
decodedB_bits = decodedB > 0;
decodedC_bits = decodedC > 0;

fprintf('\nUser A decoded bits : %s | Errors: %d\n', mat2str(decodedA_bits), sum((bitsA>0) ~= decodedA_bits));
fprintf('User B decoded bits : %s | Errors: %d\n', mat2str(decodedB_bits), sum((bitsB>0) ~= decodedB_bits));
fprintf('User C decoded bits : %s | Errors: %d\n', mat2str(decodedC_bits), sum((bitsC>0) ~= decodedC_bits));

%% ================= PLOTS =================

figure('Position',[100 100 950 950]);

% Plot 1: Original narrowband bits (all 3 users, before spreading)
subplot(6,1,1);
stairs(narrowbandA, 'LineWidth',1.5,'Color','#0072BD'); hold on;
stairs(narrowbandB, 'LineWidth',1.5,'Color','#D95319');
stairs(narrowbandC, 'LineWidth',1.5,'Color','#77AC30');
title('1. Original Narrowband Bit Streams (before spreading) - User A, B, C');
xlabel('Chip samples'); ylabel('Amplitude'); grid on; ylim([-1.5 1.5]);
legend('User A','User B','User C','Location','best');

% Plot 2: Each user's unique spreading code (one bit period shown)
subplot(6,1,2);
stairs(repmat(codeA,1,1), 'LineWidth',1.5,'Color','#0072BD'); hold on;
stairs(repmat(codeB,1,1), '--','LineWidth',1.5,'Color','#D95319');
stairs(repmat(codeC,1,1), ':','LineWidth',2,'Color','#77AC30');
title('2. Unique Spreading (Walsh/Hadamard) Codes per User - one bit period');
xlabel('Chip index'); ylabel('Code value'); grid on; ylim([-1.5 1.5]);
legend('Code A','Code B','Code C','Location','best');

% Plot 3: Spread signals (after multiplying data by code) - individually
subplot(6,1,3);
stairs(spreadA, 'LineWidth',1.2,'Color','#0072BD'); hold on;
stairs(spreadB, 'LineWidth',1.2,'Color','#D95319');
stairs(spreadC, 'LineWidth',1.2,'Color','#77AC30');
title('3. Spread Signals (data x code) - wideband, still separable here');
xlabel('Chip samples'); ylabel('Amplitude'); grid on;
legend('Spread A','Spread B','Spread C','Location','best');

% Plot 4: Composite signal - what actually travels over the air (all summed)
subplot(6,1,4);
plot(composite, 'LineWidth',1.2,'Color','k');
title('4. Composite Transmitted Signal (A+B+C overlapped) - looks like noise');
xlabel('Chip samples'); ylabel('Amplitude'); grid on;

% Plot 5: Despreading correlation output for each user vs decision threshold
subplot(6,1,5);
stem(decodedA, 'filled','Color','#0072BD'); hold on;
stem(decodedB, 'filled','Color','#D95319');
stem(decodedC, 'filled','Color','#77AC30');
yline(0,'--r');
title('5. Despread Correlator Output per User (sampled per bit)');
xlabel('Bit index'); ylabel('Correlation value'); grid on;
legend('Decoded A','Decoded B','Decoded C','Zero threshold','Location','best');

% Plot 6: Original vs decoded bits comparison (User A example)
subplot(6,1,6);
stairs(kron((bitsA>0), ones(1,chip_rate_factor)), 'LineWidth',1.5,'Color','#0072BD'); hold on;
stairs(kron(double(decodedA_bits), ones(1,chip_rate_factor)), '--','LineWidth',1.5,'Color','k');
title('6. User A: Original vs Decoded Bits (after despreading)');
xlabel('Chip samples'); ylabel('Bit value'); grid on; ylim([-0.5 1.5]);
legend('Original A','Decoded A','Location','best');

sgtitle('CDMA Spread Spectrum: Spreading, Composite Transmission, and Despreading');

%% Extra figure: Cross-correlation demonstrating code orthogonality
figure('Position',[100 100 700 400]);
crossAB = sum(codeA .* codeB);
crossAC = sum(codeA .* codeC);
autoAA  = sum(codeA .* codeA);
bar([autoAA, crossAB, crossAC]);
set(gca,'XTickLabel',{'A \cdot A (auto)','A \cdot B (cross)','A \cdot C (cross)'});
title('Code Orthogonality: Auto-correlation vs Cross-correlation');
ylabel('Correlation value'); grid on;