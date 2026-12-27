%% drive_prm.m  -  Çekiş motoru (doğru akım motoru, sabit mıknatıslı) parametreleri
% ÖNEMLİ: Bu motor için parametre tablosu veren güvenilir bir kaynak BULUNAMADI.
% Değerler aşağıdaki performans hedeflerinden TÜRETİLMİŞ tasarım varsayımlarıdır.
% Raporda "çekiş motoru parametreleri performans gereksinimlerinden boyutlandırıldı"
% diye açıkça yazılmalı ve bu hesap gösterilmelidir.
%
% Hedefler (varsayım): en yüksek hız >= 150 km/h, 0-100 km/h ~ 10-12 s.
% Araç: vehicle_prm.m (m = 1270 kg, Cd = 0.31, A = 2.36 m^2, fr = 0.0136, rw = 0.3 m)
%
% Boyutlandırma (bizim hesap, Python ile kontrol edildi):
%  1) 41.7 m/s'de (150 km/h) direnç: 0.5*1.184*0.31*2.36*41.7^2 + 0.0136*1270*9.81 ~ 920 N
%  2) Dişli oranı G = 9 -> 41.7 m/s'de motor hızı = 41.7/0.3*9 ~ 1250 rad/s
%  3) Kb = Kt = 0.2 -> boşta hız V/Kb = 1500 rad/s (> 1250, pay var)
%  4) R = 0.3 Ohm -> 41.7 m/s'de akım (300-250)/0.3 ~ 167 A -> kuvvet ~ 1000 N > 920 N
%     Sonuç: en yüksek hız ~ 42 m/s (152 km/h), drv.B ihmal edilerek.
%     drv.B dahil edilince (Python, 27 Ara): 39.9 m/s (143.5 km/h), akım 203 A.
%  5) Akım sınırı 600 A -> en büyük çekiş kuvveti 0.2*600*9/0.3 = 3600 N
%  6) Yansıyan araç ataleti m*rw^2/G^2 ~ 1.41 kg*m^2 >> rotor ataleti 0.05:
%     Jd ve Bd'nin cevaba etkisi küçük (belirsizlik analizinde gösterilebilir).

drv.V    = 300;      % [V]          DC bara gerilimi                (varsayım)
drv.R    = 0.3;      % [Ohm]        endüvi direnci                  (türetildi, adım 4)
drv.L    = 0.5e-3;   % [H]          endüvi endüktansı, L/R ~ 1.7 ms (varsayım)
drv.Kt   = 0.2;      % [N*m/A]      tork sabiti = zıt EMK sabiti    (türetildi, adım 3)
drv.J    = 0.05;     % [kg*m^2]     rotor ataleti                   (varsayım, etkisi küçük)
drv.B    = 0.01;     % [N*m/(rad/s)] rotor viskoz sönüm             (varsayım, etkisi küçük)
drv.G    = 9;        % [-]          sabit dişli (redüktör) oranı    (varsayım, EV'lerde tipik ~9-10)
drv.Imax = 600;      % [A]          akım sınırı                     (varsayım)

% Teker yarıçapı vehicle_prm.m içinde: veh.rw = 0.3 m
% Kuvvet: F_cekis = drv.Kt * i * drv.G / veh.rw
