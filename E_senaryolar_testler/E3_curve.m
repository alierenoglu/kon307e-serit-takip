%% E3_curve.m - Adım 27: Senaryo 3, virajlı yol + otomatik hız (Ali)
% Simülasyonu tekrar çalıştırmaz: D4_full_test.m'nin kaydettiği sonuçları (D4_full.mat) yol mesafesine göre çizer.
% Yol: 200 m düz, 50 m geçiş, 150 m viraj (R = 150 m), 50 m geçiş, 300 m düz.
% Beklenen (Python): s = 200 m'de v 19.06, s = 250 m'de 17.83 m/s; virajda a_y en fazla ~2.16 m/s^2 (s ~ 252 m);
%                    |e_y| en fazla 0.010 m (s ~ 232 m); ileri beslemesiz 0.36 m.
proje_baslat;
klasor = fileparts(mfilename('fullpath'));
load(fullfile(klasor, '..', 'D_hiz_kontrolu', 'D4_full.mat'), 'sonuc', 't');
load(fullfile(klasor, '..', 'D_hiz_kontrolu', 'yol_profili.mat'), 'yol');
f = sonuc.ff;  n = sonuc.yok;
s  = cumtrapz(t, f.v);                         % yol mesafesi [m]
sn = cumtrapz(t, n.v);
k  = interp1(yol.s, yol.kappa, min(s, yol.s(end)));
at = @(x, sq) interp1(s, x, sq);
[aym, ia] = max(abs(f.ay));  [eym, ie] = max(abs(f.ey));
fprintf('\nSenaryo 3: v(s=200 m) %.2f m/s (beklenen 19.06), v(s=250 m) %.2f (17.83), viraj içinde en az %.2f (17.33)\n', ...
        at(f.v, 200), at(f.v, 250), min(f.v(s > 250 & s < 400)));
fprintf('  yanal ivme en fazla %.2f m/s^2, s = %.0f m (beklenen 2.16, 252); a_max = %g\n', aym, s(ia), yolP.a_max);
fprintf('  |e_y| en fazla %.4f m, s = %.0f m (beklenen 0.0101, 232); ileri beslemesiz %.3f m\n', eym, s(ie), max(abs(n.ey)));
fprintf('  yolu bitirme süresi %.1f s\n', interp1(s, t, 749));
ok = at(f.v, 250) < 18.5 && aym < 1.1*yolP.a_max && eym < 0.02;
if ok, disp('PASS (virajdan önce yavaşlıyor, a_y ~ a_max, şeritte kalıyor)'), else, disp('FAIL'), end

figure('Position', [100 60 850 800]);
subplot(4,1,1); plot(s, k*1e3, 'LineWidth', 1.4); grid on; ylabel('\kappa (1/km)');
title('Scenario 3: curved road with automatic speed (plotted against distance)'); xlim([0 750]);
subplot(4,1,2); plot(s, f.v, s, f.vh, '--', 'LineWidth', 1.4); grid on; ylabel('Speed (m/s)');
legend('v', 'v_{target}', 'Location', 'southeast'); xlim([0 750]);
subplot(4,1,3); plot(s, f.ay, 'LineWidth', 1.4); grid on; hold on; yline(yolP.a_max, 'r--', 'a_{max}');
ylabel('a_y \approx v r (m/s^2)'); xlim([0 750]);
subplot(4,1,4); plot(s, f.ey, sn, n.ey, '--', 'LineWidth', 1.4); grid on; ylabel('e_y (m)');
legend('with curvature feedforward', 'without feedforward', 'Location', 'southwest');
xlabel('Distance along road s (m)'); xlim([0 750]);
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'E3_curve.png'));
