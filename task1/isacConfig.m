function cfg = isacConfig()
% isacConfig - central configuration for the 140 GHz ISAC simulator
% Rewritten from scratch. Edit parameters here only.

%% RF / band params (reuses the same 140 GHz sub-THz assumptions
%  as bandDefs().SubTHz, but kept local so this sim doesn't depend
%  on the link-budget project's file being present)
cfg.fc_Hz   = 140e9;
c           = 299792458;
cfg.c       = c;
cfg.lambda  = c / cfg.fc_Hz;

%% OFDM waveform params (radar processing uses the
%  "reciprocal filter" / division method, so range resolution
%  is set by total bandwidth, unambiguous range by subcarrier spacing)
cfg.N_sc      = 512;         % number of active subcarriers
cfg.deltaF_Hz = 960e3;       % subcarrier spacing
cfg.N_sym     = 64;          % number of OFDM symbols (slow-time / Doppler axis)
cfg.cpFrac    = 0.25;        % cyclic prefix as fraction of useful symbol length

cfg.B_Hz = cfg.N_sc * cfg.deltaF_Hz;      % occupied bandwidth
cfg.Tu   = 1/cfg.deltaF_Hz;               % useful (IFFT) symbol duration
cfg.Ncp  = round(cfg.cpFrac * cfg.N_sc);  % CP length in samples (at N_sc-point IFFT rate)
cfg.Tcp  = cfg.Ncp / cfg.N_sc * cfg.Tu;   % CP duration
cfg.Tsym = cfg.Tu + cfg.Tcp;              % full OFDM symbol duration (= slow-time PRI)

%% Link budget params (feed into rfLinkUtils)
cfg.Ptx_dBm = 20;
cfg.Gtx_dBi = 30;
cfg.Grx_dBi = 15;
cfg.NF_dB   = 10;
cfg.T_K     = 290;

%% Bistatic geometry: TX at origin, RX offset along x-axis
cfg.tx_pos = [0, 0];
cfg.rx_pos = [50, 0];   % 50 m baseline (bistatic separation)

%% Target list: each row = [x, y, vx, vy, RCS_dBsm]
% Positive vx = moving away from TX along x; velocities in m/s
cfg.targets = [ ...
    200,  30,  -15,   2,   0;   % inbound target, ~15 m/s closing, 0 dBsm (~1 m^2)
    350, -60,   5,  -3,   5;    % receding target, larger RCS
    ];

%% Derived radar-processing limits (sanity values, computed here so
%  isacMain can print them and you can eyeball aliasing risk up front)
cfg.rangeRes_m   = c / (2*cfg.B_Hz);
cfg.rangeMax_m   = c / (2*cfg.deltaF_Hz);          % OFDM reciprocal-filter unambiguous range
cfg.velRes_mps   = cfg.lambda / (2*cfg.N_sym*cfg.Tsym);
cfg.velMax_mps   = cfg.lambda / (4*cfg.Tsym);      % +/- unambiguous velocity (PRF/2 each side)

end