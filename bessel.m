% 1. Setup Modulation Index (Beta) and Order (n)
beta_vals = 0:0.1:10;
m_max = 25; % Approximating infinity

% Initialize arrays to hold our custom calculations
J0_custom = zeros(size(beta_vals));
J1_custom = zeros(size(beta_vals));
J2_custom = zeros(size(beta_vals));

% 2. Calculate the Infinite Series from Scratch
for i = 1:length(beta_vals)
    beta = beta_vals(i);

    % Summation loop for J0, J1, and J2
    for m = 0:m_max
        % Factorials using MATLAB's gamma function: n! = gamma(n+1)
        term0 = ((-1)^m) / (factorial(m) * factorial(m + 0)) * (beta/2)^(2*m + 0);
        term1 = ((-1)^m) / (factorial(m) * factorial(m + 1)) * (beta/2)^(2*m + 1);
        term2 = ((-1)^m) / (factorial(m) * factorial(m + 2)) * (beta/2)^(2*m + 2);

        J0_custom(i) = J0_custom(i) + term0;
        J1_custom(i) = J1_custom(i) + term1;
        J2_custom(i) = J2_custom(i) + term2;
    end
end

% 3. Plotting the Custom Calculation (Dark Mode)
figure('Color', 'k', 'Position', [200, 200, 800, 500]);
set(gca, 'Color', 'k', 'XColor', 'w', 'YColor', 'w', 'GridColor', [0.3 0.3 0.3]);

plot(beta_vals, J0_custom, 'Color', [0 1 1], 'LineWidth', 2.5); hold on;
plot(beta_vals, J1_custom, 'Color', [1 0.6 0], 'LineWidth', 2.5);
plot(beta_vals, J2_custom, 'Color', [0 1 0], 'LineWidth', 2.5);

yline(0, '--', 'Color', [0.5 0.5 0.5]);
title('Bessel Functions Calculated from Scratch (Infinite Series)', 'Color', 'w');
xlabel('Modulation Index (\beta)', 'Color', 'w');
ylabel('Amplitude', 'Color', 'w');
legend({'J_0 (Carrier)', 'J_1 (1st Sideband)', 'J_2 (2nd Sideband)'}, 'TextColor', 'w', 'Color', 'k');
grid on;