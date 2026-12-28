%% C3_build.m - C3_cascade.slx modelini kurar (adım 20, Ali). Bir kez çalıştırılır.
% Gerçek kol : dış halka (e_L -> delta_ref) + iç halka (delta_ref -> V_eps, ±12 V) + EPS (Ks_sa) + araç
% İdeal kol  : aynı dış halka, ama delta = delta_ref (iç halka mükemmel kabul edilir)
% Araç: A1_bicycle_ss.m'deki durum uzayı, çıkış olarak sadece e_y ve e_psi (doğrudan geçiş yok).
% Kazançlar ctrlS.* değişkenlerinden okunur (C3_gecici_kazanc.m veya 16-19. adımın ctrl_steer_prm.m'si).

proje_baslat; A1_bicycle_ss; C3_gecici_kazanc;
mdl   = 'C3_cascade';
dosya = fullfile(fileparts(mfilename('fullpath')), [mdl '.slx']);
if bdIsLoaded(mdl), close_system(mdl, 0); end
if isfile(dosya), error('%s zaten var. Yeniden kurmak için önce o dosyayı silin.', dosya); end

new_system(mdl); open_system(mdl);
set_param(mdl, 'StopTime','6', 'Solver','ode23t', 'MaxStep','1e-3');
set_param(mdl, 'InitFcn', ['run(fullfile(fileparts(get_param(bdroot,''FileName'')),''..'',''proje_baslat.m'')); ' ...
                           'A1_bicycle_ss; C3_gecici_kazanc; if ~exist(''ey0'',''var''), ey0 = 0.5; end']);
ey0 = 0.5;

b = @(lib, ad, x, y, w, h, varargin) add_block(lib, [mdl '/' ad], 'Position', [x y x+w y+h], varargin{:});
L = @(a, c) add_line(mdl, a, c, 'autorouting', 'on');
ss_ayar = {'A','sys_bike.A', 'B','sys_bike.B', 'C','sys_bike.C(3:4,:)', 'D','zeros(2,3)'};
pid_dis = {'P','ctrlS.Kp_o', 'I','ctrlS.Ki_o', 'D','ctrlS.Kd_o', 'N','ctrlS.N_o', ...
           'InitialConditionForFilter','-ey0*ctrlS.Kd_o'};   % türev filtresi e(0)'dan başlar: t=0'da sıçrama olmaz
tw = {'SaveFormat','Timeseries'};

for kol = 1:2                                % 1: gerçek iç halka, 2: ideal iç halka
    if kol == 1, s = ''; y0 = 0; else, s = '_ideal'; y0 = 320; end
    b('simulink/Sources/Constant',        ['sifir' s],  40, y0+170, 30, 30, 'Value','0');
    b('simulink/Signal Routing/Mux',      ['u' s],     700, y0+ 60,  5, 90, 'Inputs','3');
    b('simulink/Continuous/State-Space',  ['arac' s],  760, y0+ 85, 90, 40, ss_ayar{:}, 'InitialCondition','[0;0;ey0;0]');
    b('simulink/Signal Routing/Demux',    ['y' s],     890, y0+ 80,  5, 50, 'Outputs','2');
    b('simulink/Math Operations/Gain',    ['La' s],    940, y0+200, 50, 30, 'Gain','ctrlS.La');
    b('simulink/Math Operations/Sum',     ['eL' s],   1030, y0+150, 25, 25, 'Inputs','++');
    b('simulink/Math Operations/Gain',    ['eksi' s],   90, y0+ 95, 40, 30, 'Gain','-1');
    b('simulink/Continuous/PID Controller', ['PID_dis' s], 170, y0+90, 70, 40, pid_dis{:});
    b('simulink/Sinks/To Workspace',      ['ey' s],   1100, y0+ 40, 70, 30, 'VariableName',['ey' s], tw{:});

    L(['sifir' s '/1'], ['u' s '/2']);   L(['sifir' s '/1'], ['u' s '/3']);
    L(['u' s '/1'], ['arac' s '/1']);    L(['arac' s '/1'], ['y' s '/1']);
    L(['y' s '/2'], ['La' s '/1']);      L(['y' s '/1'], ['eL' s '/1']);   L(['La' s '/1'], ['eL' s '/2']);
    L(['eL' s '/1'], ['eksi' s '/1']);   L(['eksi' s '/1'], ['PID_dis' s '/1']);
    L(['y' s '/1'], ['ey' s '/1']);
end

% Gerçek kolun iç halkası: 2DOF PID (türev ölçüm üzerinden, c = 0), ±12 V doyum + anti-windup
b('simulink/Continuous/PID Controller (2DOF)', 'PID_ic', 300, 85, 80, 50, ...
  'P','ctrlS.Kp_i', 'I','ctrlS.Ki_i', 'D','ctrlS.Kd_i', 'N','ctrlS.N_i', 'b','1', 'c','0', ...
  'LimitOutput','on', 'UpperSaturationLimit','epsP.Vmax', 'LowerSaturationLimit','-epsP.Vmax', 'AntiWindupMode','clamping');
b('simulink/Continuous/Transfer Fcn', 'EPS', 450, 90, 160, 40, 'Numerator','epsP.Kt*epsP.g', ...
  'Denominator','conv([epsP.L epsP.R],[epsP.Jeq epsP.Beq epsP.Ks_sa]) + [0 0 epsP.Kt^2 0]');
b('simulink/Sinks/To Workspace', 'delta', 650, 230, 70, 30, 'VariableName','delta', tw{:});
b('simulink/Sinks/To Workspace', 'V_eps', 450, 230, 70, 30, 'VariableName','V_eps', tw{:});
b('simulink/Sinks/To Workspace', 'delta_ideal', 650, 550, 90, 30, 'VariableName','delta_ideal', tw{:});

L('PID_dis/1', 'PID_ic/1');   L('PID_ic/1', 'EPS/1');   L('EPS/1', 'PID_ic/2');
L('EPS/1', 'u/1');            L('EPS/1', 'delta/1');    L('PID_ic/1', 'V_eps/1');
L('PID_dis_ideal/1', 'u_ideal/1');                       L('PID_dis_ideal/1', 'delta_ideal/1');

save_system(mdl, dosya);
fprintf('%s kuruldu ve kaydedildi: %s\n', mdl, dosya);
