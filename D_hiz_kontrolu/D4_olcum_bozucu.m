%% D4_olcum_bozucu.m - D4_full'a bozucu ve ölçüm gürültüsü girişleri ekler (adım 29-30, Ali). Bir kez çalışır.
% Varsayılan değerlerin hepsi 0 (ve filtre çok hızlı), yani eklenince diğer testlerin sonucu değişmez.
%   egim      [-]    yol eğimi (0.05 = %5), çekişe karşı m g sin(atan(egim))         -> direnc bloğu
%   v_ruzgar  [m/s]  karşıdan rüzgar, hava direncinde v yerine v + v_ruzgar         -> direnc bloğu
%   sicrama_t, sicrama_m  [s], [m]  e_y ölçümüne t = sicrama_t anında sicrama_m kadar sıçrama
%   sig_ey [m], sig_epsi [rad], sig_v [m/s]  ölçüm gürültüsü standart sapması (Band-Limited White Noise, 0.01 s)
%   tau_f  [s]  e_y ve e_psi ölçümüne birinci dereceden alçak geçiren filtre 1/(tau_f s + 1)
% (Yan rüzgar ve yanal yol eğimi için mevcut F_d Constant bloğu kullanılır.)
mdl = 'D4_full';
load_system(fullfile(fileparts(mfilename('fullpath')), [mdl '.slx']));
if getSimulinkBlockHandle([mdl '/filtre_ey']) > 0, return, end

% 1) Boyuna: eğim ve rüzgar, direnc bloğuna
set_param([mdl '/p'], 'Value', '[veh.rho veh.Cd veh.A veh.fr veh.m veh.g v_ruzgar egim]');
ch = sfroot().find('-isa', 'Stateflow.EMChart', 'Path', [mdl '/direnc']);
ch.Script = sprintf(['function F_direnc = fcn(v, p)\n' ...
    '%% p = [rho Cd A fr m g v_ruzgar egim]\n' ...
    'rho = p(1); Cd = p(2); A = p(3); fr = p(4); m = p(5); g = p(6); vw = p(7); egim = p(8);\n' ...
    'F_hava = 0.5*rho*Cd*A*(v + vw)*abs(v + vw);   %% hava direnci (karşıdan rüzgar vw)\n' ...
    'F_yuv  = fr*m*g*tanh(10*v);                  %% yuvarlanma direnci\n' ...
    'F_egim = m*g*sin(atan(egim));                %% yokuş (egim = tan(açı))\n' ...
    'F_direnc = F_hava + F_yuv + F_egim;\n']);

% 2) Yanal ölçüm yolu: e_y ve e_psi ölçümüne sıçrama, gürültü ve filtre
for b = {'eL', 'La'}
    ph = get_param([mdl '/' b{1}], 'PortHandles');  delete_line(get_param(ph.Inport(1), 'Line'));
end
p0 = get_param([mdl '/x_ayir'], 'Position');  X = p0(1);  Y = p0(2) + 300;
ekle = @(lib, ad, dx, dy, w, h, varargin) add_block(lib, [mdl '/' ad], 'Position', [X+dx Y+dy X+dx+w Y+dy+h], varargin{:});
bag  = @(a, c) add_line(mdl, a, c, 'autorouting', 'on');
ekle('simulink/Sources/Step', 'ey_sicrama', 0, 0, 30, 30, 'Time', 'sicrama_t', 'Before', '0', 'After', 'sicrama_m');
ekle('simulink/Sources/Band-Limited White Noise', 'gur_ey', 0, 50, 40, 30, 'Cov', 'sig_ey^2*0.01', 'Ts', '0.01', 'seed', '23341');
ekle('simulink/Sources/Band-Limited White Noise', 'gur_epsi', 0, 150, 40, 30, 'Cov', 'sig_epsi^2*0.01', 'Ts', '0.01', 'seed', '23342');
ekle('simulink/Math Operations/Sum', 'ey_olc', 100, 20, 30, 40, 'Inputs', '+++');
ekle('simulink/Math Operations/Sum', 'epsi_olc', 100, 130, 30, 30, 'Inputs', '++');
ekle('simulink/Continuous/Transfer Fcn', 'filtre_ey', 170, 25, 80, 30, 'Numerator', '1', 'Denominator', '[tau_f 1]');
ekle('simulink/Continuous/Transfer Fcn', 'filtre_epsi', 170, 130, 80, 30, 'Numerator', '1', 'Denominator', '[tau_f 1]');
bag('x_ayir/3', 'ey_olc/1');  bag('ey_sicrama/1', 'ey_olc/2');  bag('gur_ey/1', 'ey_olc/3');
bag('ey_olc/1', 'filtre_ey/1');  bag('filtre_ey/1', 'eL/1');
bag('x_ayir/4', 'epsi_olc/1');  bag('gur_epsi/1', 'epsi_olc/2');
bag('epsi_olc/1', 'filtre_epsi/1');  bag('filtre_epsi/1', 'La/1');

% 3) Hız ölçümüne gürültü: v_olçülen = v + n  ->  hata = v_hedef - v - n
set_param([mdl '/hiz_hatasi'], 'Inputs', '+--');
p1 = get_param([mdl '/hiz_hatasi'], 'Position');
add_block('simulink/Sources/Band-Limited White Noise', [mdl '/gur_v'], 'Position', p1 + [-80 60 -50 70], ...
          'Cov', 'sig_v^2*0.01', 'Ts', '0.01', 'seed', '23343');
bag('gur_v/1', 'hiz_hatasi/3');

% 4) Varsayılan değerler (InitFcn), her biri '; ' ile ayrılarak
v0 = {'v_ruzgar','0'; 'egim','0'; 'sicrama_t','1'; 'sicrama_m','0'; 'sig_ey','0'; 'sig_epsi','0'; 'sig_v','0'; 'tau_f','1e-4'};
ek = '';
for k = 1:size(v0, 1), ek = [ek sprintf('; if ~exist(''%s'',''var''), %s = %s; end', v0{k,1}, v0{k,1}, v0{k,2})]; end %#ok<AGROW>
set_param(mdl, 'InitFcn', [get_param(mdl, 'InitFcn') ek]);
for k = 1:size(v0, 1), assignin('base', v0{k,1}, str2double(v0{k,2})); end
set_param(mdl, 'SimulationCommand', 'update');
save_system(mdl, [], 'OverwriteIfChangedOnDisk', true);
disp('D4_full: eğim, rüzgar, e_y sıçraması, ölçüm gürültüsü ve filtre girişleri eklendi (varsayılanlar 0).');
