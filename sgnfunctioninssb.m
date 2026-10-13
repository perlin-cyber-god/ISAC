% 1. Define time and a test signal (a simple cosine wave)
Fs = 1000;                    % Sampling frequency (Hz)
t = 0:1/Fs:1-1/Fs;            % 1-second time vector
f0 = 5;                       % Signal frequency (5 Hz)
x = cos(2*pi*f0*t);           % Original signal

N = length(x);
X = fft(x);                   % Convert to frequency domain

% 2. Create the -j * sgn(w) filter in the DFT domain
% MATLAB's fft order: [DC, positive frequencies, Nyquist (if even), negative frequencies]
H = zeros(1, N); 

% Positive frequencies get multiplied by -j
H(2:floor(N/2)) = -1i; 

% Negative frequencies get multiplied by +j (since sgn(w) is -1, -j * -1 = +j)
H(floor(N/2)+2:end) = 1i; 

% DC and Nyquist components are set to 0
H(1) = 0; 
if mod(N,2) == 0
    H(floor(N/2)+1) = 0;
end

% 3. Apply the filter in the frequency domain
X_hilbert = X .* H;

% 4. Convert back to time domain
x_transformed = real(ifft(X_hilbert)); 

% 5. Compare with MATLAB's built-in function
% Remember, imag(hilbert(x)) gives the exact Hilbert Transform
matlab_hilbert = imag(hilbert(x));

% Verify both methods match
max_difference = max(abs(x_transformed - matlab_hilbert));
fprintf('Difference between manual -j*sgn(w) and MATLAB tool: %e\n', max_difference);
