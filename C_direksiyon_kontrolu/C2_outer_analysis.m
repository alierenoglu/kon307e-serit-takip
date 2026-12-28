%% C2_outer_analysis.m - Adım 18: dış halka açık çevrim analizi (Ali)
% Plant: delta_ref -> e_L, ideal iç halka (delta = delta_ref), Vx = 20 m/s.
%   e_L = e_y + La*e_psi  (aracın La metre önündeki tahmini yanal sapma)
% Kontrol: delta_ref = -K e_L (sadece P, sonra 19'da PD). Negatif geri besleme, açık çevrim L = K*P(s).
% Soru: La'nın faz payına etkisi ne, hangi La'yı seçmeliyiz?

proje_baslat; A1_bicycle_ss;
klasor = fileparts(mfilename('fullpath'));
P = @(La) ss(A, B(:,1), [0 0 1 La], 0);      % delta -> e_L

%% 1) La'nın etkisi: her La için kesim frekansı 5 rad/s olacak P kazancı, faz payı, kararlılık
wc0 = 5;
fprintf('\n1) La etkisi (P kontrol, kesim frekansı %g rad/s, ideal iç halka)\n', wc0);
fprintf('   La(m)   sıfırlar                       K        faz payı   kapalı çevrim\n');
La_list = [0 5 10 13 15 20];
pm_list = zeros(size(La_list));
for n = 1:numel(La_list)
    Pn = P(La_list(n));
    K = 1/abs(evalfr(Pn, 1j*wc0));
    [~, pm_list(n)] = margin(K*Pn);
    z = zero(Pn);
    if isstable(feedback(K*Pn, 1)), kc = 'kararlı'; else, kc = 'KARARSIZ'; end
    fprintf('   %-5g   %-28s   %.4f   %6.1f°     %s\n', La_list(n), mat2str(round(z.', 3)), K, pm_list(n), kc);
end
fprintf('   Plant kutupları: %s (orijinde çift integratör)\n', mat2str(round(eig(A).', 4)));

%% 2) Seçilen La ile analiz
La = ctrlS.La; K = ctrlS.Kp_o;      % K: 19. adımdaki PD'nin P kazancı
L = K*P(La);
[~, Pm, ~, Wcp] = margin(L);
[Gm_dB, Wcg] = kazanc_payi(L);
fprintf('\n2) La = %g m (ileri bakma süresi %.2f s), K = %g\n', La, La/Vx, K);
fprintf('   Faz payı %.1f° (%.2f rad/s), kazanç payı %s\n', Pm, Wcp, ...
        ternary(isinf(Gm_dB), 'sonsuz (w > 0''da faz -180°''yi kesmiyor)', sprintf('%.1f dB', Gm_dB)));
fprintf('   Kapalı çevrim kutupları: %s\n', mat2str(round(pole(feedback(L, 1)).', 3)));
ok = pm_list(1) < 0 && Pm >= 45;
if ok, fprintf('   PASS (La = 0 ile P kontrol yetmiyor, La = %g ile faz payı >= 45°)\n', La), else, disp('   FAIL'), end

%% 3) Grafikler: root locus (La = 0 ve seçilen La), Bode ve Nyquist (seçilen La ve K)
k = logspace(-3, 1, 3000);
figure('Position', [100 100 1000 450]);
for n = 1:2
    La_n = [0 La]; La_n = La_n(n);
    subplot(1,2,n); [r, ~] = rlocus(P(La_n), k);
    hl = plot(real(r).', imag(r).', 'b-'); hold on; grid on;
    hp = plot(real(pole(P(La_n))), imag(pole(P(La_n))), 'kx', 'MarkerSize', 9, 'LineWidth', 1.5);
    hz = plot(real(zero(P(La_n))), imag(zero(P(La_n))), 'ko', 'MarkerSize', 8, 'LineWidth', 1.5);
    pk = pole(feedback(K*P(La_n), 1));
    hk = plot(real(pk), imag(pk), 'rs', 'MarkerSize', 9, 'MarkerFaceColor', 'r');
    xline(0, 'k-'); axis([-15 5 -15 15]);
    xlabel('Reel eksen (1/s)'); ylabel('Sanal eksen (1/s)');
    title(sprintf('Root locus, L_a = %g m', La_n));
    legend([hl(1) hp(1) hz(1) hk(1)], {'kök yer eğrisi', 'kutup', 'sıfır', sprintf('K = %g', K)}, 'Location', 'southwest');
end
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'C2_rlocus.png'));

w = logspace(-1, 2, 3000);
[m, p] = bode(L, w); m = 20*log10(squeeze(m)); p = squeeze(p);
H = squeeze(freqresp(L, w));
figure('Position', [150 150 1000 450]);
subplot(2,2,1); semilogx(w, m, 'LineWidth', 1.5); grid on; hold on; yline(0, 'k:'); xline(Wcp, 'r--');
ylabel('|L| (dB)'); title(sprintf('Bode, L_a = %g m, K = %g: faz payı %.1f°', La, K, Pm));
subplot(2,2,3); semilogx(w, p, 'LineWidth', 1.5); grid on; hold on; yline(-180, 'k:'); xline(Wcp, 'r--');
ylabel('Faz (°)'); xlabel('\omega (rad/s)');
subplot(2,2,[2 4]); plot(real(H), imag(H), 'b-', real(H), -imag(H), 'b--', 'LineWidth', 1.2); hold on; grid on;
plot(-1, 0, 'r+', 'MarkerSize', 12, 'LineWidth', 2); th = linspace(0, 2*pi, 200); plot(cos(th), sin(th), 'k:');
axis equal; axis([-3 1 -2.5 2.5]); xlabel('Re L(j\omega)'); ylabel('Im L(j\omega)');
title('Nyquist (yakın görünüm), -1 noktası kırmızı');
for ax = findall(gcf, 'Type', 'axes')', ax.Toolbar.Visible = 'off'; end
exportgraphics(gcf, fullfile(klasor, '..', 'rapor', 'sekiller', 'C2_outer_analysis.png'));
save(fullfile(klasor, 'C2_outer_analysis.mat'), 'La_list', 'pm_list', 'La', 'K', 'Gm_dB', 'Pm', 'Wcp');

function [gm_dB, wg] = kazanc_payi(L)
% Yukarı yönlü kazanç payı, sadece w > 0 kesişimleri. (margin() orijindeki çift integratörü
% w = 0'da faz kesişimi sayıp Gm = 0 döndürüyor; o anlamlı değil.)
S = allmargin(L);
k = S.GMFrequency > 1e-3 & S.GainMargin > 1;
if any(k)
    g = S.GainMargin(k); w = S.GMFrequency(k); [gm, i] = min(g); gm_dB = 20*log10(gm); wg = w(i);
else
    gm_dB = Inf; wg = NaN;
end
end

function c = ternary(kosul, a, b)
if kosul, c = a; else, c = b; end
end
