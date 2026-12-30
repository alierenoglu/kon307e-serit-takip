%% tum_sekiller.m - Bütün testleri sırayla çalıştırır, rapordaki bütün şekilleri rapor/sekiller/ içine yeniden üretir.
% Kullanım: MATLAB'da bu klasördeyken  tum_sekiller  yaz. Süre: ~10-15 dk (E4 en uzunu).
% Her script tek başına da çalışır. Sonunda her scriptin PASS/FAIL sonucu tablo olarak yazılır.
cd(fileparts(mfilename('fullpath')));
proje_baslat;
TS_liste = {'A1_tf','A1_step','A1_bode','B1_eps_tf','B2_drive_test','main_test', ...
            'C1_inner','C1_inner_bode','C2_outer_analysis','C2_outer','C3_cascade_test', ...
            'D1_speed_test','D2_road','D3_speed_rule_test','D4_full_test', ...
            'E1_offset','E2_lanechange','E3_curve','E4_uncertainty','E5_disturbance','E6_noise','E7_ST'};
TS_sonuc = strings(numel(TS_liste), 1);
TS_sure  = zeros(numel(TS_liste), 1);
for TS_i = 1:numel(TS_liste)
    close all; bdclose all;
    fprintf('\n========== %d/%d  %s ==========\n', TS_i, numel(TS_liste), TS_liste{TS_i});
    TS_t0 = tic;
    try
        TS_log = evalc('run(TS_liste{TS_i})');
        fprintf('%s', TS_log);
        if contains(TS_log, 'FAIL'), TS_sonuc(TS_i) = "FAIL";
        elseif contains(TS_log, 'PASS'), TS_sonuc(TS_i) = "PASS";
        else, TS_sonuc(TS_i) = "çalıştı"; end
    catch TS_hata
        TS_sonuc(TS_i) = "HATA: " + string(TS_hata.message);
    end
    TS_sure(TS_i) = toc(TS_t0);
    cd(fileparts(mfilename('fullpath')));   % bazı scriptler göreli yol kullanıyor
end
close all;
fprintf('\n========== ÖZET ==========\n');
for TS_i = 1:numel(TS_liste)
    fprintf('%-20s %6.1f s   %s\n', TS_liste{TS_i}, TS_sure(TS_i), TS_sonuc(TS_i));
end
