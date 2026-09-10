function bands = bandDefs()
% bandDefs - central config for FR1 / FR2 / sub-THz comparison
% Edit here, not inside the plotting/calculator scripts.

bands = struct();

% ---- FR1 (sub-6 GHz), e.g. n78 band ----
bands.FR1.name    = 'FR1 (sub-6 GHz)';
bands.FR1.f_Hz    = 3.5e9;
bands.FR1.B_Hz    = 100e6;      % 100 MHz NR channel
bands.FR1.Ptx_dBm = 46;         % typical macro BS EIRP-ish Tx power
bands.FR1.Gtx_dBi = 18;
bands.FR1.Grx_dBi = 0;          % omni UE
bands.FR1.NF_dB   = 7;

% ---- FR2 (mmWave), e.g. n257/n258 ~28 GHz ----
bands.FR2.name    = 'FR2 (mmWave, 28 GHz)';
bands.FR2.f_Hz    = 28e9;
bands.FR2.B_Hz    = 400e6;
bands.FR2.Ptx_dBm = 23;         % lower Tx power, phased-array gain instead
bands.FR2.Gtx_dBi = 24;         % beamforming array gain
bands.FR2.Grx_dBi = 8;
bands.FR2.NF_dB   = 8;

% ---- Sub-THz, 140 GHz (your ISAC sim band) ----
bands.SubTHz.name    = 'Sub-THz (140 GHz, ISAC)';
bands.SubTHz.f_Hz    = 140e9;
bands.SubTHz.B_Hz    = 2e9;     % wide channel typical of sub-THz proposals
bands.SubTHz.Ptx_dBm = 20;
bands.SubTHz.Gtx_dBi = 30;      % large array, high directivity to overcome path loss
bands.SubTHz.Grx_dBi = 15;
bands.SubTHz.NF_dB   = 10;      % higher NF typical of sub-THz front ends

end