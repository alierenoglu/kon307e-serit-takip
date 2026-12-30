%% B2_drive_test.m - Adım 14: çekiş motoru (Simscape) duran araca 50 V basamak
% Beklenen (Python): akım tepesi 166.5 A, v(10 s) = 4.011 m/s, v(30 s) = 6.007 m/s, v(60 s) = 6.291 m/s
if ~exist('veh','var'), proje_baslat; end
kok = fileparts(fileparts(mfilename('fullpath')));
V_test = 50;
out = sim('B2_drive');
t_v = out.v_out.Time;  v = out.v_out.Data(:);
t_i = out.i_out.Time;  i = out.i_out.Data(:);
[ip, k] = max(i);
fprintf('Akım tepesi %.1f A (t = %.4f s) | v(10 s) %.3f | v(30 s) %.3f | v(60 s) %.3f m/s\n', ...
        ip, t_i(k), interp1(t_v,v,10), interp1(t_v,v,30), interp1(t_v,v,60));
if abs(interp1(t_v,v,30) - 6.007) < 0.01 && abs(ip - 166.5) < 1, disp('PASS'), else, disp('FAIL'), end

figure('Position', [100 100 800 550]);
subplot(2,1,1); plot(t_v, v, 'LineWidth', 1.5); grid on; ylabel('Speed (m/s)');
title('Traction motor (Simscape) + vehicle: 50 V step from standstill');
subplot(2,1,2); plot(t_i, i, 'LineWidth', 1.5); grid on; ylabel('Motor current (A)'); xlabel('Time (s)');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(kok, 'rapor', 'sekiller', 'B2_drive_50V.png'));
