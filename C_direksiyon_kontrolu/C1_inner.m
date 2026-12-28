%% C1_inner.m - Adım 16: iç halka (teker açısı) kontrolcüsü, root locus ile (Ali)
% Plant: EPS motoru + kolon + kremayer; lastiğin geri itmesi Ks_sa yayı olarak (araç sürerken).
%   G(s) = delta(s)/V(s) = Kt*g / ( (L s + R)(Jeq s^2 + Beq s + Ks_sa) + Kt^2 s )
% Kontrolcü: 2DOF PID (Simulink "PID Controller (2DOF)", b = 1, c = 0):
%   V = Kp*(dref - d) + Ki/s*(dref - d) - Kd*N*s/(s+N)*d     (türev sadece ölçümden)
% Root locus: PID'nin şekli sabit (sıfırlar -z1, -z2), değişen tek şey Kd:
%   Kp + Ki/s + Kd N s/(s+N) = Kd * [ (z1+z2) + z1 z2/s + N s/(s+N) ]
% Filtresiz PID'de sıfırlar tam -z1, -z2 olurdu; N = 100 filtresiyle gerçek sıfırlar -4.03 ve -22.2.
% Ölçüt (1° basamak): aşım <= %10, yerleşme (%2) <= 0.5 s, kalıcı hata 0, |V| <= 12 V (doyumsuz).

proje_baslat;
klasor = fileparts(mfilename('fullpath'));
s = tf('s');

%% 1) Plant
G = eps_plant(epsP, 1, 1, 1, 1);
fprintf('\n1) Plant kutupları (1/s):\n'); disp(pole(G));
fprintf('   DC kazanç: %.4f °/V -> 12 V ile en fazla %.2f° (5° basamak doyumsuz yapılamaz)\n', ...
        rad2deg(dcgain(G)), rad2deg(dcgain(G))*epsP.Vmax);

%% 2) Tasarım: sıfırlar ve kazanç
z1 = 4; z2 = 30; Nf = 100;    % sıfırlar: -4 (integral etkisi), -30 (türev etkisi); türev filtresi 100 rad/s
Kd = 17;
Kp = Kd*(z1+z2); Ki = Kd*z1*z2;
sekil = (z1+z2) + z1*z2/s + Nf*s/(s+Nf);
if abs(Kp-ctrlS.Kp_i)>1e-9 || abs(Ki-ctrlS.Ki_i)>1e-9 || abs(Kd-ctrlS.Kd_i)>1e-9 || Nf~=ctrlS.N_i
    warning('ctrl_steer_prm.m içindeki iç halka kazançları bu tasarımla aynı değil!');
end
fprintf('\n2) Seçilen kazançlar: Kp = %g, Ki = %g, Kd = %g, N = %g\n', Kp, Ki, Kd, Nf);

%% 3) Kazanç seçimi: root locus'ta zeta ~ 0.7 olan aralıktan birkaç aday
ref = deg2rad(1);
t = (0:1e-4:1)';
[a, b, c, d] = ndgrid([0.9 1.1]);      % ±%10: Kt, R, J, Ks (lastik sertliği)
fprintf('\n3) Aday kazançlar (1° basamak; "rob" = ±%%10 Kt, R, J, Ks için 16 durumun en kötüsü)\n');
fprintf('   Kd     zeta    wn(rad/s)  aşım%%   yerleşme(s)  |V|max   | rob aşım%%  rob yerleşme  rob |V|max\n');
for Kd_aday = [14 15 16 17]
    pk = pole(feedback(Kd_aday*sekil*G, 1));
    [zt, wn] = baskin(pk);
    [os, ts, um] = basamak(G, Kd_aday*(z1+z2), Kd_aday*z1*z2, Kd_aday, Nf, ref, t);
    R = zeros(numel(a), 3);
    for n = 1:numel(a)
        [R(n,1), R(n,2), R(n,3)] = basamak(eps_plant(epsP, a(n), b(n), c(n), d(n)), ...
                                           Kd_aday*(z1+z2), Kd_aday*z1*z2, Kd_aday, Nf, ref, t);
    end
    fprintf('   %-5g  %.3f   %6.1f     %5.2f    %6.3f      %5.2f    |   %5.1f      %6.3f       %5.2f\n', ...
            Kd_aday, zt, wn, os, ts, um, max(R(:,1)), max(R(:,2)), max(R(:,3)));
end

