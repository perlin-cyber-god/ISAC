%% linkBudgetShannonCompare.m
% Link-budget calculator + Shannon capacity plotter for FR1, FR2, sub-THz
% Uses shared rfLinkUtils (path loss / atmospheric loss / noise) so this
% stays consistent with the 140 GHz ISAC simulator's physics.

clear; clc; close all;
bands = bandDefs();
bandNames = fieldnames(bands);

d_m = logspace(0, 3, 200);   % 1 m to 1 km, log-spaced

results = struct();

for i = 1:numel(bandNames)
    bn = bandNames{i};
    b = bands.(bn);

    Lfs  = rfLinkUtils.freeSpacePathLoss(d_m, b.f_Hz);
    Latm = rfLinkUtils.atmosphericAttenuation(d_m, b.f_Hz);

    Prx  = rfLinkUtils.receivedPower(b.Ptx_dBm, b.Gtx_dBi, b.Grx_dBi, Lfs, Latm);
    SNR  = rfLinkUtils.snrFromLinkBudget(Prx, b.B_Hz, b.NF_dB);
    Cap  = rfLinkUtils.shannonCapacity(SNR, b.B_Hz);

    results.(bn).d_m  = d_m;
    results.(bn).Lfs  = Lfs;
    results.(bn).Latm = Latm;
    results.(bn).Prx  = Prx;
    results.(bn).SNR  = SNR;
    results.(bn).Cap_Gbps = Cap/1e9;
    results.(bn).name = b.name;
end

%% Console summary at a reference distance (10 m and 100 m)
refDistances = [10, 100];
fprintf('%-25s %10s %12s %10s %12s\n', 'Band', 'Dist(m)', 'Prx(dBm)', 'SNR(dB)', 'Cap(Gbps)');
for i = 1:numel(bandNames)
    bn = bandNames{i};
    r = results.(bn);
    for dref = refDistances
        idx = find(r.d_m >= dref, 1, 'first');
        fprintf('%-25s %10.0f %12.2f %10.2f %12.3f\n', ...
            r.name, r.d_m(idx), r.Prx(idx), r.SNR(idx), r.Cap_Gbps(idx));
    end
end

%% Plot 1: Received Power vs Distance
figure('Name','Link Budget Comparison','Position',[100 100 1100 800]);

subplot(2,2,1);
hold on;
for i = 1:numel(bandNames)
    r = results.(bandNames{i});
    semilogx(r.d_m, r.Prx, 'LineWidth', 2, 'DisplayName', r.name);
end
xlabel('Distance (m)'); ylabel('Received Power (dBm)');
title('Received Power vs Distance');
legend('Location','southwest'); grid on;

subplot(2,2,2);
hold on;
for i = 1:numel(bandNames)
    r = results.(bandNames{i});
    semilogx(r.d_m, r.SNR, 'LineWidth', 2, 'DisplayName', r.name);
end
xlabel('Distance (m)'); ylabel('SNR (dB)');
title('SNR vs Distance');
legend('Location','southwest'); grid on;

subplot(2,2,3);
hold on;
for i = 1:numel(bandNames)
    r = results.(bandNames{i});
    semilogx(r.d_m, r.Cap_Gbps, 'LineWidth', 2, 'DisplayName', r.name);
end
xlabel('Distance (m)'); ylabel('Shannon Capacity (Gbps)');
title('Shannon Capacity vs Distance');
legend('Location','northeast'); grid on;

subplot(2,2,4);
hold on;
for i = 1:numel(bandNames)
    r = results.(bandNames{i});
    semilogx(r.d_m, r.Lfs + r.Latm, 'LineWidth', 2, 'DisplayName', r.name);
end
xlabel('Distance (m)'); ylabel('Total Path Loss (dB)');
title('Free-space + Atmospheric Loss vs Distance');
legend('Location','northwest'); grid on;

sgtitle('FR1 vs FR2 vs Sub-THz (140 GHz) Link Budget Comparison');

saveas(gcf, '/mnt/user-data/outputs/link_budget_comparison.png');

fprintf('\nSaved figure to link_budget_comparison.png\n');