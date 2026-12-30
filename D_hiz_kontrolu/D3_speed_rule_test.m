%% D3_speed_rule_test.m - Hız kuralını yol profili boyunca test et (adım 23)
proje_baslat;                                             % yolP'yi de yükler
load(fullfile('D_hiz_kontrolu','yol_profili.mat'), 'yol');

s = yol.s;                                                % aracın konumu
k_ileri = interp1(yol.s, yol.kappa, s + yolP.L_ileri, 'linear', 0);   % 100 m öndeki eğrilik
v_hedef = arrayfun(@(k) D3_speed_rule(k, yolP.v_set, yolP.a_max), k_ileri);

% --- Kontrol ---
v_viraj = sqrt(yolP.a_max*150);
at = @(x) interp1(s, v_hedef, x);
fprintf('s=100: %.2f (25) | s=200: %.2f (%.2f) | s=320: %.2f | s=400: %.2f (25)\n', at(100), at(200), v_viraj, at(320), at(400));
ok = abs(at(100)-25)<1e-6 && abs(at(200)-v_viraj)<1e-3 && abs(at(400)-25)<1e-6;
if ok, disp('PASS'), else, disp('FAIL'), end

figure;
subplot(2,1,1); plot(s, yol.kappa, s, k_ileri, '--', 'LineWidth',1.5); grid on;
ylabel('\kappa (1/m)'); legend('at vehicle','100 m ahead'); title('Curvature-based speed rule');
subplot(2,1,2); plot(s, v_hedef, 'LineWidth',1.5); grid on; ylim([15 26]);
ylabel('v_{target} (m/s)'); xlabel('Distance along road s (m)');
exportgraphics(gcf, fullfile('rapor','sekiller','D3_speed_rule.png'));