%% vehicle_prm.m  -  Araç parametreleri (bisiklet modeli)
% Kaynak: J. Xu, J. Zhao, J. Zheng, H. Liu, "Intelligent Vehicle Trajectory
% Tracking Based on Horizontal and Vertical Integrated Control,"
% World Electric Vehicle Journal, 15(11), 513, 2024. Tablo 1 (CarSim C-Class).
% DOI: 10.3390/wevj15110513
%
% Not: Makale yanal sertlikleri NEGATİF veriyor (kendi işaret kuralı).
% Bizim modelde F_y = C*alpha, alpha_f = delta - (v_y + lf*r)/Vx kuralıyla
% POZİTİF kullanılıyor. Değerler aks başına sertlik (makale denk. 5'te 2 çarpanı yok).

veh.m   = 1270;      % [kg]      araç kütlesi                    (Xu 2024, Tablo 1)
veh.Iz  = 1536.7;    % [kg*m^2]  yaw atalet momenti              (Xu 2024, Tablo 1)
veh.lf  = 1.015;     % [m]       ağırlık merkezi - ön aks        (Xu 2024, Tablo 1)
veh.lr  = 1.895;     % [m]       ağırlık merkezi - arka aks      (Xu 2024, Tablo 1)
veh.Cf  = 67656;     % [N/rad]   ön aks yanal sertliği           (Xu 2024, Tablo 1, işaret çevrildi)
veh.Cr  = 65000;     % [N/rad]   arka aks yanal sertliği         (Xu 2024, Tablo 1, işaret çevrildi)
veh.L   = veh.lf + veh.lr;   % [m] dingil mesafesi

% Analiz için çalışma noktası (doğrusallaştırma hızı)
veh.Vx0 = 20;        % [m/s]  ~72 km/h

% --- Boylamsal model (adım 10) için EKSİK, kaynak bulunacak ---
% veh.Cd  = ?;       % [-]    hava direnci katsayısı
% veh.A   = ?;       % [m^2]  ön alan
% veh.fr  = ?;       % [-]    yuvarlanma direnci katsayısı
veh.rho = 1.225;     % [kg/m^3] deniz seviyesinde hava yoğunluğu (standart atmosfer)
veh.g   = 9.81;      % [m/s^2]
