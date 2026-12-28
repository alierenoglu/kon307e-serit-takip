%% ctrl_steer_prm.m - Direksiyon kontrolcüsü kazançları (ctrlS.*), adım 16-19 (Ali)
% proje_baslat bu dosyayı otomatik yükler. Kazançlar tasarım scriptlerinde bulunur,
% buraya elle yazılır; script çalışınca buradaki değerlerle aynı mı diye kontrol eder.

ctrlS = struct();   % eski / geçici değerler kalmasın diye sıfırdan kurulur (clear değil, sadece ctrlS)

%% İç halka: teker açısı kontrolü (adım 16, C_direksiyon_kontrolu/C1_inner.m)
% 2DOF PID, b = 1, c = 0 (türev sadece ölçülen açıdan alınır), çıkış ±epsP.Vmax, anti-windup clamping.
% Root locus: PID sıfırları s = -4 ve s = -30 (N = 100 filtresiyle gerçekte -4.03 ve -22.2), kazanç Kd root locus'ta dominant kutuplar zeta ~ 0.7 olacak
% ve ±%10 parametre değişiminde de yerleşme <= 0.5 s kalacak şekilde seçildi.
%   Kp = Kd*(4 + 30),  Ki = Kd*4*30
ctrlS.Kd_i = 17;                   % [V*s/rad]
ctrlS.Kp_i = ctrlS.Kd_i*(4 + 30);  % [V/rad]      = 578
ctrlS.Ki_i = ctrlS.Kd_i*4*30;      % [V/(rad*s)]  = 2040
ctrlS.N_i  = 100;                  % [rad/s] türev filtresi

%% Dış halka (adım 18-19, C2_outer_analysis.m ve C2_outer.m)
% İleri bakma hatası e_L = e_y + La*e_psi. La = 0'da P kontrolle kapalı çevrim kararsız (faz payı -21.6°);
% La büyüdükçe e_L'ye bir sıfır çifti eklenir ve faz payı artar. La = 13 m: ileri bakma süresi La/Vx = 0.65 s,
% P kontrolle (wc = 5 rad/s) faz payı 58.5°.
ctrlS.La = 13;                     % [m]
% Dış halka PD (adım 19, C2_outer.m): delta_ref = Kp_o*(-e_L) + Kd_o*N_o*s/(s+N_o)*(-e_L).
% Ki_o = 0: plant'ta çift integratör var, düz yolda kalıcı hata zaten 0; Ki_o > 0 yerleşmeyi 2 s'nin üstüne çıkarıyor.
% Virajdaki kalıcı hata adım 24'te eğrilik ileri beslemesiyle ele alınacak.
ctrlS.Kp_o = 0.09;                 % [rad/m]
ctrlS.Ki_o = 0;                    % [rad/(m*s)]
ctrlS.Kd_o = 0.006;                % [rad*s/m]
ctrlS.N_o  = 100;                  % [rad/s] türev filtresi
