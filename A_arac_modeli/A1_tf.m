%% A1_tf.m  -  Adım 7: 20 m/s'de transfer fonksiyonları, kutuplar, sıfırlar, kazanç
% Önce proje_baslat ve A1_bicycle_ss çalışmış olmalı (sys_bike yüklü).
% Sonuçlar A1_tf_sonuclar.mat dosyasına kaydedilir (rapor için).

if ~exist('sys_bike', 'var'), A1_bicycle_ss; end

% Direksiyon açısından (delta) dönüş hızına (r) ve şerit sapmasına (e_y)
% minreal: 4 durumlu modelden gelen ve birbirini götüren kutup/sıfırları sadeleştirir
G_r  = minreal(tf(sys_bike('r',   'delta')));
G_ey = minreal(tf(sys_bike('e_y', 'delta')));

fprintf('\n===== G_r(s) = r(s)/delta(s) =====\n');
G_r
fprintf('Kutuplar:\n');   disp(pole(G_r));
fprintf('Sıfırlar:\n');   disp(zero(G_r));
fprintf('DC kazancı (r_ss/delta) = %.4f 1/s\n', dcgain(G_r));

fprintf('\n===== G_ey(s) = e_y(s)/delta(s) =====\n');
G_ey
fprintf('Kutuplar:\n');   disp(pole(G_ey));
fprintf('Sıfırlar:\n');   disp(zero(G_ey));

% Formülle bağımsız kontrol: r_ss/delta = Vx / (L + Kus*Vx^2)
Kus = veh.m/veh.L * (veh.lr/veh.Cf - veh.lf/veh.Cr);
r_formul = veh.Vx0 / (veh.L + Kus*veh.Vx0^2);
fprintf('\nKontrol: formülden r_ss/delta = %.4f (Kus = %.4e rad/(m/s^2))\n', r_formul, Kus);

save(fullfile(fileparts(mfilename('fullpath')), 'A1_tf_sonuclar.mat'), 'G_r', 'G_ey', 'Kus', 'r_formul');
fprintf('Sonuçlar A1_tf_sonuclar.mat dosyasına kaydedildi.\n');
