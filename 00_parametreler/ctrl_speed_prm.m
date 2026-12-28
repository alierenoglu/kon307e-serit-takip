% Adım 21 | Nominal 20 m/s doğrusal model, D1_speed.m
% n=G/rw, motor hızı n*v. L/R ve hız filtresi mekanik süreye göre küçük.
% i=(u-Kt*n*v)/R, F=n*(Kt*i-B*n*v-J*n*dv/dt).
% M*dv/dt + b*v = a*u (çalışma noktasından sapmalar).
ctrlV.n = drv.G/veh.rw; % rad/m, motor hızı / araç hızı
ctrlV.M = veh.m + drv.J*ctrlV.n^2; % kg, eşdeğer kütle
ctrlV.a = ctrlV.n*drv.Kt/drv.R; % N/V, gerilimden kuvvete
ctrlV.kRoll = 10; % s/m, B2 direnc bloğu
ctrlV.br = veh.fr*veh.m*veh.g*ctrlV.kRoll*sech(ctrlV.kRoll*veh.Vx0)^2; % N s/m, yuvarlanma türevi
ctrlV.b = ctrlV.br + veh.rho*veh.Cd*veh.A*veh.Vx0 + ctrlV.n^2*(drv.B+drv.Kt^2/drv.R); % N s/m, toplam sönüm
% PI sıfırı -b/M, indirgenmiş kapalı çevrim kutbu -wc.
% %2 için 3.912/wc < 10 s. 0.50 yerine 0.45 ile akım payı bırakıldı.
ctrlV.wc = 0.45; % rad/s, hedef bant genişliği
ctrlV.Kp = ctrlV.M*ctrlV.wc/ctrlV.a; % V/(m/s), D1_speed
ctrlV.Ki = ctrlV.b*ctrlV.wc/ctrlV.a; % V/m, D1_speed
ctrlV.pre = 8*ctrlV.M/ctrlV.b; % s, denge için ön koşu
ctrlV.F0 = 0.5*veh.rho*veh.Cd*veh.A*veh.Vx0^2 + veh.fr*veh.m*veh.g*tanh(ctrlV.kRoll*veh.Vx0); % N, yol direnci
ctrlV.u0 = drv.Kt*ctrlV.n*veh.Vx0 + (ctrlV.F0+drv.B*ctrlV.n^2*veh.Vx0)/ctrlV.a; % V, başlangıç dengesi
ctrlV.tStep = 5; % s, basamak öncesi
ctrlV.tEnd = ctrlV.tStep+60; % s, son hata kontrolü
