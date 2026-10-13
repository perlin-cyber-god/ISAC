clc;
clear;
close all;

N = 1024;
Fs = 10e3;

% Windows
w_rect = ones(N,1);
w_hann = hann(N);
w_hamming = hamming(N);
w_blackman = blackman(N);
w_flattop = flattopwin(N);

windows = {
    w_rect
    w_hann
    w_hamming
    w_blackman
    w_flattop
};

names = {
    'Rectangular'
    'Hann'
    'Hamming'
    'Blackman'
    'Flat Top'
};

df = Fs/N;

fprintf('\nFFT bin spacing = %.3f Hz\n\n',df);

fprintf('%-15s %-15s %-15s\n',...
    'Window','ENBW (bins)','ENBW (Hz)');

fprintf('---------------------------------------------\n');

for i = 1:length(windows)

    w = windows{i};

    ENBW_bins = N*sum(w.^2)/(sum(w)^2);

    ENBW_Hz = ENBW_bins*df;

    fprintf('%-15s %-15.4f %-15.3f\n',...
        names{i},ENBW_bins,ENBW_Hz);

end