%% isacMain.m
% 140 GHz ISAC simulator - full rewrite
% Wires: isacConfig -> isacWaveformGen -> isacChannel -> isacRangeDoppler
% Reuses rfLinkUtils for all path-loss / atmospheric / noise blocks
% (same library backing the FR1/FR2/sub-THz link-budget comparison).

clear; clc; close all;

cfg = isacConfig();

fprintf('--- ISAC sim parameters ---\n');
fprintf('Carrier: %.1f GHz | Bandwidth: %.1f MHz | Subcarrier spacing: %.0f kHz\n', ...
    cfg.fc_Hz/1e9, cfg.B_Hz/1e6, cfg.deltaF_Hz/1e3);
fprintf('Range resolution: %.3f m | Unambiguous range: %.1f m\n', ...
    cfg.rangeRes_m, cfg.rangeMax_m);
fprintf('Velocity resolution: %.3f m/s | Unambiguous velocity: +/- %.2f m/s\n', ...
    cfg.velRes_mps, cfg.velMax_mps);

% Sanity check: warn if any target velocity would alias
maxTargetSpeed = max(sqrt(cfg.targets(:,3).^2 + cfg.targets(:,4).^2));
if maxTargetSpeed > cfg.velMax_mps
    warning(['Target speed %.1f m/s exceeds unambiguous velocity %.1f m/s ' ...
        '-> Doppler aliasing expected. Reduce Tsym or target speed.'], ...
        maxTargetSpeed, cfg.velMax_mps);
end

% Sanity check: warn if any target range exceeds unambiguous range
maxTargetRange = max(sqrt(sum((cfg.targets(:,1:2)).^2, 2)));
if maxTargetRange > cfg.rangeMax_m
    warning(['Target range %.1f m exceeds unambiguous range %.1f m ' ...
        '-> range aliasing expected. Increase deltaF or reduce range.'], ...
        maxTargetRange, cfg.rangeMax_m);
end

%% Generate waveform
[txTime, txGrid, cfg] = isacWaveformGen(cfg);

%% Propagate through bistatic channel
rxTime = isacChannel(txTime, cfg);

%% Range-Doppler processing (reciprocal filter)
[rangeAxis, velAxis, RDmap_dB] = isacRangeDoppler(rxTime, txGrid, cfg);

%% Plot
figure('Name','ISAC Range-Doppler Map','Position',[100 100 900 650]);
imagesc(velAxis, rangeAxis, RDmap_dB);
axis xy;
xlabel('Velocity (m/s)');
ylabel('Range (m)');
title('ISAC Range-Doppler Map (140 GHz, bistatic)');
colorbar; colormap('turbo');
clim([max(RDmap_dB(:))-50, max(RDmap_dB(:))]);   % 50 dB dynamic range window

hold on;
for t = 1:size(cfg.targets,1)
    x  = cfg.targets(t,1); y  = cfg.targets(t,2);
    vx = cfg.targets(t,3); vy = cfg.targets(t,4);
    Rt = norm([x,y] - cfg.tx_pos);
    Rr = norm([x,y] - cfg.rx_pos);
    trueRange = (Rt+Rr)/2;   % bistatic "ellipse range" approx for annotation
    v_tgt = [vx,vy];
    dRt_dt = dot(([x,y]-cfg.tx_pos)/Rt, v_tgt);
    dRr_dt = dot(([x,y]-cfg.rx_pos)/Rr, v_tgt);
    fd = -(1/cfg.lambda)*(dRt_dt+dRr_dt);
    trueVel = fd * cfg.lambda / 2;  % equivalent monostatic-style velocity for the label
    plot(trueVel, trueRange, 'w+', 'MarkerSize', 14, 'LineWidth', 2);
    text(trueVel, trueRange, sprintf('  T%d (expected)', t), 'Color','w');
end
hold off;

outFile = fullfile(pwd, 'isac_range_doppler.png');
saveas(gcf, outFile);
fprintf('\nSaved figure to %s\n', outFile);