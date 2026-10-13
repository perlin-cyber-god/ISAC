clc;
clear;
close all;

N = 5000;

rho_values = [-0.9 -0.5 0 0.5 0.9];

fprintf('\n');
fprintf('---------------------------------------------------------------\n');
fprintf(' Observation Table 1\n');
fprintf('---------------------------------------------------------------\n');
fprintf('rho(set)\trho(est.)\tCloud Shape\t\tIndependent\n');
fprintf('---------------------------------------------------------------\n');

figure;

for k = 1:length(rho_values)

    rho = rho_values(k);

    Sigma = [1 rho;
             rho 1];

    X = mvnrnd([0 0],Sigma,N);

    x = X(:,1);
    y = X(:,2);

    subplot(2,3,k)

    scatter(x,y,5,'filled')

    axis equal

    grid on

    title(['\rho = ',num2str(rho)])

    R = corrcoef(x,y);

    rho_est = R(1,2);

    if abs(rho)<0.05

        shape = 'Circular';
        indep = 'YES';

    elseif rho>0

        shape = 'Positive Ellipse';
        indep = 'NO';

    else

        shape = 'Negative Ellipse';
        indep = 'NO';

    end

    fprintf('%6.1f\t\t%7.4f\t\t%-18s%s\n',...
        rho,rho_est,shape,indep);

end