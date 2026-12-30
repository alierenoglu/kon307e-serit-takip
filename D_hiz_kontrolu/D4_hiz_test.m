%% D4_hiz_test.m - Adım 24.3: D4_full'da sadece hız döngüsü testi (direksiyon kapalı, V_test = 0) (Ali)
% Hız döngüsü yanal hareketten etkilenmediği için hız profili tam senaryodakiyle aynı olmalı.
% Beklenen değerler Python ön hesabından (aynı model: çekiş motoru, direnç, hız PI, hız kuralı, Rate Limiter).
V_test = 0;                                   % EPS'ye gerilim verilmez (direksiyon kapalı)
out = sim('D4_full');
v  = out.Vx_out;  vh = out.v_hedef;  id = out.i_drv;
ara = @(x, tq) interp1(unique_t(x), unique_d(x), tq);
tq  = [2 5 8 10 12 15 20 25 30 35];
bek = [21.021 23.773 20.305 18.534 17.813 17.447 17.332 21.143 24.571 24.948];
vq  = ara(v, tq);  vhq = ara(vh, tq);
fprintf('\n   t (s)   v (m/s)   beklenen   v_hedef\n');
fprintf('   %4g   %7.3f   %7.3f    %7.3f\n', [tq; vq; bek; vhq]);
fprintf('   v_min %.3f m/s (beklenen 17.33), çekiş akımı en fazla %.1f / en az %.1f A (beklenen 392 / -415)\n', ...
        min(v.Data), max(id.Data), min(id.Data));
ok = max(abs(vq - bek)) < 0.1 && abs(min(v.Data) - 17.33) < 0.05 && max(abs(id.Data)) < 600;
if ok, disp('   PASS'), else, disp('   FAIL'), end

function t = unique_t(x), [t, ~] = unique(x.Time); end
function d = unique_d(x), [~, i] = unique(x.Time); d = x.Data(i); end
