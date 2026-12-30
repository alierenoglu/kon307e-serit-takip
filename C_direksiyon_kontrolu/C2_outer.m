%% C2_outer.m - Adım 19: dış halka PD tasarımı ve kararlılık payları (Ali)
% delta_ref = C_o(s)*(-e_L),  C_o = Kp_o + Ki_o/s + Kd_o*N_o*s/(s+N_o),  e_L = e_y + La*e_psi
% Açık çevrim: L = C_o * T_ic * P,  P: delta -> e_L (20 m/s),  T_ic: iç halka kapalı çevrimi (adım 16-17).
% Ölçüt: kazanç payı >= 6 dB, faz payı >= 45°; zaman cevabı (0.5 m kayma: aşım <= %10, yerleşme <= 2 s)
% C3_cascade_test.m ile Simulink'te (±12 V doyum dahil) kontrol edilir.

proje_baslat; A1_bicycle_ss;
klasor = fileparts(mfilename('fullpath'));
s = tf('s');

G    = tf(epsP.Kt*epsP.g, conv([epsP.L epsP.R], [epsP.Jeq epsP.Beq epsP.Ks_sa]) + [0 0 epsP.Kt^2 0]);
Cr   = ctrlS.Kp_i + ctrlS.Ki_i/s;
Cfb  = ctrlS.Kp_i + ctrlS.Ki_i/s + ctrlS.Kd_i*ctrlS.N_i*s/(s + ctrlS.N_i);
T_ic = minreal(G*Cr/(1 + G*Cfb), 1e-6);
wb   = bandwidth(T_ic);
P    = ss(A, B(:,1), [0 0 1 ctrlS.La], 0);
Co   = @(Kp, Ki, Kd) Kp + Ki/s + Kd*ctrlS.N_o*s/(s + ctrlS.N_o);

%% 1) Türev kazancının etkisi (Kp_o ve La sabit)
fprintf('\n1) La = %g m, Kp_o = %g; Kd_o değişirken (gerçek iç halkayla)\n', ctrlS.La, ctrlS.Kp_o);
fprintf('   Kd_o     faz payı   kazanç payı   kesim (rad/s)\n');
for Kd = [0 0.003 0.006 0.009]
    Ln = Co(ctrlS.Kp_o, 0, Kd)*T_ic*P;
    [~, pm, ~, wc] = margin(Ln); gm = kazanc_payi(Ln);
    fprintf('   %-6g   %6.1f°    %6.1f dB      %5.2f\n', Kd, pm, gm, wc);
end

%% 2) Seçilen tasarım: ideal ve gerçek iç halkayla
Ci = Co(ctrlS.Kp_o, ctrlS.Ki_o, ctrlS.Kd_o);
L_ideal = Ci*P;  L_real = Ci*T_ic*P;
[~, pm_i, ~, wc_i] = margin(L_ideal); gm_i = kazanc_payi(L_ideal);
[~, pm_r, ~, wc_r] = margin(L_real);  [gm_r, wg_r] = kazanc_payi(L_real);
fprintf('\n2) Seçilen: La = %g, Kp_o = %g, Ki_o = %g, Kd_o = %g, N_o = %g\n', ctrlS.La, ctrlS.Kp_o, ctrlS.Ki_o, ctrlS.Kd_o, ctrlS.N_o);
fprintf('   İdeal iç halka : faz payı %.1f°, kazanç payı %s, kesim %.2f rad/s\n', pm_i, gm_yaz(gm_i), wc_i);
fprintf('   Gerçek iç halka: faz payı %.1f°, kazanç payı %s (%.1f rad/s), kesim %.2f rad/s\n', pm_r, gm_yaz(gm_r), wg_r, wc_r);
fprintf('   İç halka bant genişliği %.2f rad/s -> sınır wb/5 = %.2f rad/s, kesim bunun altında: %s\n', ...
        wb, wb/5, ternary(wc_r <= wb/5, 'evet', 'HAYIR'));
fprintf('   Kapalı çevrim kararlı: %s\n', ternary(isstable(feedback(L_real, 1)), 'evet', 'HAYIR'));
ok = pm_r >= 45 && gm_r >= 6 && wc_r <= wb/5 && isstable(feedback(L_real, 1));
if ok, disp('   PASS (paylar). Zaman cevabı için: C3_cascade_test'), else, disp('   FAIL'), end

%% 3) Bode: ideal ve gerçek iç halkayla açık çevrim
w = logspace(-1, 2.5, 3000);
[mi, pi_] = bode(L_ideal, w); [mr, pr] = bode(L_real, w);
figure('Position', [100 100 900 560]);
subplot(2,1,1); semilogx(w, 20*log10(squeeze(mi)), w, 20*log10(squeeze(mr)), 'LineWidth', 1.5); grid on; hold on;
yline(0, 'k:'); xline(wb/5, 'r--', 'w_b/5'); ylabel('|L| (dB)'); legend('ideal inner loop', 'real inner loop', 'Location', 'southwest');
title(sprintf('Outer loop open-loop: PM %.1f° (ideal %.1f°), GM %.1f dB', pm_r, pm_i, gm_r));
subplot(2,1,2); semilogx(w, squeeze(pi_), w, squeeze(pr), 'LineWidth', 1.5); grid on; hold on;
yline(-180, 'k:'); ylabel('Phase (°)'); xlabel('\omega (rad/s)');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'C2_outer_bode.png'));
save(fullfile(klasor, 'C2_outer.mat'), 'pm_i', 'pm_r', 'gm_r', 'wc_r', 'wb');

function [gm_dB, wg] = kazanc_payi(L)
% Yukarı yönlü kazanç payı, sadece w > 0 kesişimleri (orijindeki çift integratör sayılmaz).
S = allmargin(L);
k = S.GMFrequency > 1e-3 & S.GainMargin > 1;
if any(k)
    g = S.GainMargin(k); w = S.GMFrequency(k); [gm, i] = min(g); gm_dB = 20*log10(gm); wg = w(i);
else
    gm_dB = Inf; wg = NaN;
end
end

function t = gm_yaz(g)
if isinf(g), t = 'sonsuz'; else, t = sprintf('%.1f dB', g); end
end

function c = ternary(kosul, a, b)
if kosul, c = a; else, c = b; end
end
