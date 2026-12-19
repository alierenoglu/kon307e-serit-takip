%% A1_bode.m  -  Adım 9: G_r(s) = r(s)/delta(s) Bode diyagramı, Vx = 10, 20, 30 m/s
% Önce proje_baslat çalışmış olmalı (veh yüklü).
% Grafik rapor/sekiller/A1_bode.png olarak kaydedilir.

if ~exist('veh', 'var'), vehicle_prm; end
m = veh.m; Iz = veh.Iz; lf = veh.lf; lr = veh.lr; Cf = veh.Cf; Cr = veh.Cr;

hizlar = [10 20 30];               % [m/s]
G = cell(1, numel(hizlar));

fprintf('  Vx [m/s]   wn [rad/s]   zeta    DC kazancı [1/s]\n');
for k = 1:numel(hizlar)
    Vx  = hizlar(k);
    a11 = -(Cf + Cr)/(m*Vx);
    a12 = -Vx - (lf*Cf - lr*Cr)/(m*Vx);
    a21 = -(lf*Cf - lr*Cr)/(Iz*Vx);
    a22 = -(lf^2*Cf + lr^2*Cr)/(Iz*Vx);
    b1  = Cf/m;  b2 = lf*Cf/Iz;
    % r/delta = (b2 s + (a21 b1 - a11 b2)) / (s^2 - (a11+a22) s + (a11 a22 - a12 a21))
    G{k} = tf([b2, a21*b1 - a11*b2], [1, -(a11 + a22), a11*a22 - a12*a21]);
    % payda s^2 + 2*zeta*wn*s + wn^2 biçiminde: katsayılardan wn ve zeta
    pay_da = G{k}.Denominator{1};
    wn   = sqrt(pay_da(3));
    zeta = pay_da(2) / (2*wn);
    fprintf('  %6.0f     %8.2f    %6.3f   %8.3f\n', Vx, wn, zeta, dcgain(G{k}));
end

figure('Name', 'A1 Bode, farklı hızlar');
bode(G{1}, G{2}, G{3}, {0.1, 300}); grid on;
legend('V_x = 10 m/s', 'V_x = 20 m/s', 'V_x = 30 m/s', 'Location', 'southwest');
title('G_r(s) = r(s) / \delta(s)');

klasor = fullfile(fileparts(fileparts(mfilename('fullpath'))), 'rapor', 'sekiller');
if ~exist(klasor, 'dir'), mkdir(klasor); end
saveas(gcf, fullfile(klasor, 'A1_bode.png'));
fprintf('Grafik rapor/sekiller/A1_bode.png olarak kaydedildi.\n');
