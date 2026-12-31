%% E4_uncertainty.m - Adım 28: ±%10 parametre belirsizliği, senaryo 1 ve 3, tam model D4_full
% Değişen parametreler: veh.m, veh.Iz, veh.Cf, veh.Cr, epsP.R, epsP.Kt, J (epsP.Jm, epsP.Jc, epsP.Mr birlikte).
% Kontrolcü kazançları ve eğrilik ileri beslemesi NOMİNAL değerlerle kalır (gerçekte aracın parametrelerini tam bilemeyiz).
% Durumlar: nominal + her parametre tek tek ±%10 (14) + en kötü iki birleşim (m ve Cf, Python ön hesabından) = 17 koşu.
% Beklenen (Python): senaryo 1 yerleşme nominal 1.67 s, en kötü 2.69 s (m +%10, Cf -%10), aşım en fazla %3.1;
%                    senaryo 3 |e_y| nominal 0.010 m, en kötü 0.068 m (m +%10, Cf -%10).
% Süre: senaryo 3 koşuları uzun sürer (toplam birkaç dakika).

proje_baslat;
klasor = fileparts(mfilename('fullpath'));
mdl = 'D4_full';  load_system(mdl);

%% İleri besleme nominal araç parametrelerini kullansın (bir kez, modele eklenir)
ifn = get_param(mdl, 'InitFcn');                       % eski sürümün bıraktığı ';' eksiğini düzelt
if contains(ifn, 'end vehN'), set_param(mdl, 'InitFcn', strrep(ifn, 'end vehN', 'end; vehN')); save_system(mdl, [], 'OverwriteIfChangedOnDisk', true); end
if getSimulinkBlockHandle([mdl '/p_ff']) < 0
    ph = get_param([mdl '/ileri_besleme'], 'PortHandles');  delete_line(get_param(ph.Inport(3), 'Line'));
    pos = get_param([mdl '/q_ff'], 'Position');
    add_block('simulink/Sources/Constant', [mdl '/p_ff'], 'Position', pos + [0 60 0 60], ...
              'Value', '[vehN.m vehN.Iz vehN.lf vehN.lr vehN.Cf vehN.Cr]');
    add_line(mdl, 'p_ff/1', 'ileri_besleme/3', 'autorouting', 'on');
    set_param(mdl, 'InitFcn', [get_param(mdl, 'InitFcn') '; vehN = veh;']);
    save_system(mdl, [], 'OverwriteIfChangedOnDisk', true);
    disp('D4_full: ileri besleme artık nominal araç parametrelerini (vehN) kullanıyor.');
end
vehN = veh;

%% Durumlar
ad = {'m', 'Iz', 'Cf', 'Cr', 'R', 'Kt', 'J'};
durum = {struct()};
for k = 1:numel(ad), for f = [0.9 1.1], durum{end+1} = struct(ad{k}, f); end, end %#ok<SAGROW>
durum{end+1} = struct('m', 1.1, 'Cf', 0.9);  durum{end+1} = struct('m', 0.9, 'Cf', 1.1);
N = numel(durum);
S1 = zeros(N, 3);  S3 = zeros(N, 4);  etiket = strings(N, 1);
t1 = (0:1e-3:4)';  t3 = (0:0.01:36)';  EY1 = zeros(numel(t1), N);  EY3 = zeros(numel(t3), N);

for n = 1:N
    c = durum{n};  [vp, ep] = boz(veh, epsP, c);  etiket(n) = yaz(c);
    % Senaryo 1: 0.5 m kayma, 20 m/s, 4 s
    yolE = yolP;  yolE.v_set = veh.Vx0;
    in = Simulink.SimulationInput(mdl);
    in = in.setModelParameter('StopTime', '4');
    in = in.setBlockParameter([mdl '/x'], 'InitialCondition', '[0;0;0.5;0]');
    in = in.setBlockParameter([mdl '/dis_PD'], 'InitialConditionForFilter', '-0.5*ctrlS.Kd_o');
    in = in.setVariable('yolP', yolE).setVariable('veh', vp).setVariable('epsP', ep);
    o = sim(in);
    ey = al(o.x_out, 3, t1);  d = rad2deg(al(o.delta_out, 1, t1));  EY1(:, n) = ey;
    S1(n, :) = [t1(find(abs(ey) > 0.01, 1, 'last')), max(0, -min(ey))/0.5*100, max(abs(d))];
    % Senaryo 3: virajlı yol, otomatik hız
    in = Simulink.SimulationInput(mdl);
    in = in.setVariable('veh', vp).setVariable('epsP', ep);
    o = sim(in);
    ey = al(o.x_out, 3, t3);  v = al(o.Vx_out, 1, t3);  r = al(o.x_out, 2, t3);  i = al(o.i_drv, 1, t3);  EY3(:, n) = ey;
    S3(n, :) = [max(abs(ey)), max(abs(v.*r)), min(v), max(abs(i))];
    fprintf('%2d/%d %-14s | S1: yerleşme %.2f s, aşım %.1f %% | S3: |e_y| %.4f m, a_y %.2f, v_min %.2f\n', ...
            n, N, etiket(n), S1(n,1), S1(n,2), S3(n,1), S3(n,2), S3(n,3));