%% 4) Seçilen tasarımın sonucu
pk = pole(feedback(Kd*sekil*G, 1));
fprintf('\n4) Kapalı çevrim kutupları (Kd = %g):\n', Kd); disp(pk);
[os, ts, um, y, u] = basamak(G, Kp, Ki, Kd, Nf, ref, t);
yss = y(end)/ref;
fprintf('   1° basamak: aşım %.2f %%, yerleşme %.3f s, son değer %.4f°, |V|max %.2f V\n', os, ts, rad2deg(y(end)), um);
ok = os <= 10 && ts <= 0.5 && abs(yss-1) < 1e-3 && um <= epsP.Vmax;
if ok, disp('   PASS'), else, disp('   FAIL'), end

%% 5) Grafikler
[r, ~] = rlocus(sekil*G, logspace(-1, 3, 4000));
figure('Position', [100 100 700 520]);
hl = plot(real(r).', imag(r).', 'b-', 'LineWidth', 1); hold on; grid on;
hp = plot(real(pole(sekil*G)), imag(pole(sekil*G)), 'kx', 'MarkerSize', 9, 'LineWidth', 1.5);
hz = plot(real(zero(sekil*G)), imag(zero(sekil*G)), 'ko', 'MarkerSize', 8, 'LineWidth', 1.5);
cz = tan(acos(0.7)) * 80;
hd = plot([0 -80], [0 cz], 'k--', [0 -80], [0 -cz], 'k--');
hk = plot(real(pk), imag(pk), 'rs', 'MarkerSize', 10, 'MarkerFaceColor', 'r');
axis([-80 5 -60 60]); xlabel('Reel eksen (1/s)'); ylabel('Sanal eksen (1/s)');
title(sprintf('İç halka root locus (değişen: K_d), seçilen K_d = %g', Kd));
legend([hl(1) hp(1) hz(1) hd(1) hk(1)], {'kök yer eğrisi', 'açık çevrim kutbu', 'açık çevrim sıfırı', ...
       '\zeta = 0.7', 'seçilen kutuplar'}, 'Location', 'southwest');
araccubugu_kapat(gcf);
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'C1_rlocus.png'));

figure('Position', [820 100 700 520]);
subplot(2,1,1); plot(t, rad2deg(y), 'LineWidth', 1.5); hold on; grid on;
yline([0.98 1.02], 'k:'); ylabel('\delta (derece)');
title(sprintf('İç halka, 1° basamak: aşım %.1f %%, yerleşme %.2f s', os, ts));
subplot(2,1,2); plot(t, u, 'LineWidth', 1.5); grid on; ylabel('V_{eps} (V)'); xlabel('Zaman (s)');
araccubugu_kapat(gcf);
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'C1_inner.png'));
save(fullfile(klasor, 'C1_inner.mat'), 'G', 'Kp', 'Ki', 'Kd', 'Nf', 'pk', 't', 'y', 'u');

%% --- yardımcı fonksiyonlar ---
function G = eps_plant(epsP, kKt, kR, kJ, kKs)
% EPS transfer fonksiyonu; k* çarpanlarıyla parametreler değiştirilebilir (1 = nominal).
Kt = epsP.Kt*kKt;
G = tf(Kt*epsP.g, conv([epsP.L epsP.R*kR], [epsP.Jeq*kJ epsP.Beq epsP.Ks_sa*kKs]) + [0 0 Kt^2 0]);
end

function [os, ts, um, y, u] = basamak(G, Kp, Ki, Kd, Nf, ref, t)
% 2DOF PID (b = 1, c = 0) ile ref büyüklüğünde basamak: aşım [%], %2 yerleşme [s], |V|max [V].
s = tf('s');
Cr  = Kp + Ki/s;                     % referans yolu
Cfb = Kp + Ki/s + Kd*Nf*s/(s+Nf);    % ölçüm yolu
y = step(minreal(G*Cr/(1 + G*Cfb), 1e-6)*ref, t);
u = step(minreal(Cr/(1 + G*Cfb), 1e-6)*ref, t);
os = max(0, (max(y) - ref)/ref*100);
dis = find(abs(y - ref) > 0.02*ref, 1, 'last');
if isempty(dis), ts = 0; else, ts = t(dis); end
um = max(abs(u));
end

function araccubugu_kapat(f)
% Kaydedilen resimde eksen araç çubuğu (yakınlaştırma simgeleri) görünmesin.
for ax = findall(f, 'Type', 'axes')'
    ax.Toolbar.Visible = 'off';
end
end

function [zt, wn] = baskin(p)
% Sanal eksene en yakın karmaşık kutup çiftinin sönüm oranı ve doğal frekansı.
c = p(abs(imag(p)) > 1e-6);
[~, i] = min(abs(real(c)));
wn = abs(c(i)); zt = -real(c(i))/wn;
end
