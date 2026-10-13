clear;
clc;
close all;

fs = 5000;
t = 0:1/fs:0.3;

f1 = 10;
f2 = 100;

% Original signal
x10 = sin(2*pi*f1*t);
x100 = sin(2*pi*f2*t);

x = x10 + x100;

% Hilbert transform
h10 = imag(hilbert(x10));
h100 = imag(hilbert(x100));

xh = h10 + h100;

% Equivalent delays for 90 degrees
T10 = 1/(4*f1);
T100 = 1/(4*f2);

% Delayed versions
x10_delay = sin(2*pi*f1*(t-T10));
x100_delay = sin(2*pi*f2*(t-T100));

% Try a single delay of 2.5 ms on the COMPLETE signal
T = 0.0025;
x_single_delay = sin(2*pi*f1*(t-T)) + ...
                 sin(2*pi*f2*(t-T));

figure;

subplot(3,1,1)
plot(t,x,'LineWidth',1.5)
hold on
plot(t,xh,'--','LineWidth',1.5)
xlim([0 0.2])
grid on
title('Original Signal vs Hilbert Transform')
xlabel('Time (s)')
ylabel('Amplitude')
legend('Original','Hilbert')

subplot(3,1,2)
plot(t,x10,'LineWidth',1.2)
hold on
plot(t,h10,'--','LineWidth',1.5)
plot(t,x10_delay,':','LineWidth',1.5)
xlim([0 0.2])
grid on
title('10 Hz: Hilbert vs Equivalent 25 ms Delay')
xlabel('Time (s)')
ylabel('Amplitude')
legend('Original','Hilbert','25 ms Delay')

subplot(3,1,3)
plot(t,x100,'LineWidth',1.2)
hold on
plot(t,h100,'--','LineWidth',1.5)
plot(t,x100_delay,':','LineWidth',1.5)
xlim([0 0.05])
grid on
title('100 Hz: Hilbert vs Equivalent 2.5 ms Delay')
xlabel('Time (s)')
ylabel('Amplitude')
legend('Original','Hilbert','2.5 ms Delay')