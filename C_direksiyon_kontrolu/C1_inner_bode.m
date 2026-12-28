%% C1_inner_bode.m - Adım 17: iç halka kapalı çevrim Bode'u, bant genişliği, kararlılık payları (Ali)
% Kazançlar ctrl_steer_prm.m'den (adım 16). 2DOF PID: referans yolu Kp + Ki/s, ölçüm yolu Kp + Ki/s + Kd N s/(s+N).
%   Kapalı çevrim  T(s) = delta/delta_ref = G (Kp + Ki/s) / (1 + G C_fb)
%   Açık çevrim   L(s) = G C_fb  (kazanç ve faz payı buradan)
% Bant genişliği (|T| = -3 dB) dış halka tasarımında kullanılır: dış halka en az 5 kat yavaş olmalı.

proje_baslat;
klasor = fileparts(mfilename('fullpath'));
s = tf('s');

G   = tf(epsP.Kt*epsP.g, conv([epsP.L epsP.R], [epsP.Jeq epsP.Beq epsP.Ks_sa]) + [0 0 epsP.Kt^2 0]);
Cr  = ctrlS.Kp_i + ctrlS.Ki_i/s;
Cfb = ctrlS.Kp_i + ctrlS.Ki_i/s + ctrlS.Kd_i*ctrlS.N_i*s/(s + ctrlS.N_i);
T   = minreal(G*Cr/(1 + G*Cfb), 1e-6);
L   = G*Cfb;

wb = bandwidth(T);
[Gm, Pm, Wcg, Wcp] = margin(L);
fprintf('\nİç halka (Kp = %g, Ki = %g, Kd = %g, N = %g)\n', ctrlS.Kp_i, ctrlS.Ki_i, ctrlS.Kd_i, ctrlS.N_i);
fprintf('  Kapalı çevrim bant genişliği: %.2f rad/s (%.2f Hz)\n', wb, wb/(2*pi));
fprintf('  Rezonans tepesi: %.3f dB (0 dB ya da altı: tepe yok)\n', 20*log10(getPeakGain(T)));
fprintf('  Kazanç payı: %.2f dB (%.1f rad/s''de), faz payı: %.2f° (%.2f rad/s''de)\n', 20*log10(Gm), Wcg, Pm, Wcp);
fprintf('  -> Dış halkanın bant genişliği en fazla wb/5 = %.2f rad/s olmalı (iç halka ideal sayılabilsin)\n', wb/5);
ok = isfinite(wb) && Pm >= 45 && 20*log10(Gm) >= 6;
if ok, disp('  PASS'), else, disp('  FAIL'), end

w = logspace(-1, 3, 2000);
[mT, pT] = bode(T, w); mT = 20*log10(squeeze(mT)); pT = squeeze(pT);
[mL, pL] = bode(L, w); mL = 20*log10(squeeze(mL)); pL = squeeze(pL);

figure('Position', [100 100 1000 560]);
subplot(2,2,1); semilogx(w, mT, 'LineWidth', 1.5); grid on; hold on;
yline(-3, 'r--'); xline(wb, 'r--'); ylabel('|T| (dB)'); ylim([-40 5]);
title(sprintf('Kapalı çevrim \\delta/\\delta_{ref}, bant genişliği %.1f rad/s', wb));
subplot(2,2,3); semilogx(w, pT, 'LineWidth', 1.5); grid on; ylabel('Faz (°)'); xlabel('\omega (rad/s)');
subplot(2,2,2); semilogx(w, mL, 'LineWidth', 1.5); grid on; hold on;
yline(0, 'k:'); xline(Wcp, 'r--'); ylabel('|L| (dB)');
title(sprintf('Açık çevrim L = G C_{fb}: GM %.1f dB, PM %.1f°', 20*log10(Gm), Pm));
subplot(2,2,4); semilogx(w, pL, 'LineWidth', 1.5); grid on; hold on;
yline(-180, 'k:'); xline(Wcg, 'r--'); ylabel('Faz (°)'); xlabel('\omega (rad/s)');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'C1_inner_bode.png'));
save(fullfile(klasor, 'C1_inner_bode.mat'), 'T', 'L', 'wb', 'Gm', 'Pm', 'Wcg', 'Wcp');
