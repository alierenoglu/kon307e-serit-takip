%% E6_noise.m - Adım 30: ölçüm gürültüsü ve alçak geçiren filtre, tam model D4_full, düz yol, 20 m/s (Ali)
% 30a: hız ölçümüne gürültü (std 0.1 m/s) -> u_gaz'a etkisi.
% 30b: e_y (std 0.02 m) ve e_psi (std 0.002 rad) ölçümüne gürültü; filtresiz ve 1/(0.04 s + 1) filtreli.
% Filtre kesimi 25 rad/s: dış halka kesim frekansının (5.3 rad/s) ~5 katı. Faz payı 59.8° -> 48.3° (>= 45°),
% kazanç payı 13.1 -> 9.1 dB. tau_f = 0.08 s'de faz payı 39° olurdu (ölçüt altı).
% Beklenen (Python, rastgele: ±%20 oynayabilir): filtresiz V_eps RMS ~8 V (sık sık 12 V doyum), delta RMS ~0.11°,
%   e_y RMS ~8 mm; filtreli V_eps RMS ~2.0 V, delta RMS ~0.08°, e_y RMS ~3 mm. Hız gürültüsü: u_gaz RMS ~3.0 V, v RMS ~5 mm/s.
D4_olcum_bozucu;
proje_baslat;
klasor = fileparts(mfilename('fullpath'));
mdl = 'D4_full';
yolF.s = [0; 2000];  yolF.kappa = [0; 0];
yolE = yolP;  yolE.v_set = veh.Vx0;
rms_ = @(x) sqrt(mean((x - mean(x)).^2));

% 30a: hız gürültüsü
in = Simulink.SimulationInput(mdl);
in = in.setModelParameter('StopTime', '20').setVariable('yol', yolF).setVariable('yolP', yolE).setVariable('sig_v', 0.1);
o = sim(in);  ta = (0:0.01:20)';  ua = al(o.u_gaz,1,ta);  va = al(o.Vx_out,1,ta);  k = ta > 2;
fprintf('\n30a hız gürültüsü (std 0.1 m/s): u_gaz RMS %.2f V (beklenen ~3.0), v RMS %.4f m/s (~0.005)\n', rms_(ua(k)), rms_(va(k)));

% 30b: yanal ölçüm gürültüsü, filtresiz ve filtreli
tb = (0:0.005:10)';  B = cell(2,1);  tau = [1e-4 0.04];
for n = 1:2
    in = Simulink.SimulationInput(mdl);
    in = in.setModelParameter('StopTime', '10').setVariable('yol', yolF).setVariable('yolP', yolE);
    in = in.setVariable('sig_ey', 0.02).setVariable('sig_epsi', 0.002).setVariable('tau_f', tau(n));
    o = sim(in);
    B{n} = struct('ey', al(o.x_out,3,tb), 'd', rad2deg(al(o.delta_out,1,tb)), 'V', al(o.V_eps,1,tb));
    k = tb > 1;
    fprintf('30b tau_f = %-6g: e_y RMS %.1f mm, delta RMS %.3f°, V_eps RMS %.2f V (en fazla %.1f V)\n', ...
            tau(n), 1e3*rms_(B{n}.ey(k)), rms_(B{n}.d(k)), rms_(B{n}.V(k)), max(abs(B{n}.V(k))));
end
k = tb > 1;
ok = rms_(B{2}.V(k)) < 0.5*rms_(B{1}.V(k)) && rms_(B{2}.ey(k)) < rms_(B{1}.ey(k));
if ok, disp('PASS (filtre motor gerilimindeki gürültüyü en az yarıya indiriyor, e_y de iyileşiyor)'), else, disp('FAIL'), end

figure('Position', [100 80 900 700]);
subplot(3,1,1); plot(tb, 1e3*B{1}.ey, tb, 1e3*B{2}.ey, 'LineWidth', 1.1); grid on; ylabel('e_y (mm)');
legend('no filter', 'low-pass filter, \tau_f = 0.04 s', 'Location', 'northeast');
title('Measurement noise on e_y (0.02 m) and e_\psi (0.002 rad), 20 m/s straight road');
subplot(3,1,2); plot(tb, B{1}.V, tb, B{2}.V, 'LineWidth', 1.1); grid on; ylabel('V_{eps} (V)');
subplot(3,1,3); plot(ta, ua, 'LineWidth', 1.1); grid on; ylabel('u_{drive} (V)'); xlabel('Time (s)');
legend('speed sensor noise 0.1 m/s', 'Location', 'northeast');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'E6_noise.png'));
save(fullfile(klasor, 'E6_noise.mat'), 'B', 'tb', 'ta', 'ua', 'va', 'tau');

function y = al(x, k, t)
if isa(x, 'timeseries'), T = x.Time; D = squeeze(x.Data); else, T = x.time; D = squeeze(x.signals.values); end
if size(D, 1) ~= numel(T), D = D.'; end
[T, i] = unique(T);  y = interp1(T, D(i, k), t);
end
