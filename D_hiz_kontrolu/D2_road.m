%% D2_road.m - Yol profili: eğrilik kappa(s)  (adım 22)
if ~exist('veh','var'), proje_baslat; end

R  = 150;                                % viraj yarıçapı [m]
L1 = 200; Lg = 50; Lv = 150; L2 = 300;   % düz, geçiş, viraj, düz [m]
ds = 0.5;                                % çözünürlük [m]
k_max = 1/R;

% 6 köşe noktası: yol başı, düz sonu, geçiş sonu, viraj sonu, geçiş sonu, yol sonu
s_k = [0, L1, L1+Lg, L1+Lg+Lv, L1+2*Lg+Lv, L1+2*Lg+Lv+L2];
k_k = [0, 0,  k_max, k_max,    0,          0];

yol.s     = (0:ds:s_k(end))';
yol.kappa = interp1(s_k, k_k, yol.s);    % aralar doğrusal: geçişler klotoid olur

% --- Kontrol ---
L_top = yol.s(end);  k_tepe = max(yol.kappa);  yon = rad2deg(trapz(yol.s, yol.kappa));
fprintf('Uzunluk %.1f m (750) | k_max %.6f (0.006667) | yon degisimi %.2f derece (76.39)\n', L_top, k_tepe, yon);
if abs(L_top-750)<1e-6 && abs(k_tepe-1/150)<1e-9 && abs(yon-76.39)<0.01, disp('PASS'), else, disp('FAIL'), end

figure; plot(yol.s, yol.kappa, 'LineWidth',1.5); grid on;
xlabel('Distance along road s (m)'); ylabel('\kappa (1/m)'); title('Road curvature profile');
exportgraphics(gcf, fullfile('rapor','sekiller','D2_road.png'));
save(fullfile('D_hiz_kontrolu','yol_profili.mat'), 'yol');