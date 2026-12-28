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

%% Dış halka (adım 18-19): henüz yok. O gelene kadar C3_gecici_kazanc.m geçici değerleri doldurur.
