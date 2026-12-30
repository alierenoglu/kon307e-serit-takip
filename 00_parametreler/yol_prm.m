%% yol_prm.m - Hız kuralı ayarları (adım 23). yolP.* olarak yüklenir.
yolP.v_set   = 25;    % [m/s] düz yolda istenen hız (90 km/h)
yolP.a_max   = 2;     % [m/s^2] izin verilen yanal ivme (~0.2 g, konfor sınırı)
yolP.L_ileri = 100;   % [m] ileri bakış mesafesi: 25 -> 17.3 m/s yavaşlama ~108 m sürüyor
% Adım 24 (tam senaryo) eklemeleri:
% - Hız kuralı artık kappa_eff = max(|kappa(s)|, |kappa(s+L_ileri)|) kullanır. Sadece ileri nokta kullanılınca
%   araç viraj bitmeden hızlanıyor, yanal ivme 3.7 m/s^2'ye çıkıyordu (Python ön hesabı).
% - Hedef hız Rate Limiter'dan geçer: en fazla a_hiz kadar hızlanma. Viraj çıkışında hedef hız birden 25 m/s'ye
%   sıçrayınca çekiş akımı 624 A'ya (sınır 600 A) çıkıyordu; 1.5 m/s^2 ile tepe 392 A.
yolP.a_hiz   = 1.5;   % [m/s^2] hedef hızın en fazla artış hızı (yavaşlama sınırsız)
