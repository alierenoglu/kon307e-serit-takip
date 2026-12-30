%% E7_ST.m - Adım 31: dış halka duyarlılık S ve tümler duyarlılık T (Ali)
% L = C_o * T_ic * P (19. adımdaki PD + gerçek iç halka + araç, e_L çıkışı), S = 1/(1+L), T = L/(1+L).
% S: bozucunun (yan rüzgar, yol eğimi gibi) çıkışa ne kadar geçtiği. T: ölçüm gürültüsünün çıkışa ne kadar geçtiği.
% Beklenen (Python): ||S||inf = 1.49 (3.46 dB, 12.1 rad/s), ||T||inf = 1.24 (1.89 dB, 2.2 rad/s), T'nin bant genişliği 11.2 rad/s,
%                    S(0.1 rad/s) = -57 dB, S(1 rad/s) = -17.4 dB, T(50 rad/s) = -32 dB.
proje_baslat; A1_bicycle_ss;
klasor = fileparts(mfilename('fullpath'));
s = tf('s');
G    = tf(epsP.Kt*epsP.g, conv([epsP.L epsP.R], [epsP.Jeq epsP.Beq epsP.Ks_sa]) + [0 0 epsP.Kt^2 0]);
T_ic = minreal(G*(ctrlS.Kp_i + ctrlS.Ki_i/s)/(1 + G*(ctrlS.Kp_i + ctrlS.Ki_i/s + ctrlS.Kd_i*ctrlS.N_i*s/(s+ctrlS.N_i))), 1e-6);
Co   = ctrlS.Kp_o + ctrlS.Ki_o/s + ctrlS.Kd_o*ctrlS.N_o*s/(s + ctrlS.N_o);
P    = ss(A, B(:,1), [0 0 1 ctrlS.La], 0);
L    = Co*T_ic*P;
S    = feedback(1, L);   T = feedback(L, 1);

[Smax, wS] = getPeakGain(S);  [Tmax, wT] = getPeakGain(T);
wbT = bandwidth(T);
fprintf('\n||S||inf = %.2f (%.2f dB, %.1f rad/s)   ||T||inf = %.2f (%.2f dB, %.1f rad/s)   T bant genişliği %.1f rad/s\n', ...
        Smax, 20*log10(Smax), wS, Tmax, 20*log10(Tmax), wT, wbT);
for wq = [0.1 1 10 50]
    fprintf('  w = %5.1f rad/s:  |S| = %6.1f dB   |T| = %6.1f dB\n', wq, 20*log10(abs(evalfr(S, 1j*wq))), 20*log10(abs(evalfr(T, 1j*wq))));
end
fprintf('Yorum: düşük frekansta |S| 40 dB/dekad eğimle çok küçük (çift integratör) -> yavaş bozucular (rüzgar, eğim) bastırılır;\n');
fprintf('       yüksek frekansta |T| küçük -> hızlı ölçüm gürültüsü direksiyona az geçer. ||S||inf < 2 (6 dB) -> iyi dayanıklılık.\n');
ok = Smax < 2;
if ok, disp('PASS (||S||inf < 2)'), else, disp('FAIL'), end

w = logspace(-2, 3, 2000);
mS = 20*log10(squeeze(abs(freqresp(S, w))));  mT = 20*log10(squeeze(abs(freqresp(T, w))));
figure('Position', [100 100 850 450]);
semilogx(w, mS, w, mT, 'LineWidth', 1.6); grid on; hold on; yline(0, 'k:');
plot(wS, 20*log10(Smax), 'o', 'Color', [0 0.45 0.74]); plot(wT, 20*log10(Tmax), 'o', 'Color', [0.85 0.33 0.1]);
ylim([-80 10]); xlabel('\omega (rad/s)'); ylabel('Magnitude (dB)');
legend('S (sensitivity)', 'T (complementary sensitivity)', 'Location', 'southwest');
title(sprintf('Outer loop: ||S||_\\infty = %.2f (%.1f dB), ||T||_\\infty = %.2f (%.1f dB)', Smax, 20*log10(Smax), Tmax, 20*log10(Tmax)));
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'E7_ST.png'));
save(fullfile(klasor, 'E7_ST.mat'), 'S', 'T', 'L', 'Smax', 'Tmax', 'wS', 'wT', 'wbT');
