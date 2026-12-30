%% D4_build.m - Adım 24: D4_full.slx'e hız ve direksiyon kontrolünü ekler (Ali)
% Ön koşul: D4_full.slx'te yol blokları (s, kappa_yol, s_ileri, kappa_ileri, abs_simdi, abs_ileri, kappa_eff) elle kuruldu.
% Bu script: hız kuralı + hız sınırlayıcı + hız PI (u_gaz Constant yerine) ve
%            e_L + dış PD + eğrilik ileri beslemesi + iç 2DOF PID (V_komut Step yerine) ekler. Bir kez çalıştırılır.
mdl = 'D4_full';
load_system(fullfile(fileparts(mfilename('fullpath')), [mdl '.slx']));
proje_baslat;
set_param([mdl '/kappa_ileri'], 'ExtrapMethod', 'Clip');   % 24.2'de Linear kalmıştı

% Daha önce eklenmiş olabilecek blokları temizle (script iki kez çalışırsa da sorun olmasın)
yeni = {'hiz_kurali','q_hiz','hiz_sinirlayici','hiz_hatasi','hiz_PI','v_hedef_out','u_gaz_out', ...
        'x_ayir','La','eL','eksi','dis_PD','ileri_besleme','q_ff','delta_ref','ic_PID', ...
        'delta_ref_out','V_eps_out','kappa_out','term1','term2','u_gaz','V_komut'};
for n = 1:numel(yeni)
    b = [mdl '/' yeni{n}];
    if getSimulinkBlockHandle(b) > 0
        lh = get_param(b, 'LineHandles'); lh = [lh.Inport lh.Outport]; for h = lh(lh > 0), delete_line(h); end
        delete_block(b);
    end
end
% V_PS ve cekis_motoru girişinde kopuk hat kaldıysa sil
for p = {'V_PS', 'cekis_motoru'}
    lh = get_param([mdl '/' p{1}], 'LineHandles'); lh = lh.Inport;
    for h = lh(lh > 0), if get_param(h, 'SrcBlockHandle') < 0, delete_line(h); end, end
end

ekle = @(lib, ad, x, y, w, h, varargin) add_block(lib, [mdl '/' ad], 'Position', [x y x+w y+h], varargin{:});
bag  = @(a, c) add_line(mdl, a, c, 'autorouting', 'on');
tw   = {'SaveFormat', 'Timeseries'};

%% Hız döngüsü (alt sağ, y ~ 1700)
X = 1400; Y = 1700;
ekle('simulink/User-Defined Functions/MATLAB Function', 'hiz_kurali', X+150, Y, 90, 50);
ekle('simulink/Sources/Constant', 'q_hiz', X, Y+60, 120, 30, 'Value', '[yolP.v_set yolP.a_max]');
ekle('simulink/Discontinuities/Rate Limiter', 'hiz_sinirlayici', X+300, Y+5, 50, 40, ...
     'RisingSlewLimit', 'yolP.a_hiz', 'FallingSlewLimit', '-Inf', 'InitialCondition', 'veh.Vx0');
ekle('simulink/Math Operations/Sum', 'hiz_hatasi', X+400, Y+10, 30, 30, 'Inputs', '+-');
ekle('simulink/Continuous/PID Controller', 'hiz_PI', X+480, Y, 90, 50, 'Controller', 'PI', ...
     'P', 'ctrlV.Kp', 'I', 'ctrlV.Ki', 'InitialConditionForIntegrator', 'ctrlV.u0', 'LimitOutput', 'on', ...
     'UpperSaturationLimit', 'drv.V', 'LowerSaturationLimit', '-drv.V', 'AntiWindupMode', 'clamping');
ekle('simulink/Sinks/To Workspace', 'v_hedef_out', X+400, Y+90, 80, 30, 'VariableName', 'v_hedef', tw{:});
ekle('simulink/Sinks/To Workspace', 'u_gaz_out', X+620, Y+90, 80, 30, 'VariableName', 'u_gaz', tw{:});
sf = sfroot;
ch = sf.find('-isa', 'Stateflow.EMChart', 'Path', [mdl '/hiz_kurali']);
ch.Script = sprintf(['function v_hedef = fcn(kappa_eff, q)\n' ...
    '%% Hız kuralı (adım 23): virajda yanal ivme a_max''ı geçmesin. q = [v_set a_max]\n' ...
    'v_set = q(1);  a_max = q(2);\n' ...
    'v_hedef = min(v_set, sqrt(a_max / max(kappa_eff, 1e-6)));\n']);

bag('kappa_eff/1', 'hiz_kurali/1');   bag('q_hiz/1', 'hiz_kurali/2');
bag('hiz_kurali/1', 'hiz_sinirlayici/1');
bag('hiz_sinirlayici/1', 'hiz_hatasi/1');   bag('hiz_sinirlayici/1', 'v_hedef_out/1');
bag('v/1', 'hiz_hatasi/2');
bag('hiz_hatasi/1', 'hiz_PI/1');
bag('hiz_PI/1', 'cekis_motoru/2');   bag('hiz_PI/1', 'u_gaz_out/1');

