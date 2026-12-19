%% A1_step.m  -  Adım 8: 1 derece basamak direksiyon testi ve formülle doğrulama
% Önce proje_baslat ve A1_bicycle_ss çalışmış olmalı (sys_bike yüklü).
% Grafik rapor/sekiller/A1_step.png olarak kaydedilir.

if ~exist('sys_bike', 'var'), A1_bicycle_ss; end

% Giriş: 1. saniyede 1 derece direksiyon, yol düz, bozucu yok
t = (0:0.001:10)';
u = zeros(numel(t), 3);
u(t >= 1, 1) = deg2rad(1);

y = lsim(sys_bike, u, t);     % sütunlar: v_y, r, e_y, e_psi, a_y

% Formülden beklenen sürekli hal dönüş hızı
Kus  = veh.m/veh.L * (veh.lr/veh.Cf - veh.lf/veh.Cr);
r_ss = veh.Vx0 * deg2rad(1) / (veh.L + Kus*veh.Vx0^2);
fark = abs(y(end,2) - r_ss) / r_ss * 100;

fprintf('Simülasyon r(10 s) = %.4f rad/s\n', y(end,2));
fprintf('Formül     r_ss    = %.4f rad/s\n', r_ss);
fprintf('Fark               = %.3f %%\n', fark);
fprintf('a_y(10 s) = %.3f m/s^2,  Vx*r = %.3f m/s^2\n', y(end,5), veh.Vx0*y(end,2));

% Grafik: v_y, r, a_y alt alta
figure('Name', 'A1 basamak direksiyon testi');
subplot(3,1,1); plot(t, y(:,1), 'LineWidth', 1.2); grid on;
ylabel('v_y [m/s]'); title('1^\circ basamak direksiyon, V_x = 20 m/s');
subplot(3,1,2); plot(t, y(:,2), 'LineWidth', 1.2); hold on;
yline(r_ss, '--r', 'r_{ss} formül'); grid on; ylabel('r [rad/s]');
subplot(3,1,3); plot(t, y(:,5), 'LineWidth', 1.2); grid on;
ylabel('a_y [m/s^2]'); xlabel('t [s]');

klasor = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'rapor', 'sekiller');
if ~exist(klasor, 'dir'), mkdir(klasor); end
saveas(gcf, fullfile(klasor, 'A1_step.png'));
fprintf('Grafik rapor/sekiller/A1_step.png olarak kaydedildi.\n');
