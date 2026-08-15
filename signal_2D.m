clc;
clear;
close all;

%% Input bits
bits = [0 0  0 1  1 0  1 1];

%% Group into pairs
bit_pairs = reshape(bits, 2, []).';

disp("Bit pairs:");
disp(bit_pairs);

%% QPSK mapping

symbols = zeros(size(bit_pairs,1),1);

for k = 1:size(bit_pairs,1)

    b1 = bit_pairs(k,1);
    b2 = bit_pairs(k,2);

    if b1 == 0 && b2 == 0
        symbols(k) = (1 + 1j)/sqrt(2);

    elseif b1 == 0 && b2 == 1
        symbols(k) = (-1 + 1j)/sqrt(2);

    elseif b1 == 1 && b2 == 1
        symbols(k) = (-1 - 1j)/sqrt(2);

    elseif b1 == 1 && b2 == 0
        symbols(k) = (1 - 1j)/sqrt(2);
    end

end

disp("QPSK symbols:");
disp(symbols);
figure;

plot(real(symbols), imag(symbols), 'o', ...
    'MarkerSize', 10, ...
    'LineWidth', 2);

grid on;
axis equal;

xlabel('In-phase (I)');
ylabel('Quadrature (Q)');
title('QPSK Constellation');

xlim([-1.5 1.5]);
ylim([-1.5 1.5]);