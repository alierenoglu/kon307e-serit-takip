% D1_speed_test | Adım 21 (Burakhan). Çalıştırma: D1_speed_test  (model D1_speed.slx ile aynı adı taşımasın diye yeniden adlandırıldı)
d1dir=fileparts(which('D1_build'));
if ~exist('veh','var') || ~exist('ctrlV','var'), proje_baslat; end
if ~isfile(fullfile(d1dir,'D1_speed.slx')), D1_build; end
% G(s)=a/(M*s+b), C(s)=Kp+Ki/s. PI sıfırı yavaş kutbu götürür.
% İndirgenmiş T(s)=wc/(s+wc). Gerçek testte L ve W_PS filtresi korunur.
fprintf('Kp=%.6f, Ki=%.6f, başlangıç=%.3f V, teorik Ts=%.3f s\n',...
    ctrlV.Kp,ctrlV.Ki,ctrlV.u0,-log(0.02)/ctrlV.wc);
% Kutup yerleşimi: M*s^2+(b+a*Kp)*s+a*Ki = M*(s+b/M)*(s+wc).
% b hava ve yuvarlanma türevleri, geri EMK ve B içerir.
% Doğrusal modelde L korunur. Simscape ayrıca 1 ms filtre ve v^2 direnci içerir.
t0=ctrlV.tStep; v0=veh.Vx0; vf=yolP.v_set; dv=vf-v0;
sV=tf('s');
Z=drv.L*sV+drv.R;
km=drv.Kt*ctrlV.n;
G=km/(Z*(ctrlV.M*sV+ctrlV.b-km^2/drv.R)+km^2);
C=pid(ctrlV.Kp,ctrlV.Ki);
T=feedback(C*G,1);
U=feedback(C,G);
assert(isstable(T),'FAIL: Kararsız doğrusal model');
tLin=(0:0.01:ctrlV.tEnd-t0)';
vLin=v0+dv*step(T,tLin);
tsLin=stepinfo(vLin-v0,tLin,dv);
i0=(ctrlV.u0-km*v0)/drv.R;
iLin=i0+dv*step((U-km*T)/Z,(0:drv.L/drv.R/20:1)');
peakLin=max(abs(iLin));
fprintf('Doğrusal model: Ts %.3f s, ilk saniye tepe akım %.2f A\n',tsLin.SettlingTime,peakLin);
% Negatif zamanda ön koşu ile motorun iç ayarlarını değiştirmeden dengeye gel.
outV=sim('D1_speed');
tv=outV.v_out.Time(:); v=outV.v_out.Data(:);
v=v(tv>=0); tv=tv(tv>=0);
ti=outV.i_out.Time(:); i=outV.i_out.Data(:);
i=i(ti>=0); ti=ti(ti>=0);
tu=outV.u_out.Time(:); u=outV.u_out.Data(:);
u=u(tu>=0); tu=tu(tu>=0);
assert(dv>0 && tv(end)>=ctrlV.tEnd-1e-6 && all(isfinite([v;i;u])),...
    'FAIL: Eksik veri veya geçersiz basamak.');
idx=tv>=t0; dt=tv(idx)-t0; speed=v(idx);
OS=100*max(0,max(speed)-vf)/dv;
% Son bant ihlalinden sonra ilk örnek. Bant basamak farkının yüzde ikisi.
last=find(abs(speed-vf)>0.02*dv,1,'last');
Ts=0;
if ~isempty(last)
    Ts=Inf;
    if last<numel(dt), Ts=dt(last+1); end
end
ess=max(abs(v(tv>=tv(end)-1)-vf)); % Son 1 s boyunca en büyük hata
imax=max(abs(i)); umax=max(abs(u));
initialError=max(abs(v(tv<t0)-v0));
dvMax=max(abs(speed-interp1(tLin,vLin,dt,'linear','extrap')));
fprintf('En büyük hız farkı %.5f m/s, akım tepe farkı %.3f A\n',dvMax,abs(peakLin-imax));
% Model uyumu: basamağın %1'i ve tepe akımın %2'si.
uyum=dvMax<=0.01*dv && abs(peakLin-imax)<=0.02*peakLin;
if imax>drv.Imax, warning('Akım sınırı aşıldı. Basamak için Kp azaltılmalı.'); end
ok=uyum && initialError<=0.01 && OS<=5 && Ts<=10 && ess<=1e-3 && ...
    imax<=drv.Imax && umax<=drv.V+1e-6;
fprintf('Başlangıç hatası %.5f m/s, aşım %.3f %%, Ts %.4f s\n',initialError,OS,Ts);
fprintf('Son hata %.6f m/s, tepe akım %.2f A, tepe gerilim %.2f V\n',ess,imax,umax);
figV=figure('Color','w','Position',[90 70 900 710]);
tiledlayout(3,1,'TileSpacing','compact');
nexttile; plot(tv,v,'LineWidth',1.6); hold on
plot(tLin+t0,vLin,'--','LineWidth',1.2); stairs([0 t0 tv(end)],[v0 vf vf],'k--'); yline(vf+0.02*dv,':'); yline(vf-0.02*dv,':');
ylabel('Speed (m/s)'); legend('Simscape','Linear model','Reference','Location','southeast'); grid on
title('Vehicle speed tracking with PI control');
nexttile; plot(tu,u,'LineWidth',1.4); yline(drv.V,'r--'); ylabel('Voltage (V)'); grid on
nexttile; plot(ti,i,'LineWidth',1.4); yline(drv.Imax,'r--'); ylabel('Current (A)'); xlabel('Time (s)'); grid on
exportgraphics(figV,fullfile(fileparts(d1dir),'rapor','sekiller','D1_speed.png'),'Resolution',300);
save(fullfile(d1dir,'D1_speed.mat'),'tv','v','ti','i','tu','u','ctrlV','OS','Ts','ess','imax','umax','initialError','v0','vf','ok','vLin','tLin','peakLin','dvMax','tsLin');
assert(ok,'FAIL: Adım 21 ölçütlerini inceleyin.');
disp('PASS: Adım 21');
