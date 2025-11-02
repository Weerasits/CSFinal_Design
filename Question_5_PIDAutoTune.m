% ════════════════════════════════════════════════════════════
% Solution: Question 5 - ออกแบบ (เปรียบเทียบ Autotune)
% Process: CSTR Reactor
% Controller: PI | Method: Autotune (pidtune)
% Student ID: [Enter your ID]
% ════════════════════════════════════════════════════════════
clear; clc; close all;

% ═══ Plant Transfer Function ═══
G = tf(2.99*[-3.90 1], conv(conv([14.69 1],[5.52 1]),[2.76 1]));
fprintf('Plant: G(s) = 2.99*(-3.90*s + 1)/((14.69*s+1)*(5.52*s+1)*(2.76*s+1))\n');
fprintf('Type: NMP\n\n');

% ═══ 1. Original Manual Lag Design (for comparison) ═══
Kc_manual = 0.48;
beta_manual = 3.22;
T_manual = 11.4;
C_manual = Kc_manual * tf([T_manual 1], [beta_manual*T_manual 1]);
L_manual = C_manual * G;
T_cl_manual = feedback(L_manual, 1); % Closed-loop for Manual Lag

fprintf('═══ Manual Lag Design (Kc=0.48) ═══\n');
info_manual = stepinfo(T_cl_manual);
fprintf('Settling Time: %.3f\n', info_manual.SettlingTime);
fprintf('Overshoot:     %.2f%%\n\n', info_manual.Overshoot);

% ═══ 2. Alternative Design: pidtune (PI) ═══
fprintf('═══ Alternative Design: pidtune (PI) ═══\n');
fprintf('Running pidtune... please wait.\n');

% นี่คือคำสั่ง Autotune สำหรับ PI Controller
% FIXED: เปลี่ยนจาก 'PID' เป็น 'PI' เพื่อการเปรียบเทียบที่สมเหตุสมผลกับ Lag
C_auto = pidtune(G, 'PI');

fprintf('Auto-tuned PI Controller:\n');
disp(C_auto); % แสดงค่า Kp, Ki ที่คำนวณได้

% ═══ 3. System Analysis (for PI) ═══
L_auto = C_auto * G;
T_cl_auto = feedback(L_auto, 1); % Closed-loop for Autotune PI
S_auto = feedback(1, L_auto);        % Sensitivity
T_comp_auto = feedback(L_auto, 1); % Complementary sensitivity
Gd_auto = feedback(G, C_auto);     % Disturbance to output
Gu_auto = feedback(C_auto, G);     % Reference to control signal

% Stability Margins
[Gm_auto, Pm_auto, Wcg_auto, Wcp_auto] = margin(L_auto);
fprintf('═══ PI Autotune Stability Margins ═══\n');
fprintf('Gain Margin:  %.2f dB\n', 20*log10(Gm_auto));
fprintf('Phase Margin: %.2f deg\n\n', Pm_auto);

% Time-domain Performance
info_auto = stepinfo(T_cl_auto);
fprintf('═══ PI Autotune Time-Domain Performance ═══\n');
fprintf('Rise Time:     %.3f\n', info_auto.RiseTime);
fprintf('Settling Time: %.3f\n', info_auto.SettlingTime);
fprintf('Overshoot:     %.2f%%\n\n', info_auto.Overshoot);

% ═══ 4. Plots (for PI) ═══
figure('Position', [100 100 1400 900]);
sgtitle('Analysis of Auto-Tuned PI Controller'); % Main title

% Root Locus (PI)
subplot(2,3,1)
rlocus(L_auto)
title('Root Locus (PI Compensated L=C\_auto*G)')
grid on

% Step Response (PI)
subplot(2,3,2)
step(T_cl_auto)
title('Closed-Loop Step Response (PI)')
grid on

% Pole-Zero Map (PI)
subplot(2,3,3)
pzmap(T_cl_auto)
title('Pole-Zero Map (PI Closed-Loop)')
grid on

% Sensitivity Function (PI)
subplot(2,3,4)
bodemag(S_auto, T_comp_auto)
legend('Sensitivity S', 'Complementary T', 'Location', 'best')
title('Sensitivity Analysis (PI)')
grid on

% Disturbance Rejection (PI)
subplot(2,3,5)
step(Gd_auto)
title('Load Disturbance Response (PI)')
ylabel('Output deviation')
grid on

% Control Effort (PI)
subplot(2,3,6)
step(Gu_auto)
title('Control Signal (u) (PI)')
ylabel('Controller output (%)')  
grid on

% ═══ 5. Comparison Plot ═══
figure;
step(T_cl_manual, T_cl_auto)
legend('Manual Lag Design (Root Locus)', 'Auto-Tune (PI)')
title('Comparison of Step Responses')
grid on

fprintf('\n✓ Analysis and Autotune complete!\n');