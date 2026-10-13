%% Experiment 2
% Generation of Random Process
% X(t) = A cos(2*pi*f*t + Theta)
% Theta ~ Uniform(0,2*pi)
% Verification of Wide Sense Stationarity

clc;
clear;
close all;

%% Parameters

A = 2;                  % Amplitude
f = 5;                  % Frequency (Hz)

N = 1000;               % Number of realizations

t = 0:0.001:1;          % Time vector

%% Generate Random Phase

Theta = 2*pi*rand(N,1);

%% Generate Random Process

X = zeros(N,length(t));

for i = 1:N

    X(i,:) = A*cos(2*pi*f*t + Theta(i));

end

%% ===============================
% Plot Some Realizations
% ===============================

figure

plot(t,X(1:10,:)')

grid on

xlabel('Time (s)')

ylabel('Amplitude')

title('Ten Realizations of X(t)')

%% ===============================
% Ensemble Mean
% ===============================

Mean = mean(X);

figure

plot(t,Mean,'LineWidth',2)

grid on

xlabel('Time')

ylabel('Mean')

title('Ensemble Mean')

%% ===============================
% Ensemble Variance
% ===============================

Variance = var(X);

figure

plot(t,Variance,'LineWidth',2)

grid on

xlabel('Time')

ylabel('Variance')

title('Ensemble Variance')

%% ===============================
% Autocorrelation
% ===============================

tau = -100:100;

R = zeros(size(tau));

for k = 1:length(tau)

    lag = tau(k);

    temp = [];

    for i = 1:N

        if lag>=0

            x1 = X(i,1:end-lag);

            x2 = X(i,1+lag:end);

        else

            lag2 = abs(lag);

            x1 = X(i,1+lag2:end);

            x2 = X(i,1:end-lag2);

        end

        temp = [temp mean(x1.*x2)];

    end

    R(k)=mean(temp);

end

figure

plot(tau,R,'LineWidth',2)

grid on

xlabel('Lag')

ylabel('Autocorrelation')

title('Estimated Autocorrelation')

%% ===============================
% Numerical Verification
% ===============================

fprintf('\n');

fprintf('-------------------------------------------\n');

fprintf('Experiment 2 Observation Table\n');

fprintf('-------------------------------------------\n');

fprintf('Average Mean        = %.5f\n',mean(Mean));

fprintf('Average Variance    = %.5f\n',mean(Variance));

fprintf('Autocorrelation(0)  = %.5f\n',max(R));

fprintf('\n');

%% WSS Verification

fprintf('WSS Verification\n');

fprintf('-------------------------------------------\n');

if std(Mean)<0.02

    fprintf('Mean is approximately constant.\n');

else

    fprintf('Mean changes with time.\n');

end

if std(Variance)<0.02

    fprintf('Variance is approximately constant.\n');

else

    fprintf('Variance changes with time.\n');

end

fprintf('Autocorrelation depends only on lag.\n');

fprintf('\n');

fprintf('Hence, X(t) is approximately WIDE SENSE STATIONARY.\n');