%% Direksiyon (alt sağ, y ~ 1900)
Y = 1900;
ekle('simulink/Signal Routing/Demux', 'x_ayir', X, Y, 5, 80, 'Outputs', '4');
ekle('simulink/Sinks/Terminator', 'term1', X+40, Y-10, 20, 20);
ekle('simulink/Sinks/Terminator', 'term2', X+40, Y+15, 20, 20);
ekle('simulink/Math Operations/Gain', 'La', X+60, Y+60, 50, 30, 'Gain', 'ctrlS.La');
ekle('simulink/Math Operations/Sum', 'eL', X+150, Y+40, 30, 30, 'Inputs', '++');
ekle('simulink/Math Operations/Gain', 'eksi', X+210, Y+40, 40, 30, 'Gain', '-1');
ekle('simulink/Continuous/PID Controller', 'dis_PD', X+280, Y+30, 90, 50, ...
     'P', 'ctrlS.Kp_o', 'I', 'ctrlS.Ki_o', 'D', 'ctrlS.Kd_o', 'N', 'ctrlS.N_o');
ekle('simulink/User-Defined Functions/MATLAB Function', 'ileri_besleme', X+280, Y+120, 100, 70);
ekle('simulink/Sources/Constant', 'q_ff', X+100, Y+170, 140, 30, 'Value', '[ctrlS.La ctrlS.Kp_o ff_acik]');
ekle('simulink/Math Operations/Sum', 'delta_ref', X+420, Y+60, 30, 30, 'Inputs', '++');
ekle('simulink/Continuous/PID Controller (2DOF)', 'ic_PID', X+500, Y+50, 100, 60, ...
     'P', 'ctrlS.Kp_i', 'I', 'ctrlS.Ki_i', 'D', 'ctrlS.Kd_i', 'N', 'ctrlS.N_i', 'b', '1', 'c', '0', ...
     'LimitOutput', 'on', 'UpperSaturationLimit', 'epsP.Vmax', 'LowerSaturationLimit', '-epsP.Vmax', ...
     'AntiWindupMode', 'clamping');
ekle('simulink/Sinks/To Workspace', 'delta_ref_out', X+500, Y+150, 90, 30, 'VariableName', 'delta_ref', tw{:});
ekle('simulink/Sinks/To Workspace', 'V_eps_out', X+660, Y+150, 80, 30, 'VariableName', 'V_eps', tw{:});
ekle('simulink/Sinks/To Workspace', 'kappa_out', X+150, Y+230, 80, 30, 'VariableName', 'kappa', tw{:});
ch = sf.find('-isa', 'Stateflow.EMChart', 'Path', [mdl '/ileri_besleme']);
ch.Script = sprintf(['function delta_ff = fcn(kappa, Vx, p, q)\n' ...
    '%% Eğrilik ileri beslemesi: virajı dönmek için gereken kalıcı teker açısı (bisiklet modeli, sürekli hal).\n' ...
    '%% p = [m Iz lf lr Cf Cr], q = [La Kp_o ff_acik]\n' ...
    'm = p(1); Iz = p(2); lf = p(3); lr = p(4); Cf = p(5); Cr = p(6);\n' ...
    'La = q(1); Kp = q(2); acik = q(3);\n' ...
    'Vx  = max(Vx, 1);\n' ...
    'a11 = -(Cf+Cr)/(m*Vx);          a12 = -Vx - (lf*Cf - lr*Cr)/(m*Vx);\n' ...
    'a21 = -(lf*Cf - lr*Cr)/(Iz*Vx); a22 = -(lf^2*Cf + lr^2*Cr)/(Iz*Vx);\n' ...
    'b1  = Cf/m;  b2 = lf*Cf/Iz;\n' ...
    'r = Vx*kappa;                                  %% sürekli virajda dönüş hızı\n' ...
    'z = [a11 b1; a21 b2] \\ (-[a12; a22]*r);        %% z = [v_y; delta], v_y'' = r'' = 0 için\n' ...
    'e_psi = -z(1)/Vx;                              %% e_y = 0 iken kalıcı yön hatası\n' ...
    'delta_ff = acik*(z(2) + Kp*La*e_psi);          %% PD''nin sürekli haldeki katkısını da telafi eder\n']);

bag('x/1', 'x_ayir/1');
bag('x_ayir/1', 'term1/1');   bag('x_ayir/2', 'term2/1');
bag('x_ayir/3', 'eL/1');   bag('x_ayir/4', 'La/1');   bag('La/1', 'eL/2');
bag('eL/1', 'eksi/1');   bag('eksi/1', 'dis_PD/1');   bag('dis_PD/1', 'delta_ref/1');
bag('kappa_yol/1', 'ileri_besleme/1');   bag('v/1', 'ileri_besleme/2');
bag('p_yanal/1', 'ileri_besleme/3');     bag('q_ff/1', 'ileri_besleme/4');
bag('ileri_besleme/1', 'delta_ref/2');
bag('delta_ref/1', 'ic_PID/1');   bag('NL_ters/1', 'ic_PID/2');
bag('ic_PID/1', 'V_PS/1');
bag('delta_ref/1', 'delta_ref_out/1');   bag('ic_PID/1', 'V_eps_out/1');   bag('kappa_yol/1', 'kappa_out/1');

%% InitFcn: ileri besleme anahtarı (varsayılan açık)
ifn = get_param(mdl, 'InitFcn');
if ~contains(ifn, 'ff_acik'), set_param(mdl, 'InitFcn', [ifn ' if ~exist(''ff_acik'',''var''), ff_acik = 1; end']); end
ff_acik = 1;
set_param(mdl, 'SimulationCommand', 'update');
save_system(mdl);
fprintf('D4_full kuruldu: hız döngüsü + direksiyon (dış PD + ileri besleme + iç 2DOF PID). Test: D4_full_test\n');
