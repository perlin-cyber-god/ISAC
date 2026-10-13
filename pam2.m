%% ============================================================
% 4. WHY SAMPLE-AND-HOLD IS IMPORTANT
% ============================================================

% SAME PAM VALUE in both cases:
%
% PAM = 2.5 V
%
% CASE 1:
% Message is FALLING through 2.5 V
%
% CASE 2:
% Message is RISING through 2.5 V
%
% We compare the RAW message against the same sawtooth.
%
% We also show where the HELD PAM = 2.5 V would trigger.
%
% This clearly demonstrates:
%
% FALLING MESSAGE  -> EARLY crossing
% RISING MESSAGE   -> LATE crossing


%% ============================================================
% PARAMETERS
% ============================================================

fm_demo = 2;
fc_demo = 10;

Tcarrier = 1/fc_demo;


%% ============================================================
% CASE 1: MESSAGE FALLING THROUGH 2.5 V
% ============================================================

t0_fall = 0.25;

t_fall = t0_fall:1/fs:t0_fall+Tcarrier;

Vm_fall = 2.5 + 2*sin(2*pi*fm_demo*t_fall);

% Sawtooth starts at 0 V
Vsaw_fall = 5*(t_fall-t0_fall)/Tcarrier;

% Stationary PAM reference
PAM_fall = 2.5*ones(size(t_fall));


% Find RAW message crossing
difference_fall = Vm_fall - Vsaw_fall;

idx_fall = find( ...
    difference_fall(1:end-1).* ...
    difference_fall(2:end) <= 0, 1);


t_raw_fall = t_fall(idx_fall+1);
v_raw_fall = Vm_fall(idx_fall+1);


% Ideal PAM crossing
t_ideal_fall = t0_fall + ...
               (2.5/5)*Tcarrier;


%% ============================================================
% CASE 2: MESSAGE RISING THROUGH 2.5 V
% ============================================================

t0_rise = 0.50;

t_rise = t0_rise:1/fs:t0_rise+Tcarrier;

Vm_rise = 2.5 + 2*sin(2*pi*fm_demo*t_rise);

% Sawtooth starts at 0 V
Vsaw_rise = 5*(t_rise-t0_rise)/Tcarrier;

% Stationary PAM reference
PAM_rise = 2.5*ones(size(t_rise));


% Find RAW message crossing
difference_rise = Vm_rise - Vsaw_rise;

idx_rise = find( ...
    difference_rise(1:end-1).* ...
    difference_rise(2:end) <= 0, 1);


t_raw_rise = t_rise(idx_rise+1);
v_raw_rise = Vm_rise(idx_rise+1);


% Ideal PAM crossing
t_ideal_rise = t0_rise + ...
               (2.5/5)*Tcarrier;


%% ============================================================
% DISPLAY TRIGGER TIMES
% ============================================================

fprintf('\n============================================\n');
fprintf('TRIGGER COMPARISON\n');
fprintf('============================================\n');

fprintf('\nCASE 1: Message FALLING\n');
fprintf('Raw message trigger : %.5f s\n', t_raw_fall);
fprintf('Ideal PAM trigger   : %.5f s\n', t_ideal_fall);

fprintf('\nCASE 2: Message RISING\n');
fprintf('Raw message trigger : %.5f s\n', t_raw_rise);
fprintf('Ideal PAM trigger   : %.5f s\n', t_ideal_rise);

fprintf('\n============================================\n');


%% ============================================================
% PLOT
% ============================================================

figure('Position',[100 100 1300 800]);


%% ============================================================
% CASE 1 — FALLING
% ============================================================

subplot(2,1,1);

plot(t_fall,Vm_fall,'LineWidth',2);
hold on;

plot(t_fall,Vsaw_fall,'LineWidth',2);

plot(t_fall,PAM_fall,'--','LineWidth',1.5);


% RAW trigger
plot(t_raw_fall,v_raw_fall,...
     'ko',...
     'MarkerSize',10,...
     'MarkerFaceColor','k');


% IDEAL PAM trigger
plot(t_ideal_fall,2.5,...
     'ks',...
     'MarkerSize',10);


% Vertical lines
xline(t_raw_fall,'--');
xline(t_ideal_fall,'--');


% Labels
text(t_raw_fall,...
     v_raw_fall+0.35,...
     'RAW TRIGGER (EARLY)',...
     'FontWeight','bold');

text(t_ideal_fall,...
     2.5+0.35,...
     'PAM TRIGGER',...
     'FontWeight','bold');


grid on;

xlabel('Time (s)');
ylabel('Voltage (V)');

title('CASE 1: Message FALLING through 2.5 V');

legend('Message',...
       'Sawtooth',...
       'Held PAM = 2.5 V',...
       'Raw Trigger',...
       'Ideal PAM Trigger',...
       'Location','best');

ylim([0 5]);

xlim([t0_fall t0_fall+Tcarrier]);


%% ============================================================
% CASE 2 — RISING
% ============================================================

subplot(2,1,2);

plot(t_rise,Vm_rise,'LineWidth',2);
hold on;

plot(t_rise,Vsaw_rise,'LineWidth',2);

plot(t_rise,PAM_rise,'--','LineWidth',1.5);


% RAW trigger
plot(t_raw_rise,v_raw_rise,...
     'ko',...
     'MarkerSize',10,...
     'MarkerFaceColor','k');


% IDEAL PAM trigger
plot(t_ideal_rise,2.5,...
     'ks',...
     'MarkerSize',10);


% Vertical lines
xline(t_raw_rise,'--');
xline(t_ideal_rise,'--');


% Labels
text(t_raw_rise,...
     v_raw_rise+0.35,...
     'RAW TRIGGER (LATE)',...
     'FontWeight','bold');

text(t_ideal_rise,...
     2.5+0.35,...
     'PAM TRIGGER',...
     'FontWeight','bold');


grid on;

xlabel('Time (s)');
ylabel('Voltage (V)');

title('CASE 2: Message RISING through 2.5 V');

legend('Message',...
       'Sawtooth',...
       'Held PAM = 2.5 V',...
       'Raw Trigger',...
       'Ideal PAM Trigger',...
       'Location','best');

ylim([0 5]);

xlim([t0_rise t0_rise+Tcarrier]);