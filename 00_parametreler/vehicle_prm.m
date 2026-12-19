%% vehicle_prm.m  -  Araç parametreleri (bisiklet modeli + boylamsal model)
% Yanal model kaynağı:
%   J. Xu, J. Zhao, J. Zheng, H. Liu, "Intelligent Vehicle Trajectory Tracking
%   Based on Horizontal and Vertical Integrated Control," World Electric Vehicle
%   Journal, 15(11), 513, 2024. Tablo 1 (CarSim C-Class). DOI: 10.3390/wevj15110513
% Not: Makale yanal sertlikleri NEGATİF veriyor (kendi işaret kuralı). Bizim modelde
% F_y = C*alpha, alpha_f = delta - (v_y + lf*r)/Vx kuralıyla POZİTİF kullanılıyor.
% Değerler aks başına sertlik (makale denk. 5'te 2 çarpanı yok).

%% Yanal (bisiklet modeli)
veh.m   = 1270;      % [kg]      araç kütlesi                    (Xu 2024, Tablo 1)
veh.Iz  = 1536.7;    % [kg*m^2]  yaw atalet momenti              (Xu 2024, Tablo 1)
veh.lf  = 1.015;     % [m]       ağırlık merkezi - ön aks        (Xu 2024, Tablo 1)
veh.lr  = 1.895;     % [m]       ağırlık merkezi - arka aks      (Xu 2024, Tablo 1)
veh.Cf  = 67656;     % [N/rad]   ön aks yanal sertliği           (Xu 2024, Tablo 1, işaret çevrildi)
veh.Cr  = 65000;     % [N/rad]   arka aks yanal sertliği         (Xu 2024, Tablo 1, işaret çevrildi)
veh.L   = veh.lf + veh.lr;   % [m] dingil mesafesi

% Analiz için çalışma noktası (doğrusallaştırma hızı)
veh.Vx0 = 20;        % [m/s]  ~72 km/h

%% Boylamsal model (adım 10): F_hava = 0.5*rho*Cd*A*v^2, F_yuv = fr*m*g
% Kaynak: MathWorks Simscape Driveline, "Longitudinal Vehicle" blok dokümantasyonu,
% hazır parametre seti "Typical medium-sized car".
veh.Cd  = 0.31;      % [-]       hava direnci katsayısı           (MathWorks, typical medium-sized car)
veh.A   = 2.36;      % [m^2]     ön alan (0.9*1.75*1.5)           (MathWorks, typical medium-sized car)
veh.fr  = 0.0136;    % [-]       yuvarlanma direnci katsayısı     (MathWorks, typical medium-sized car)
veh.rw  = 0.3;       % [m]       teker yuvarlanma yarıçapı        (MathWorks, typical medium-sized car)
veh.rho = 1.184;     % [kg/m^3]  hava yoğunluğu, 1 atm            (MathWorks, aynı sayfa)
veh.g   = 9.81;      % [m/s^2]

%% Direksiyon geometrisi ve hizalama torku (EPS ile araç arasındaki bağ)
% T_sa = (tp + tm) * F_yf  : ön tekerlerin direksiyonu geri iten torku
% Kaynak: S. Laws, C. Gadda, S. Kohn, P. Yih, J.C. Gerdes, J.C. Milroy, "Steer-by-wire
% suspension and steering design for controllability and observability," IFAC 2005.
veh.tp  = 0.023;     % [m]  pnömatik iz (binek araçta tipik 20-25 mm)   (Laws 2005)
veh.tm  = 0.028;     % [m]  mekanik iz (Stanford P1 aracı; tipik 15-50 mm) (Laws 2005, Tablo 1)

% Direksiyon oranı: direksiyon simidi açısı / ön teker açısı
% Kaynak: G. Rill, A. Arrieta Castro, Road Vehicle Dynamics, 2020: binek araçlarda
% 12:1 - 20:1 arası, örnek değer 16.
veh.i_s = 16;        % [-]
