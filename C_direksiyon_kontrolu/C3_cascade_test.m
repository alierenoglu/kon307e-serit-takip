%% C3_cascade_test.m - Adım 20: iç + dış halka birlikte, ideal iç halkayla karşılaştırma (Ali)
% Senaryo: araç 20 m/s'de, şerit ortasının 0.5 m solunda, şeride paralel başlıyor (ey0 = 0.5).
proje_baslat; A1_bicycle_ss; C3_gecici_kazanc; ey0 = 0.5;
klasor = fileparts(mfilename('fullpath'));
load_system(fullfile(klasor, 'C3_cascade'));
out = sim('C3_cascade');

t  = linspace(0, 6, 6001)';
g  = @(x) ara(x, t);                                   % zaman eksenini 0:0.001:6'ya çevir
eyG = g(out.ey);  eyI = g(out.ey_ideal);  dG = rad2deg(g(out.delta));  dI = rad2deg(g(out.delta_ideal));  V = g(out.V_eps);
yer = @(e) t(find(abs(e) > 0.02*ey0, 1, 'last'));      % %2 yerleşme süresi
alt = @(e) max(0, -min(e))/ey0*100;                     % karşı tarafa geçme (aşım) [%]
at  = @(e, x) interp1(t, e, x);

fprintf('            yerleşme   aşım    e_y(1 s)   e_y(2 s)   |delta|max   |V|max\n');
fprintf('Gerçek iç:  %6.2f s  %5.1f%%  %8.4f  %8.4f   %6.2f°     %5.1f V\n', yer(eyG), alt(eyG), at(eyG,1), at(eyG,2), max(abs(dG)), max(abs(V)));
fprintf('İdeal iç :  %6.2f s  %5.1f%%  %8.4f  %8.4f   %6.2f°\n',            yer(eyI), alt(eyI), at(eyI,1), at(eyI,2), max(abs(dI)));

if isfield(ctrlS,'gecici') && ctrlS.gecici
    % Geçici kazançlarla beklenen değerler (Python, doyum ve anti-windup dahil)
    ok = abs(at(eyG,1)-0.1133)<0.003 && abs(at(eyG,2)+0.0407)<0.003 && abs(at(eyI,1)-0.1087)<0.003 ...
      && abs(at(eyI,2)+0.0411)<0.003 && abs(max(abs(dG))-1.98)<0.05;
    fprintf('Geçici kazançlar. Beklenen: gerçek e_y(1)=0.1133, e_y(2)=-0.0407, |delta|max=1.98° | ideal e_y(1)=0.1087, e_y(2)=-0.0411\n');
else
    ok = alt(eyG) <= 10 && yer(eyG) <= 2;               % Sheet 19. adım ölçütü (gerçek iç halkayla)
    fprintf('16-19. adım kazançları. Ölçüt (gerçek iç halka): aşım <= %%10, yerleşme <= 2 s\n');
end
isaret = dG(find(abs(dG) > 0.01, 1)) < 0;          % solda başlayan araç önce sağa (delta < 0) dönmeli
fprintf('İşaret kontrolü (ilk direksiyon hareketi sağa): %s\n', ternary(isaret, 'doğru', 'YANLIŞ'));
ok = ok && isaret;
if ok, disp('PASS'), else, disp('FAIL'), end

figure;
subplot(3,1,1); plot(t, eyG, t, eyI, '--', 'LineWidth',1.5); grid on; ylabel('e_y (m)'); legend('real inner loop','ideal inner loop');
title('Cascade steering control: 0.5 m initial offset, 20 m/s');
subplot(3,1,2); plot(t, dG, t, dI, '--', 'LineWidth',1.5); grid on; ylabel('\delta (deg)');
subplot(3,1,3); plot(t, V, 'LineWidth',1.5); grid on; ylabel('V_{eps} (V)'); xlabel('Time (s)');
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'C3_cascade.png'));
save(fullfile(klasor, 'C3_cascade.mat'), 'out');

function y = ara(ts, t)
% Timeseries'i verilen zamanlara aradeğerler; tekrar eden zaman noktalarını (doyum anları) atar.
[tt, iu] = unique(ts.Time);  d = ts.Data(:);
y = interp1(tt, d(iu), t);
end

function c = ternary(kosul, a, b)
if kosul, c = a; else, c = b; end
end
