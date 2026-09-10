%% infra_vs_adhoc_sim.m
% Simulates the core structural difference between infrastructure-based
% and ad hoc wireless networks using plain graph theory (no toolbox
% beyond base MATLAB required).
%
% Demonstrates: what happens to network connectivity when a critical
% node is removed, in a star (infrastructure) topology vs a mesh
% (ad hoc) topology.

clear; clc; close all;
rng(1); % reproducible layout

%% --- Parameters ---
N          = 15;      % number of peer nodes (not counting the BS)
areaSize   = 100;      % simulation area, arbitrary units
commRange  = 32;       % radio range, same units as areaSize

%% --- Node positions ---
% Peer nodes scattered randomly
peerPos = areaSize * rand(N, 2);
% Base station sits roughly in the center (typical real deployment)
bsPos = [areaSize/2, areaSize/2];

allPos_infra = [bsPos; peerPos];      % node 1 = BS, nodes 2..N+1 = peers
allPos_adhoc = peerPos;               % no special hub node

%% --- Build INFRASTRUCTURE graph (star) ---
% Every peer connects ONLY to the base station, never to each other,
% regardless of whether they happen to be in range of one another.
% This mirrors NMT: base stations don't talk to each other directly,
% everything routes through the MTX.
nInfra = N + 1;
A_infra = zeros(nInfra);
for i = 2:nInfra
    d = norm(allPos_infra(i,:) - allPos_infra(1,:));
    if d <= commRange
        A_infra(1,i) = 1;
        A_infra(i,1) = 1;
    end
end
G_infra = graph(A_infra);

%% --- Build AD HOC graph (mesh) ---
% Any two peers within range of each other get a direct link.
% No special node — every device is the same type.
A_adhoc = zeros(N);
for i = 1:N
    for j = i+1:N
        d = norm(allPos_adhoc(i,:) - allPos_adhoc(j,:));
        if d <= commRange
            A_adhoc(i,j) = 1;
            A_adhoc(j,i) = 1;
        end
    end
end
G_adhoc = graph(A_adhoc);

%% --- Visualize BEFORE node removal ---
figure('Name','Before node failure','Position',[100 100 1000 450]);

subplot(1,2,1);
plot(G_infra, 'XData', allPos_infra(:,1), 'YData', allPos_infra(:,2), ...
     'NodeColor', [0.2 0.4 0.8], 'MarkerSize', 6, 'LineWidth', 1);
highlight(plot(G_infra, 'XData', allPos_infra(:,1), 'YData', allPos_infra(:,2)), ...
     1, 'NodeColor', 'r', 'MarkerSize', 10);
title(sprintf('Infrastructure (star) — %d components', numConnComp(G_infra)));
axis equal; grid on;

subplot(1,2,2);
plot(G_adhoc, 'XData', allPos_adhoc(:,1), 'YData', allPos_adhoc(:,2), ...
     'NodeColor', [0.1 0.6 0.5], 'MarkerSize', 6, 'LineWidth', 1);
title(sprintf('Ad hoc (mesh) — %d components', numConnComp(G_adhoc)));
axis equal; grid on;

sgtitle('Network connectivity before any node fails');

%% --- Simulate node failure ---
% Infrastructure: kill the base station (node 1) — the single point of
% failure, exactly like an MTX outage in NMT.
G_infra_failed = rmnode(G_infra, 1);
pos_infra_failed = allPos_infra(2:end,:); % positions of remaining peers

% Ad hoc: kill a RANDOM peer — no node is structurally special.
killIdx = randi(N);
G_adhoc_failed = rmnode(G_adhoc, killIdx);
keepIdx = setdiff(1:N, killIdx);
pos_adhoc_failed = allPos_adhoc(keepIdx,:);

%% --- Visualize AFTER node removal ---
figure('Name','After node failure','Position',[100 600 1000 450]);

subplot(1,2,1);
plot(G_infra_failed, 'XData', pos_infra_failed(:,1), 'YData', pos_infra_failed(:,2), ...
     'NodeColor', [0.2 0.4 0.8], 'MarkerSize', 6, 'LineWidth', 1);
title(sprintf('Infrastructure after BS fails — %d isolated components', ...
      numConnComp(G_infra_failed)));
axis equal; grid on;

subplot(1,2,2);
plot(G_adhoc_failed, 'XData', pos_adhoc_failed(:,1), 'YData', pos_adhoc_failed(:,2), ...
     'NodeColor', [0.1 0.6 0.5], 'MarkerSize', 6, 'LineWidth', 1);
title(sprintf('Ad hoc after 1 peer fails — %d components', ...
      numConnComp(G_adhoc_failed)));
axis equal; grid on;

sgtitle('Network connectivity AFTER removing one node');

%% --- Print the punchline numerically ---
fprintf('\n--- RESULT ---\n');
fprintf('Infrastructure: removing the BS -> every single peer becomes isolated.\n');
fprintf('  Connected components before: %d, after: %d (of %d peer nodes)\n', ...
    numConnComp(G_infra), numConnComp(G_infra_failed), N);
fprintf('Ad hoc: removing one random peer -> network mostly still connected.\n');
fprintf('  Connected components before: %d, after: %d (of %d peer nodes)\n', ...
    numConnComp(G_adhoc), numConnComp(G_adhoc_failed), N-1);

%% --- Helper function ---
function n = numConnComp(G)
    bins = conncomp(G);
    n = numel(unique(bins));
end