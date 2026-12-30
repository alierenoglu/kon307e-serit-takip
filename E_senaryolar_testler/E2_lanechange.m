%% E2_lanechange.m - Adım 26: Senaryo 2, 3.5 m şerit değiştirme, 20 m/s, tam model D4_full (Ali)
% Şerit değiştirme, aracın takip ettiği "yol" olarak verilir: hedef şerit ortası y(x) 5. dereceden polinom,
%   y = W (10 xi^3 - 15 xi^4 + 6 xi^5),  xi = (x - x0)/L,  W = 3.5 m, x0 = 60 m, L = 60 m (20 m/s'de 3 s).
% Bu yolun eğriliği kappa(s) modele yol profili olarak verilir (Simulink.SimulationInput, model değişmez).
% Böylece ileri besleme ve dış PD şerit değiştirmeyi bir S virajı gibi izler. Aracın yanal konumu Y = y_yol(s) + e_y.
% Konfor ölçütü: en büyük yanal ivme <= 0.3 g.
% Beklenen (Python): kappa en fazla 0.00559 1/m (20 m/s'de 2.24 m/s^2 = 0.23 g); |e_y| en fazla 0.042 m (t ~ 5.3 s),
%                    a_y en fazla ~2.4 m/s^2, |delta| en fazla 1.89°, Y(12 s) = 3.50 m; ileri beslemesiz |e_y| 0.29 m.
proje_baslat;
klasor = fileparts(mfilename('fullpath'));
mdl = 'D4_full';  load_system(mdl);

W = 3.5;  x0 = 60;  Llc = 60;  dx = 0.05;
x  = (0:dx:400)';  xi = min(max((x - x0)/Llc, 0), 1);
y  = W*(10*xi.^3 - 15*xi.^4 + 6*xi.^5);
y1 = W*(30*xi.^2 - 60*xi.^3 + 30*xi.^4)/Llc;
y2 = W*(60*xi - 180*xi.^2 + 120*xi.^3)/Llc^2;
yolLC.s     = [0; cumsum(sqrt(1 + y1(2:end).^2)*dx)];      % yay uzunluğu
yolLC.kappa = y2./(1 + y1.^2).^1.5;
fprintf('\nŞerit değiştirme yolu: kappa en fazla %.5f 1/m -> 20 m/s''de a_y = %.2f m/s^2 (%.2f g)\n', ...
        max(yolLC.kappa), veh.Vx0^2*max(yolLC.kappa), veh.Vx0^2*max(yolLC.kappa)/veh.g);
yolE = yolP;  yolE.v_set = veh.Vx0;  yolE.a_max = 3;          % hız 20 m/s'de sabit kalsın (hız kuralı yavaşlatmasın)

t = (0:0.01:12)';
for ff = [1 0]
    in = Simulink.SimulationInput(mdl);
    in = in.setModelParameter('StopTime', '12');
    in = in.setVariable('yol', yolLC).setVariable('yolP', yolE).setVariable('ff_acik', ff);
    o = sim(in);
    R = struct();
    R.ey = al(o.x_out, 3, t);  R.r = al(o.x_out, 2, t);  R.v = al(o.Vx_out, 1, t);  R.d = rad2deg(al(o.delta_out, 1, t));
    R.V = al(o.V_eps, 1, t);   R.s = cumtrapz(t, R.v);   R.Y = interp1(yolLC.s, y, R.s) + R.ey;   R.vy = al(o.x_out, 1, t);
    R.ay = gradient(R.vy, t) + R.v.*R.r;   % gerçek yanal ivme: a_y = dv_y/dt + v r
    if ff, A1 = R; else, A0 = R; end
end
fprintf('İleri beslemeli: |e_y| en fazla %.4f m (t = %.2f s), a_y en fazla %.2f m/s^2 (%.2f g), |delta| %.2f°, |V_eps| %.2f V\n', ...
        max(abs(A1.ey)), t(find(abs(A1.ey) == max(abs(A1.ey)), 1)), max(abs(A1.ay)), max(abs(A1.ay))/veh.g, max(abs(A1.d)), max(abs(A1.V)));
fprintf('  Y(12 s) = %.3f m (hedef 3.5), hız %.3f-%.3f m/s;  ileri beslemesiz |e_y| en fazla %.3f m\n', A1.Y(end), min(A1.v), max(A1.v), max(abs(A0.ey)));
ok = max(abs(A1.ay)) <= 0.3*veh.g && abs(A1.Y(end) - W) < 0.05 && max(abs(A1.ey)) < 0.1;
if ok, disp('PASS (a_y <= 0.3 g, şerit değiştirme tamamlandı, |e_y| < 0.1 m)'), else, disp('FAIL'), end

figure('Position', [100 80 850 700]);
subplot(3,1,1); plot(A1.s, interp1(yolLC.s, y, A1.s), 'k--', A1.s, A1.Y, 'LineWidth', 1.4); grid on;
ylabel('Lateral position (m)'); legend('target lane centre', 'vehicle', 'Location', 'southeast');
title('Scenario 2: 3.5 m lane change at 20 m/s (full model)');
subplot(3,1,2); plot(A1.s, A1.ey, A0.s, A0.ey, '--', 'LineWidth', 1.4); grid on; ylabel('e_y (m)');
legend('with curvature feedforward', 'without feedforward', 'Location', 'southwest');
subplot(3,1,3); plot(A1.s, A1.ay/veh.g, 'LineWidth', 1.4); grid on; hold on; yline([-0.3 0.3], 'r--');
ylabel('a_y = \dot{v}_y + v r (g)'); xlabel('Distance (m)');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'E2_lanechange.png'));
save(fullfile(klasor, 'E2_lanechange.mat'), 'A1', 'A0', 't', 'yolLC');

function y = al(x, k, t)
if isa(x, 'timeseries'), T = x.Time; D = squeeze(x.Data); else, T = x.time; D = squeeze(x.signals.values); end
if size(D, 1) ~= numel(T), D = D.'; end
[T, i] = unique(T);  y = interp1(T, D(i, k), t);
end
