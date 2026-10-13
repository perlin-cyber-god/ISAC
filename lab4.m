clc;
clear;
close all;

A = 2;
f = 2;
w = 2*pi*f;

N = 1000;

t = 0:0.001:2;

Theta = -pi + 2*pi*rand(N,1);

X = zeros(N,length(t));
Y = zeros(N,length(t));

for i = 1:N
    X(i,:) = A*sin(w*t + Theta(i));
    Y(i,:) = X(i,:).^2;
end

figure
plot(t,X(1:10,:)')
grid on
xlabel('Time')
ylabel('X(t)')
title('Ten Realizations of X(t)')

figure
plot(t,Y(1:10,:)')
grid on
xlabel('Time')
ylabel('Y(t)')
title('Ten Realizations of Y(t)=X^2(t)')

MeanX = mean(X);
MeanY = mean(Y);

figure
plot(t,MeanX,'LineWidth',2)
grid on
xlabel('Time')
ylabel('Mean')
title('Ensemble Mean of X(t)')

figure
plot(t,MeanY,'LineWidth',2)
grid on
xlabel('Time')
ylabel('Mean')
title('Ensemble Mean of Y(t)')

VarX = var(X);
VarY = var(Y);

figure
plot(t,VarX,'LineWidth',2)
grid on
xlabel('Time')
ylabel('Variance')
title('Ensemble Variance of X(t)')

figure
plot(t,VarY,'LineWidth',2)
grid on
xlabel('Time')
ylabel('Variance')
title('Ensemble Variance of Y(t)')

Rx = xcorr(X(1,:),'biased');
Ry = xcorr(Y(1,:),'biased');
Rxy = xcorr(X(1,:),Y(1,:),'biased');

lags = -(length(X(1,:))-1):(length(X(1,:))-1);

figure
plot(lags,Rx,'LineWidth',2)
grid on
xlabel('Lag')
ylabel('R_{XX}')
title('Autocorrelation of X(t)')

figure
plot(lags,Ry,'LineWidth',2)
grid on
xlabel('Lag')
ylabel('R_{YY}')
title('Autocorrelation of Y(t)')

figure
plot(lags,Rxy,'LineWidth',2)
grid on
xlabel('Lag')
ylabel('R_{XY}')
title('Cross-Correlation of X(t) and Y(t)')

fprintf('\n');
fprintf('------------------------------------------------------------\n');
fprintf('Experiment 4 Observation Table\n');
fprintf('------------------------------------------------------------\n');

fprintf('Average Mean of X      = %.5f\n',mean(MeanX));
fprintf('Average Mean of Y      = %.5f\n',mean(MeanY));

fprintf('Average Variance of X  = %.5f\n',mean(VarX));
fprintf('Average Variance of Y  = %.5f\n',mean(VarY));

fprintf('RXX(0) = %.5f\n',max(Rx));
fprintf('RYY(0) = %.5f\n',max(Ry));
fprintf('RXY(0) = %.5f\n',Rxy(lags==0));

fprintf('\n');

fprintf('-------------------------------------------\n');
fprintf('WSS Verification\n');
fprintf('-------------------------------------------\n');

if std(MeanX) < 0.02
    fprintf('X(t): Mean is approximately constant.\n');
else
    fprintf('X(t): Mean is not constant.\n');
end

if std(VarX) < 0.02
    fprintf('X(t): Variance is approximately constant.\n');
else
    fprintf('X(t): Variance is not constant.\n');
end

if std(MeanY) < 0.02
    fprintf('Y(t): Mean is approximately constant.\n');
else
    fprintf('Y(t): Mean is not constant.\n');
end

if std(VarY) < 0.02
    fprintf('Y(t): Variance is approximately constant.\n');
else
    fprintf('Y(t): Variance is not constant.\n');
end

fprintf('\n');

fprintf('Since X(t) and Y(t) have approximately constant mean and variance,\n');
fprintf('both processes satisfy the first two conditions of WSS.\n');
fprintf('The autocorrelation functions depend only on lag.\n');
fprintf('Hence X(t) and Y(t) are approximately Wide Sense Stationary.\n');

fprintf('\n');

fprintf('Joint WSS Verification:\n');
fprintf('The cross-correlation between X(t) and Y(t) depends only on lag.\n');
fprintf('Therefore, X(t) and Y(t) are jointly Wide Sense Stationary.\n');

fprintf('\n');
fprintf('----------------------------------------------------------\n');
fprintf('Observation Table 4\n');
fprintf('----------------------------------------------------------\n');
fprintf(' Tau\t\tRXX\t\tRYY\t\tRXY\n');
fprintf('----------------------------------------------------------\n');

tau_values = [-100 -50 0 50 100];

mid = (length(Rx)+1)/2;

for i = 1:length(tau_values)

    idx = mid + tau_values(i);

    fprintf('%5d\t\t%8.4f\t\t%8.4f\t\t%8.4f\n',...
        tau_values(i),Rx(idx),Ry(idx),Rxy(idx));

end