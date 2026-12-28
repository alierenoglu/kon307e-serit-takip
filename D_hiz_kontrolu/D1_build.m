function D1_build
% Yalnız ilk çalıştırmada B2 kopyasını kur. Orijinal modele yazılmaz.
folder=fileparts(mfilename('fullpath'));
model='D1_motor_copy';
dest=fullfile(folder,'D1_speed.slx');
assert(~isfile(dest) && ~bdIsLoaded('D1_speed') && ~bdIsLoaded(model),'D1_speed zaten var veya açık.');
src=fullfile(fileparts(folder),'B_simscape_motorlar','B2_drive.slx');
tmp=tempname; mkdir(tmp);
copyfile(src,fullfile(tmp,[model '.slx']));
load_system(fullfile(tmp,[model '.slx']));
guard=onCleanup(@() finish(model,tmp));
set_param(model,'StartTime','-ctrlV.pre','StopTime','ctrlV.tEnd','Solver','ode23t','RelTol','1e-6',...
    'MaxStep','0.01','ReturnWorkspaceOutputs','on');
set_param([model '/v'],'InitialCondition','veh.Vx0');
delete_line(model,'V_komut/1','cekis_motoru/2');
delete_block([model '/V_komut']);
set_param([model '/cekis_motoru'],'Position',[1020 670 1170 780]);
add_block('simulink/Sources/Step',[model '/v_hedef'],'Time','ctrlV.tStep',...
    'Before','veh.Vx0','After','yolP.v_set','Position',[115 705 155 735]);
piPath=[model '/Hiz_PI'];
add_block('built-in/Subsystem',piPath,'Position',[485 690 665 790]);
b=@(lib,name,pos,varargin) add_block(['simulink/' lib],[piPath '/' name],'Position',pos,varargin{:});
b('Ports & Subsystems/In1','v_hedef',[30 85 60 105],'Port','1');
b('Ports & Subsystems/In1','Vx',[30 150 60 170],'Port','2');
b('Math Operations/Sum','Hata',[105 85 135 115],'Inputs','+-','IconShape','rectangular');
b('Continuous/PID Controller','PI',[205 70 340 130],...
    'Controller','PI','Form','Parallel','P','ctrlV.Kp','I','ctrlV.Ki',...
    'InitialConditionForIntegrator','ctrlV.u0','LimitOutput','on',...
    'UpperSaturationLimit','drv.V','LowerSaturationLimit','-drv.V',...
    'AntiWindupMode','clamping');
b('Ports & Subsystems/Out1','u_gaz',[410 90 440 110]);
pairs={'v_hedef/1','Hata/1';'Vx/1','Hata/2';'Hata/1','PI/1';'PI/1','u_gaz/1'};
for j=1:size(pairs,1),add_line(piPath,pairs{j,1},pairs{j,2},'autorouting','on');end
add_block('simulink/Sinks/To Workspace',[model '/Gerilim'],'VariableName','u_out',...
    'SaveFormat','Timeseries','Position',[785 825 885 855]);
add_line(model,'v_hedef/1','Hiz_PI/1','autorouting','on');
add_line(model,'v/1','Hiz_PI/2','autorouting','on');
lineH=add_line(model,'Hiz_PI/1','cekis_motoru/2','autorouting','on');
set_param(lineH,'Name','u_gaz');
add_line(model,'Hiz_PI/1','Gerilim/1','autorouting','on');
% Yeniden kurulumda Simscape dönüştürmesi gerekmez, çalışılan sürümde kaydet.
save_system(model,dest);
close_system('D1_speed',0);
end

function finish(model,tmp)
if bdIsLoaded(model),close_system(model,0);end
delete(fullfile(tmp,[model '.slx']));
rmdir(tmp);
end
