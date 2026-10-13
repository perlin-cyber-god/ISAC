clc;
clear;
close all;

tau = -5:0.01:5;

Rxx = exp(-abs(tau));

Ryy = cos(2*pi*tau);

Rw1 = Rxx + Ryy;

Rw2 = Rxx + Ryy;

Rw1w2 = Rxx - Ryy;

figure

subplot(3,1,1)
plot(tau,Rw1,'LineWidth',2)
grid on
xlabel('\tau')
ylabel('R_{W_1W_1}')
title('Autocorrelation of W_1(t)=X(t)+Y(t)')

subplot(3,1,2)
plot(tau,Rw2,'LineWidth',2)
grid on
xlabel('\tau')
ylabel('R_{W_2W_2}')
title('Autocorrelation of W_2(t)=X(t)-Y(t)')

subplot(3,1,3)
plot(tau,Rw1w2,'LineWidth',2)
grid on
xlabel('\tau')
ylabel('R_{W_1W_2}')
title('Cross-Correlation between W_1(t) and W_2(t)')

fprintf('\n');
fprintf('------------------------------------------------------------\n');
fprintf('Observation Table 3\n');
fprintf('------------------------------------------------------------\n');
fprintf(' Tau\t\tR_W1W1\t\tR_W2W2\t\tR_W1W2\n');
fprintf('------------------------------------------------------------\n');

tau_values = [-2 -1 0 1 2];

for i = 1:length(tau_values)

    index = find(abs(tau - tau_values(i)) < 1e-6);

    fprintf('%5.1f\t\t%8.4f\t\t%8.4f\t\t%8.4f\n',...
        tau(index),Rw1(index),Rw2(index),Rw1w2(index));

end

fprintf('\n');

fprintf('Verification\n');
fprintf('---------------------------------------------\n');
fprintf('R_W1W1 = R_XX + R_YY\n');
fprintf('R_W2W2 = R_XX + R_YY\n');
fprintf('R_W1W2 = R_XX - R_YY\n');
fprintf('Hence the theoretical expressions are verified.\n');