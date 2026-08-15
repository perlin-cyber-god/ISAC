N = 8;

X = [
    -0.7071 + 0.7071j
    -0.7071 + 0.7071j
     0.7071 + 0.7071j
     0.7071 + 0.7071j
     0.7071 - 0.7071j
     0
     0
     0
];

x = ifft(X);

disp("Real part of x:");
disp(real(x).');

disp("Imaginary part of x:");
disp(imag(x).');

disp("Check x[0]:");
disp(sum(X)/8);

figure;

subplot(2,1,1);
stem(0:N-1,real(x),'filled');
grid on;
xlabel('Sample n');
ylabel('I[n]');
title('In-Phase Component');

subplot(2,1,2);
stem(0:N-1,imag(x),'filled');
grid on;
xlabel('Sample n');
ylabel('Q[n]');
title('Quadrature Component');