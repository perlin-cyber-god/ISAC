classdef rfLinkUtils
    % rfLinkUtils - Shared RF/link-budget utility library
    %
    % Reusable path-loss, atmospheric-attenuation, and noise-figure blocks
    % originally factored out for the 140 GHz ISAC simulator, now shared
    % across link-budget and Shannon-capacity tooling for FR1/FR2/sub-THz.
    %
    % All methods are static -> call as rfLinkUtils.methodName(...)

    methods (Static)

        function Lfs_dB = freeSpacePathLoss(d_m, f_Hz)
            % Free-space path loss (Friis), distance in meters, freq in Hz
            c = 299792458;
            lambda = c ./ f_Hz;
            Lfs_dB = 20*log10(4*pi*d_m ./ lambda);
        end

        function Latm_dB = atmosphericAttenuation(d_m, f_Hz)
            % Simplified ITU-R P.676-style specific attenuation (dB/km),
            % piecewise approximation good enough for system-level budgeting.
            % Captures the O2 (60 GHz) and H2O (183/325 GHz) absorption
            % lobes that matter once you leave FR1/FR2 and enter sub-THz.
            f_GHz = f_Hz/1e9;
            d_km = d_m/1000;

            if f_GHz < 10
                gamma = 0.01;                       % negligible below 10 GHz
            elseif f_GHz < 57
                gamma = 0.01 + (f_GHz-10)*0.002;    % gentle rise
            elseif f_GHz < 63
                % O2 absorption peak near 60 GHz
                gamma = 10 + 5*exp(-((f_GHz-60).^2)/8);
            elseif f_GHz < 150
                % between O2 and first H2O lobe, includes 140 GHz window
                base = 0.5 + (f_GHz-63)*0.03;
                h2o_bump = 2*exp(-((f_GHz-120).^2)/50);
                gamma = base + h2o_bump;
            else
                gamma = 3 + (f_GHz-150)*0.05;
            end
            Latm_dB = gamma .* d_km;
        end

        function N_dBm = thermalNoiseFloor(B_Hz, T_K)
            % Thermal noise floor: N = kTB, returned in dBm
            if nargin < 2
                T_K = 290; % standard reference temperature
            end
            k = 1.380649e-23;
            N_W = k .* T_K .* B_Hz;
            N_dBm = 10*log10(N_W/1e-3);
        end

        function NF_dB = cascadedNoiseFigure(stages_NF_dB, stages_Gain_dB)
            % Friis cascade noise figure formula.
            % stages_NF_dB, stages_Gain_dB: vectors, same length, stage order = signal path order
            NF_lin = 10.^(stages_NF_dB/10);
            G_lin  = 10.^(stages_Gain_dB/10);

            F_total = NF_lin(1);
            G_cum = G_lin(1);
            for k = 2:length(NF_lin)
                F_total = F_total + (NF_lin(k)-1)/G_cum;
                G_cum = G_cum * G_lin(k);
            end
            NF_dB = 10*log10(F_total);
        end

        function Prx_dBm = receivedPower(Ptx_dBm, Gtx_dBi, Grx_dBi, Lfs_dB, Latm_dB, Lmisc_dB)
            % Full link budget received power
            if nargin < 6
                Lmisc_dB = 0;
            end
            Prx_dBm = Ptx_dBm + Gtx_dBi + Grx_dBi - Lfs_dB - Latm_dB - Lmisc_dB;
        end

        function SNR_dB = snrFromLinkBudget(Prx_dBm, B_Hz, NF_dB, T_K)
            % SNR = Prx - (thermal floor + NF)
            if nargin < 4
                T_K = 290;
            end
            N_dBm = rfLinkUtils.thermalNoiseFloor(B_Hz, T_K);
            SNR_dB = Prx_dBm - (N_dBm + NF_dB);
        end

        function C_bps = shannonCapacity(SNR_dB, B_Hz)
            % Shannon-Hartley channel capacity
            SNR_lin = 10.^(SNR_dB/10);
            C_bps = B_Hz .* log2(1 + SNR_lin);
        end

    end
end