% ════════════════════════════════════════════════════════════
% Solution: Question 5 - ออกแบบ
% Process: CSTR Reactor
% Controller: Lag | Method: Root Locus
% Student ID: [Enter your ID]
% ════════════════════════════════════════════════════════════
clear; clc; close all;
% ═══ Plant Transfer Function ═══
G = tf(2.99*[-3.90 1], conv(conv([14.69 1],[5.52 1]),[2.76 1]));
fprintf('Plant: G(s) = 2.99*(-3.90*s + 1)/((14.69*s+1)*(5.52*s+1)*(2.76*s+1))\n');
fprintf('Type: NMP\n\n');
% Parameters:
fprintf('  K = 2.99 degC per L per min\n');
fprintf('  tau1 = 14.69 min\n');
fprintf('  tau2 = 5.52 min\n');
fprintf('  tau3 = 2.76 min\n');
fprintf('  zero_rhp = -3.90 min\n');
fprintf('\n');

% ═══ Controller Design ═══
% Design parameters calculated from Q1
% Kc from zeta = 0.53 (OS spec)
% T and beta from Ts <= 146.9 min and Re(sd)
Kc = 0.48;     % Overall gain (from zeta=0.53 on original RL)
beta = 3.22;   % Lag ratio (calculated as |z|/|p|)
T = 11.4;      % Time constant (calculated as 1/|z|)
C = Kc * tf([T 1], [beta*T 1]);

fprintf('═══ Controller Design (Lag) ═══\n');
fprintf('Gc(s) = Kc * (T*s + 1) / (beta*T*s + 1)\n');
fprintf('  Kc = %.2f\n', Kc);
fprintf('  beta = %.2f\n', beta);
fprintf('  T = %.2f\n\n', T);

% ═══ System Analysis ═══
L = C * G;
T_cl = feedback(L, 1); % Use T_cl for Closed-Loop TF

% Stability Margins
[Gm, Pm, Wcg, Wcp] = margin(L);
fprintf('═══ Stability Margins ═══\n');
fprintf('Gain Margin:  %.2f dB\n', 20*log10(Gm));
fprintf('Phase Margin: %.2f deg\n\n', Pm);

% Time-domain Performance
info = stepinfo(T_cl);
fprintf('═══ Time-Domain Performance ═══\n');
fprintf('Rise Time:     %.3f\n', info.RiseTime);
fprintf('Settling Time: %.3f\n', info.SettlingTime);
fprintf('Overshoot:     %.2f%%\n\n', info.Overshoot);

% ═══ Plots ═══
figure('Position', [100 100 1400 900]);

% Root Locus
subplot(2,3,1)
rlocus(L) % Plot Root Locus of the compensated system L = C*G
title('Root Locus (Compensated System L=C*G)')
grid on

% Step Response
subplot(2,3,2)
step(T_cl)
title('Closed-Loop Step Response')
grid on

% Pole-Zero Map
subplot(2,3,3)
pzmap(T_cl)
title('Pole-Zero Map (Closed-Loop)')
grid on

% Sensitivity Function
subplot(2,3,4)
S = feedback(1, L);  % Sensitivity
T_comp = feedback(L, 1);  % Complementary sensitivity (same as T_cl)
bodemag(S, T_comp)
legend('Sensitivity S', 'Complementary T', 'Location', 'best')
title('Sensitivity Analysis')
grid on

% Disturbance Rejection
subplot(2,3,5)
Gd = feedback(G, C);  % Disturbance to output
step(Gd)
title('Load Disturbance Response')
ylabel('Output deviation')
grid on

% Control Effort
subplot(2,3,6)
Gu = feedback(C, G);  % Reference to control signal
step(Gu)
title('Control Signal (u)')
ylabel('Controller output (%)')  
grid on

% ════════════════════════════════════════════════════════════
% Solution: Question 4 - Robustness Analysis
% ════════════════════════════════════════════════════════════
fprintf('═══ 4. Robustness Analysis (Manual Lag Design) ═══\n');
% --- 4.1 Test with ±20% plant uncertainty ---

K_nominal = 2.99;

% FIXED: เปลี่ยน 'T_cl_manual' เป็น 'T_cl' (จากบรรทัด 31)
T_nominal = T_cl;
% FIXED: เปลี่ยน 'info_manual' เป็น 'info' (จากบรรทัด 36)
info_nominal = info; 

% 1. สร้าง Plant +20% (High Gain)
K_high = K_nominal * 1.2;
G_high = tf(K_high*[-3.90 1], conv(conv([14.69 1],[5.52 1]),[2.76 1]));
% FIXED: เปลี่ยน 'C_manual' เป็น 'C' (จากบรรทัด 27)
L_high = C * G_high;
T_high = feedback(L_high, 1);
info_high = stepinfo(T_high);

% 2. สร้าง Plant -20% (Low Gain)
K_low = K_nominal * 0.8;
G_low = tf(K_low*[-3.90 1], conv(conv([14.69 1],[5.52 1]),[2.76 1]));
% FIXED: เปลี่ยน 'C_manual' เป็น 'C' (จากบรรทัด 27)
L_low = C * G_low;
T_low = feedback(L_low, 1);
info_low = stepinfo(T_low);

% 3. แสดงผลเปรียบเทียบ
fprintf('--- 4.1: Plant Uncertainty Test Results --- \n');
fprintf('Nominal (K=%.2f): Ts = %.2f min, OS = %.2f%%\n', ...
    K_nominal, info_nominal.SettlingTime, info_nominal.Overshoot);
fprintf('High Gain (K=%.2f): Ts = %.2f min, OS = %.2f%%\n', ...
    K_high, info_high.SettlingTime, info_high.Overshoot);
fprintf('Low Gain (K=%.2f):  Ts = %.2f min, OS = %.2f%%\n', ...
    K_low, info_low.SettlingTime, info_low.Overshoot);

% 4. พล็อตเปรียบเทียบ
figure;
step(T_nominal, T_low, T_high)
title('Robustness Test: ±20% Gain Uncertainty (Manual Lag Design)');
legend( ...
    sprintf('Nominal Plant (K=%.2f)', K_nominal), ...
    sprintf('Low Gain (K=%.2f)', K_low), ...
    sprintf('High Gain (K=%.2f)', K_high), ...
    'Location', 'best');
grid on;

fprintf('\n✓ Robustness test complete!\n');
% ═══ End of Solution ═══
fprintf('\n✓ Analysis complete!\n');