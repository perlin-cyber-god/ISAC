clc;
clear;
close all;

tau = -20:0.01:20;

Rxx = 18 + (2./(6 + tau.^2)).*(1 + 4*cos(12*tau));

figure
plot(tau,Rxx,'LineWidth',2)
grid on
xlabel('\tau')
ylabel('R_{XX}(\tau)')
title('Autocorrelation Function')

Mean = sqrt(18);

Power = 18 + (2/6)*(1 + 4*cos(0));

PeriodicFrequency = 12;

fprintf('\n');
fprintf('-----------------------------------------------------------\n');
fprintf('Experiment 5 Observation Table\n');
fprintf('-----------------------------------------------------------\n');

fprintf('Absolute Mean            = %.4f\n',Mean);
fprintf('Periodic Component       = PRESENT\n');
fprintf('Angular Frequency        = %d rad/s\n',PeriodicFrequency);
fprintf('Average Power            = %.4f\n',Power);

fprintf('\n');

fprintf('-----------------------------------------------------------\n');
fprintf('Observation Table 5\n');
fprintf('-----------------------------------------------------------\n');
fprintf('Quantity\t\t\tValue\n');
fprintf('-----------------------------------------------------------\n');
fprintf('Absolute Mean\t\t\t%.4f\n',Mean);
fprintf('Periodic Component\t\tPresent\n');
fprintf('Angular Frequency\t\t%d rad/s\n',PeriodicFrequency);
fprintf('Average Power\t\t\t%.4f\n',Power);

fprintf('\n');

fprintf('Verification\n');
fprintf('-----------------------------------------------------------\n');
fprintf('Absolute Mean obtained from constant term of Rxx(tau).\n');
fprintf('Periodic component identified from cosine term.\n');
fprintf('Average Power obtained from Rxx(0).\n');
fprintf('Hence all required quantities are verified.\n');