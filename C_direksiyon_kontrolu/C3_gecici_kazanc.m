%% C3_gecici_kazanc.m - Geçici direksiyon kazançları (adım 20, Ali)
% 16-19. adımlardaki kazançlar 00_parametreler/ctrl_steer_prm.m'ye gelene kadar
% C3_cascade ve main modelleri bu değerlerle çalışır. ctrlS'de zaten olan alanlara DOKUNMAZ,
% sadece eksik olanları doldurur. O dosya gelince bu değerler kendiliğinden devre dışı kalır.
%
% Değerler Python ön hesabından (27-28 Ara): iç halka 1° basamakta aşım ~%10, yerleşme ~0.29 s;
% dış halka kazanç payı ~11 dB, faz payı ~66°. Ölçütleri tam sağlamaz, sadece modeli kurmak için.

if ~exist('ctrlS','var'), ctrlS = struct(); end
% gecici = true: iç ve dış halka kazançlarının ikisi de bu dosyadan geliyor (C3_cascade_test.m buna göre kontrol eder)
ctrlS.gecici = ~isfield(ctrlS,'Kp_i') && ~isfield(ctrlS,'Kp_o');

gecici_k = struct( ...
    'Kp_i', 400,  'Ki_i', 2000, 'Kd_i', 10,   'N_i', 200, ...   % iç halka: V_eps = PID(delta_ref - delta) [V/rad]
    'La',   10,   'Kp_o', 0.08, 'Ki_o', 0,    'Kd_o', 0.01, 'N_o', 100);  % dış halka: delta_ref = PID(-e_L) [rad/m]
gecici_ad = fieldnames(gecici_k);
for gecici_n = 1:numel(gecici_ad)
    if ~isfield(ctrlS, gecici_ad{gecici_n})
        ctrlS.(gecici_ad{gecici_n}) = gecici_k.(gecici_ad{gecici_n});
    end
end
