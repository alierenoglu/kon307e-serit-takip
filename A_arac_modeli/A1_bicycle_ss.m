%% A1_bicycle_ss.m  -  Bisiklet modeli + şerit hatası, durum uzayı (sabit Vx)
% Önce proje_baslat.m çalışmış olmalı (veh.* yüklü).
%
% Durumlar  x = [v_y; r; e_y; e_psi]
%   v_y   : yanal hız [m/s]
%   r     : dönüş (yaw) hızı [rad/s]
%   e_y   : şerit ortasından yanal sapma [m]
%   e_psi : şerit yönüne göre yön (heading) hatası [rad]
% Girişler  u = [delta; kappa; F_d]
%   delta : ön teker açısı [rad]
%   kappa : yol eğriliği [1/m]  (düz yol = 0, sola viraj > 0)
%   F_d   : yanal bozucu kuvvet [N] (yan rüzgar, yol eğimi m*g*sin(phi))
% Çıkışlar  y = [v_y; r; e_y; e_psi; a_y]
%   a_y   : yanal ivme [m/s^2] = v_y_dot + Vx*r
%
% Denklemler: Xu 2024 denk. (5)-(7) (bisiklet modeli) + Rajamani (şerit hatası):
%   m(v_y_dot + Vx r) = F_yf + F_yr + F_d
%   Iz r_dot          = lf F_yf - lr F_yr
%   F_yf = Cf (delta - (v_y + lf r)/Vx),   F_yr = Cr (-(v_y - lr r)/Vx)
%   e_y_dot   = v_y + Vx e_psi
%   e_psi_dot = r - Vx kappa

if ~exist('veh', 'var'), vehicle_prm; end
Vx = veh.Vx0;                       % [m/s] doğrusallaştırma hızı (20 m/s)

m = veh.m; Iz = veh.Iz; lf = veh.lf; lr = veh.lr; Cf = veh.Cf; Cr = veh.Cr;

a11 = -(Cf + Cr)/(m*Vx);
a12 = -Vx - (lf*Cf - lr*Cr)/(m*Vx);
a21 = -(lf*Cf - lr*Cr)/(Iz*Vx);
a22 = -(lf^2*Cf + lr^2*Cr)/(Iz*Vx);

A = [ a11  a12   0   0 ;
      a21  a22   0   0 ;
       1    0    0   Vx;
       0    1    0   0 ];

%      delta      kappa   F_d
B = [ Cf/m          0     1/m ;
      lf*Cf/Iz      0     0   ;
      0             0     0   ;
      0           -Vx     0   ];

% a_y = v_y_dot + Vx*r  ->  A'nın 1. satırı (+Vx r) ve B'nin 1. satırı
C = [ eye(4) ;
      a11  a12+Vx  0  0 ];
D = [ zeros(4,3) ;
      Cf/m  0  1/m ];

x0 = [0; 0; 0; 0];                  % başlangıç: şerit ortasında, düz

sys_bike = ss(A, B, C, D, ...
    'StateName',  {'v_y','r','e_y','e_psi'}, ...
    'InputName',  {'delta','kappa','F_d'}, ...
    'OutputName', {'v_y','r','e_y','e_psi','a_y'});

fprintf('Bisiklet modeli hazır (Vx = %.0f m/s). Kutuplar:\n', Vx);
disp(eig(A));
