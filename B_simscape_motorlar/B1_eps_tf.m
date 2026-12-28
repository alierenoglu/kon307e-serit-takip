% Adım 13. Sıfır başlangıç koşullarında rijit kolon ve viskoz sönüm.
% V=(Ls+R)I+Kt*s*theta, (Jeq*s^2+Beq*s+Ks)*theta=Kt*I.
% İkinci denklemden I çekilip ilkine konur. delta=g*theta olduğundan
% delta/V = g*Kt / ((L*s+R)*(Jeq*s^2+Beq*s+Ks)+Kt^2*s).
if ~exist('veh','var'), proje_baslat; end
if ~exist('epsP','var') || ~isfield(epsP,'Ks_sa'), eps_prm; end
% Pay ve payda katsayıları, s'nin azalan kuvvetleri sırasıyla.
num = epsP.g*epsP.Kt;
den = @(Ks) conv([epsP.L epsP.R],[epsP.Jeq epsP.Beq Ks])+[0 0 epsP.Kt^2 0];
G_rack = struct('num',num,'den',den(epsP.Ks_rack));
G_sa = struct('num',num,'den',den(epsP.Ks_sa));
p_rack = roots(G_rack.den);
p_sa = roots(G_sa.den);
dc_deg = rad2deg(num./[G_rack.den(end), G_sa.den(end)]);
disp('Kutuplar (rack, sa)'); disp([p_rack,p_sa])
fprintf('DC kazançları: %.5f ve %.5f derece/V\n',dc_deg);

V_test = 1; % V, ekip test koşulu
out = sim('B1_eps');
t = out.delta_out.Time(:);
sim_deg = rad2deg(out.delta_out.Data(:));
% Değişken zaman adımlarında basamağı tam 0.1 s gecikmeyle değerlendir.
assert(t(end)>=9-1e-6 && all(isfinite(sim_deg)), 'FAIL: eksik deney verisi');
% Birim basamak için Y(s)=num/(s*D(s)). Basit kutupların katsayıları
% num/(p*D'(p)) ifadesinde D türevi polyder ile bulunur.
tau = max(t-0.1,0);
coef = num./(p_rack.*polyval(polyder(G_rack.den),p_rack));
tf_deg = V_test*(dc_deg(1)+rad2deg(real(exp(tau*p_rack.')*coef)));
err_deg = max(abs(sim_deg-tf_deg));
% Adım 13 referansları. Karmaşık kutupları eşlenik sıradan bağımsız eşleştir.
pr = [-234.92;-18.06;-1.055];
ps = [-234.94;-9.55+5.54i;-9.55-5.54i];
poleErr = max([min(abs(pr-p_rack.'),[],2)./abs(pr); ...
               min(abs(ps-p_sa.'),[],2)./abs(ps)]);
ok = poleErr<=0.005 && err_deg<0.01 && all(abs(dc_deg-[3.135 0.490])<0.001);
fprintf('En büyük kutup hatası %.4f %%, açı farkı %.6f derece\n',100*poleErr,err_deg);
folder = fileparts(mfilename('fullpath'));
fig = figure('Color','w');
plot(t,sim_deg,'LineWidth',2); hold on
plot(t,tf_deg,'--','LineWidth',1.5); grid on
xlabel('Time (s)'); ylabel('Front wheel angle (deg)');
legend('Simscape','Transfer function','Location','southeast');
title('EPS response to a 1 V step');
exportgraphics(fig,fullfile(folder,'..','rapor','sekiller','B1_eps_tf.png'),'Resolution',300);
save(fullfile(folder,'B1_eps_tf.mat'),'G_rack','G_sa','p_rack','p_sa',...
    't','sim_deg','tf_deg','dc_deg','err_deg','poleErr','ok');
assert(ok,'FAIL: Adım 13 toleransı aşıldı');
disp('PASS: Adım 13');
