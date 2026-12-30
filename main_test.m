%% main_test.m - Adım 15: tam model (EPS + çekiş motoru + araç), açık çevrim
% EPS'ye 1 V basamak, çekiş motoruna 20 m/s denge gerilimi (146.13 V).
% Beklenen (Python): v 20 m/s'de kalıyor, delta(10 s) = 0.5085°, r(10 s) = 0.03499 rad/s, çekiş akımı 87.11 A
if ~exist('veh','var'), proje_baslat; end
kok = fileparts(mfilename('fullpath'));
V_test = 1;
out = sim('main');
t_v = out.Vx_out.Time;     v = out.Vx_out.Data(:);
t_d = out.delta_out.Time;  d = rad2deg(out.delta_out.Data(:));
t_g = out.i_drv.Time;      ig = out.i_drv.Data(:);
t_x = out.x_out.Time;      X = squeeze(out.x_out.Data);  if size(X,2) ~= 4, X = X.'; end
fprintf('v(10 s) %.4f m/s | delta(10 s) %.4f° | r(10 s) %.5f rad/s | çekiş akımı (10 s) %.2f A\n', ...
        interp1(t_v,v,10), interp1(t_d,d,10), interp1(t_x,X(:,2),10), interp1(t_g,ig,10));
if abs(interp1(t_d,d,10) - 0.5085) < 0.001 && abs(interp1(t_v,v,10) - 20) < 0.01, disp('PASS'), else, disp('FAIL'), end

figure('Position', [100 100 800 650]);
subplot(3,1,1); plot(t_v, v, 'LineWidth', 1.5); grid on; ylabel('V_x (m/s)'); ylim([19.9 20.1]);
title('Full plant (EPS + traction motor + vehicle), open loop: 1 V EPS step at 20 m/s');
subplot(3,1,2); plot(t_d, d, 'LineWidth', 1.5); grid on; ylabel('\delta (deg)');
subplot(3,1,3); plot(t_g, ig, 'LineWidth', 1.5); grid on; ylabel('Traction current (A)'); xlabel('Time (s)');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(kok, 'rapor', 'sekiller', 'main_open_loop.png'));
