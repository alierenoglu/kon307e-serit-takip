%% D4_full_test.m - Adım 24: tam senaryo (yol 750 m, R = 150 m viraj), ileri beslemeli ve beslemesiz (Ali)
% Beklenen değerler Python ön hesabından (Simscape EPS ve çekiş motoru yerine aynı denklemler).
klasor = fileparts(mfilename('fullpath'));
sonuc = struct();
for ff_acik = [1 0]
    out = sim('D4_full');
    sk = struct();                                     % bu koşunun sonuçları
    t = (0:0.01:36)';
    g = @(x, k) interp1(tek(x), veri(x, k), t);
    sk.v = g(out.Vx_out, 1);  sk.vh = g(out.v_hedef, 1);  sk.ey = g(out.x_out, 3);  sk.rr = g(out.x_out, 2);
    sk.d = rad2deg(g(out.delta_out, 1));  sk.V = g(out.V_eps, 1);  sk.i = g(out.i_drv, 1);  sk.u = g(out.u_gaz, 1);
    sk.ay = sk.v .* sk.rr;                                  % yanal ivme yaklaşık v*r (sürekli halde tam)
    if ff_acik, sonuc.ff = sk; else, sonuc.yok = sk; end
end
f = sonuc.ff;  n = sonuc.yok;
fprintf('\n                       ileri beslemeli   beslemesiz   (beklenen: %.4f / %.3f)\n', 0.0101, 0.359);
fprintf('|e_y| en büyük (m)        %8.4f        %8.4f\n', max(abs(f.ey)), max(abs(n.ey)));
fprintf('v en düşük (m/s)          %8.3f   (beklenen 17.33),  v(36 s) %.3f (24.96)\n', min(f.v), f.v(end));
fprintf('yanal ivme v*r en büyük   %8.3f m/s^2 (beklenen ~2.0, sınır a_max = %g)\n', max(abs(f.ay)), yolP.a_max);
fprintf('|delta| en büyük          %8.3f°  (beklenen 1.83°),  |V_eps| en büyük %.2f V (3.26)\n', max(abs(f.d)), max(abs(f.V)));
fprintf('çekiş akımı               %8.1f / %.1f A (beklenen 392 / -415, sınır %g)\n', max(f.i), min(f.i), drv.Imax);
ok = max(abs(f.ey)) < 0.02 && abs(min(f.v) - 17.33) < 0.1 && max(abs(f.ay)) < 1.1*yolP.a_max ...
     && max(abs(f.i)) < drv.Imax && max(abs(n.ey)) > 0.25;
if ok, disp('PASS'), else, disp('FAIL'), end

figure('Position', [100 60 900 800]);
subplot(4,1,1); plot(t, f.v, t, f.vh, '--', 'LineWidth', 1.4); grid on; ylabel('v (m/s)'); legend('v', 'v_{target}', 'Location', 'southeast');
title('Full scenario: 750 m road, R = 150 m curve, automatic speed + lane keeping');
subplot(4,1,2); plot(t, f.ey, t, n.ey, '--', 'LineWidth', 1.4); grid on; ylabel('e_y (m)'); legend('with curvature feedforward', 'without feedforward', 'Location', 'southwest');
subplot(4,1,3); plot(t, f.d, 'LineWidth', 1.4); grid on; ylabel('\delta (°)');
subplot(4,1,4); plot(t, f.u, 'LineWidth', 1.4); grid on; ylabel('u_{drive} (V)'); xlabel('Time (s)');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'D4_full.png'));
save(fullfile(klasor, 'D4_full.mat'), 'sonuc', 't');
clear ff_acik

function [T, D] = tz(x)
% To Workspace çıktısını (Timeseries ya da Structure With Time) zaman + veri matrisine çevirir.
if isa(x, 'timeseries'), T = x.Time; D = squeeze(x.Data); else, T = x.time; D = squeeze(x.signals.values); end
if size(D, 1) ~= numel(T), D = D.'; end
end
function tt = tek(x), [T, ~] = tz(x); tt = unique(T); end
function d = veri(x, k), [T, D] = tz(x); [~, i] = unique(T); d = D(i, k); end
