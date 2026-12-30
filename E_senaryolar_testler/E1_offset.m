%% E1_offset.m - Adım 25: Senaryo 1, şeridin 0.5 m solunda başlama, sabit hız 20 m/s, tam model D4_full (Ali)
% D4_full: Simscape EPS + Simscape çekiş motoru + araç + bütün kontrolcüler. Model değiştirilmez;
% başlangıç koşulu ve süre Simulink.SimulationInput ile sadece bu koşu için verilir.
% Beklenen (Python, aynı denklemler): yerleşme 1.67 s, aşım %1.35, e_y(1 s) 0.140 m, delta en az -2.12°, V_eps -12 V'ta doyuyor.
% Karşılaştırma: C3_cascade (EPS transfer fonksiyonuyla) 1.68 s, %1.3, 0.138 m.

proje_baslat;
klasor = fileparts(mfilename('fullpath'));
mdl = 'D4_full';  load_system(mdl);
ey0 = 0.5;                                   % [m] araç şerit ortasının solunda
yolE = yolP;  yolE.v_set = veh.Vx0;          % hedef hız 20 m/s, hız sabit kalsın

in = Simulink.SimulationInput(mdl);
in = in.setModelParameter('StopTime', '4');  % 4 s'de 80 m: viraj (200 m) ve hız kuralının ileri bakışı (100 m) devreye girmez
in = in.setBlockParameter([mdl '/x'], 'InitialCondition', sprintf('[0;0;%g;0]', ey0));
in = in.setBlockParameter([mdl '/dis_PD'], 'InitialConditionForFilter', sprintf('-%g*ctrlS.Kd_o', ey0));  % t = 0'da türev sıçraması olmasın
in = in.setVariable('yolP', yolE);
out = sim(in);

t  = (0:1e-3:4)';
g  = @(x, k) interp1(tek(x), veri(x, k), t);
ey = g(out.x_out, 3);  v = g(out.Vx_out, 1);  d = rad2deg(g(out.delta_out, 1));  V = g(out.V_eps, 1);
ts = t(find(abs(ey) > 0.02*ey0, 1, 'last'));  os = max(0, -min(ey))/ey0*100;
isaret = d(find(abs(d) > 0.01, 1)) < 0;
fprintf('\nSenaryo 1 (tam model): yerleşme %.2f s (beklenen 1.67), aşım %.2f %% (1.35), e_y(1 s) %.4f m (0.140)\n', ts, os, interp1(t, ey, 1));
fprintf('  delta en az %.2f° (-2.12), |V_eps| en büyük %.1f V, hız %.3f-%.3f m/s, işaret (önce sağa): %s\n', ...
        min(d), max(abs(V)), min(v), max(v), ternary(isaret, 'doğru', 'YANLIŞ'));
ok = os <= 10 && ts <= 2 && isaret && max(abs(v - veh.Vx0)) < 0.05;
if ok, disp('PASS (aşım <= %10, yerleşme <= 2 s)'), else, disp('FAIL'), end

figure('Position', [100 80 800 650]);
subplot(3,1,1); plot(t, ey, 'LineWidth', 1.5); grid on; hold on; yline([-0.01 0.01], 'k:'); ylabel('e_y (m)');
title(sprintf('Scenario 1: 0.5 m initial offset at 20 m/s (full model): settling %.2f s, overshoot %.1f %%', ts, os));
subplot(3,1,2); plot(t, d, 'LineWidth', 1.5); grid on; ylabel('\delta (deg)');
subplot(3,1,3); plot(t, V, 'LineWidth', 1.5); grid on; ylabel('V_{eps} (V)'); xlabel('Time (s)');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'E1_offset.png'));
save(fullfile(klasor, 'E1_offset.mat'), 't', 'ey', 'v', 'd', 'V', 'ts', 'os');

function [T, D] = tz(x)
if isa(x, 'timeseries'), T = x.Time; D = squeeze(x.Data); else, T = x.time; D = squeeze(x.signals.values); end
if size(D, 1) ~= numel(T), D = D.'; end
end
function tt = tek(x), [T, ~] = tz(x); tt = unique(T); end
function dd = veri(x, k), [T, D] = tz(x); [~, i] = unique(T); dd = D(i, k); end
function c = ternary(k, a, b), if k, c = a; else, c = b; end, end