end

fprintf('\nÖzet: senaryo 1 yerleşme %.2f-%.2f s, aşım en fazla %.1f %% | senaryo 3 |e_y| %.4f-%.4f m, a_y en fazla %.2f m/s^2\n', ...
        min(S1(:,1)), max(S1(:,1)), max(S1(:,2)), min(S3(:,1)), max(S3(:,1)), max(S3(:,2)));
[~, k1] = max(S1(:,1));  [~, k3] = max(S3(:,1));
fprintf('En kötü: senaryo 1 -> %s, senaryo 3 -> %s\n', etiket(k1), etiket(k3));
fprintf('Ölçüt (yerleşme <= 2 s) sağlanmayan durumlar: %s\n', strjoin(etiket(S1(:,1) > 2), ', '));
ok = all(S1(:,2) <= 10) && all(S3(:,1) < 0.1);
if ok, disp('PASS: kararlılık, aşım <= %10 ve virajda |e_y| < 0.1 m (17/17 durum)'), else, disp('FAIL'), end
fprintf('Yerleşme <= 2 s ölçütü: %d/17 durumda sağlanıyor (sağlanmayanlar yukarıda, raporda tartışıldı)\n', sum(S1(:,1) <= 2));

figure('Position', [100 80 950 700]);
subplot(2,1,1); plot(t1, EY1(:, 2:end), 'Color', [0.7 0.7 0.7]); hold on; plot(t1, EY1(:,1), 'b', 'LineWidth', 1.8);
yline([-0.01 0.01], 'k:'); grid on; ylabel('e_y (m)'); xlabel('Time (s)');
title(sprintf('Scenario 1 with \\pm10%% parameters (%d cases): settling %.2f-%.2f s', N, min(S1(:,1)), max(S1(:,1))));
subplot(2,1,2); plot(t3, EY3(:, 2:end), 'Color', [0.7 0.7 0.7]); hold on; plot(t3, EY3(:,1), 'b', 'LineWidth', 1.8);
grid on; ylabel('e_y (m)'); xlabel('Time (s)');
title(sprintf('Scenario 3 with \\pm10%% parameters: max |e_y| %.3f-%.3f m (blue: nominal)', min(S3(:,1)), max(S3(:,1))));
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'E4_uncertainty.png'));
tablo = table(etiket, S1(:,1), S1(:,2), S1(:,3), S3(:,1), S3(:,2), S3(:,3), S3(:,4), 'VariableNames', ...
    {'case', 'S1_settling_s', 'S1_overshoot_pct', 'S1_max_delta_deg', 'S3_max_ey_m', 'S3_max_ay', 'S3_min_v', 'S3_max_i_A'});
save(fullfile(klasor, 'E4_uncertainty.mat'), 'tablo', 'durum', 't1', 't3', 'EY1', 'EY3');
writetable(tablo, fullfile(klasor, 'E4_uncertainty.csv'));

function [vp, ep] = boz(veh, epsP, c)
vp = veh;  ep = epsP;
if isfield(c, 'm'),  vp.m  = veh.m*c.m;   end
if isfield(c, 'Iz'), vp.Iz = veh.Iz*c.Iz; end
if isfield(c, 'Cf'), vp.Cf = veh.Cf*c.Cf; end
if isfield(c, 'Cr'), vp.Cr = veh.Cr*c.Cr; end
if isfield(c, 'R'),  ep.R  = epsP.R*c.R;  end
if isfield(c, 'Kt'), ep.Kt = epsP.Kt*c.Kt; end
if isfield(c, 'J'),  ep.Jm = epsP.Jm*c.J; ep.Jc = epsP.Jc*c.J; ep.Mr = epsP.Mr*c.J; end
end
function s = yaz(c)
f = fieldnames(c);  if isempty(f), s = "nominal"; return, end
s = strjoin(cellfun(@(k) sprintf('%s %+d%%', k, round((c.(k)-1)*100)), f, 'UniformOutput', false), ', ');
s = string(s);
end
function y = al(x, k, t)
if isa(x, 'timeseries'), T = x.Time; D = squeeze(x.Data); else, T = x.time; D = squeeze(x.signals.values); end
if size(D, 1) ~= numel(T), D = D.'; end
[T, i] = unique(T);  y = interp1(T, D(i, k), t);
end
