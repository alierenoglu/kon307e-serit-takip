%% E5_disturbance.m - Adım 29: bozucular, tam model D4_full, düz yol, 20 m/s (Ali)
% 29a (hız döngüsü): %5 yokuş, 5 m/s karşı rüzgar. 29b (direksiyon): 1000 N yan rüzgar, 3° yanal yol eğimi, e_y ölçümünde 0.2 m sıçrama.
% Bozucular t = 0'da başlar (araç dengede, 20 m/s, şerit ortasında); sıçrama t = 1 s'de.
% Beklenen (Python): yokuş v_min 19.34 m/s (t ~ 4.1 s), 0.1 m/s içine dönüş ~23.7 s, u_gaz en fazla 177 V;
%   rüzgar v_min 19.90 m/s; yan rüzgar e_y en fazla 0.120 m, kalıcı 0.117 m; yanal eğim e_y -0.078 m;
%   sıçrama: araç e_y = -0.20 m'ye gider (kontrolcü yanlış ölçüme göre sürer), ~1.6 s'de yerleşir.
D4_olcum_bozucu;                                  % girişler yoksa modele ekler
proje_baslat;
klasor = fileparts(mfilename('fullpath'));
mdl = 'D4_full';
yolF.s = [0; 2000];  yolF.kappa = [0; 0];        % düz yol
yolE = yolP;  yolE.v_set = veh.Vx0;
F_yan = sprintf('%g', -veh.m*veh.g*sin(3*pi/180));
durum = { 'Yokuş %5',                  30, {'egim', 0.05}, '0';
          'Karşı rüzgar 5 m/s',        30, {'v_ruzgar', 5}, '0';
          'Yan rüzgar 1000 N',          6, {}, '1000';
          'Yanal eğim 3°',              6, {}, F_yan;
          'e_y ölçüm sıçraması 0.2 m',  6, {'sicrama_m', 0.2}, '0' };
N = size(durum, 1);  sonuc = cell(N, 1);
for n = 1:N
    in = Simulink.SimulationInput(mdl);
    in = in.setModelParameter('StopTime', num2str(durum{n,2}));
    in = in.setVariable('yol', yolF).setVariable('yolP', yolE);
    in = in.setBlockParameter([mdl '/F_d'], 'Value', durum{n,4});
    vv = durum{n,3};  if ~isempty(vv), in = in.setVariable(vv{1}, vv{2}); end
    o = sim(in);
    t = (0:0.01:durum{n,2})';
    sk = struct('t', t, 'v', al(o.Vx_out,1,t), 'ey', al(o.x_out,3,t), 'd', rad2deg(al(o.delta_out,1,t)), 'u', al(o.u_gaz,1,t));
    sonuc{n} = sk;
    if n <= 2
        j = find(abs(sk.v - veh.Vx0) > 0.1, 1, 'last');  if isempty(j), tr = 0; else, tr = t(j); end
        fprintf('%-26s v_min %.3f m/s (t = %.1f s), 0.1 m/s içine dönüş %.1f s, u_gaz en fazla %.1f V\n', ...
                durum{n,1}, min(sk.v), t(find(sk.v == min(sk.v), 1)), tr, max(sk.u));
    else
        fprintf('%-26s e_y en az %.4f / en fazla %.4f m, son %.4f m, |delta| en fazla %.3f°\n', ...
                durum{n,1}, min(sk.ey), max(sk.ey), sk.ey(end), max(abs(sk.d)));
    end
end
ok = min(sonuc{1}.v) > 19 && max(abs(sonuc{3}.ey)) < 0.3 && abs(sonuc{5}.ey(end) + 0.2) < 0.01;
if ok, disp('PASS (hepsinde kararlı; yokuşta hız toparlanıyor, yan bozucuda e_y < 0.3 m)'), else, disp('FAIL'), end
fprintf('Not: dış halkada integral olmadığı için sabit yan kuvvet (rüzgar, eğim) kalıcı e_y bırakıyor.\n');

figure('Position', [100 80 900 650]);
subplot(2,1,1); hold on; grid on;
for n = 1:2, plot(sonuc{n}.t, sonuc{n}.v, 'LineWidth', 1.4); end
ylabel('Speed (m/s)'); xlabel('Time (s)'); legend('5% uphill grade', '5 m/s headwind', 'Location', 'southeast');
title('Disturbances: speed loop (top) and steering loop (bottom), 20 m/s, straight road');
subplot(2,1,2); hold on; grid on;
for n = 3:5, plot(sonuc{n}.t, sonuc{n}.ey, 'LineWidth', 1.4); end
ylabel('e_y (m)'); xlabel('Time (s)'); legend('1000 N side wind', '3° road bank', '0.2 m e_y sensor jump (t = 1 s)', 'Location', 'southwest');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'E5_disturbance.png'));
save(fullfile(klasor, 'E5_disturbance.mat'), 'sonuc', 'durum');

function y = al(x, k, t)
if isa(x, 'timeseries'), T = x.Time; D = squeeze(x.Data); else, T = x.time; D = squeeze(x.signals.values); end
if size(D, 1) ~= numel(T), D = D.'; end
[T, i] = unique(T);  y = interp1(T, D(i, k), t);
end
