# İlerleme: Ali

Adımlar: 32, 34, 36, 37-38 (biten: 1, 3-12, 14-20, 22-31) (güncel liste `CALISMA.md` 3. bölümde)

Her oturumun sonunda **en üste** yeni bir giriş ekle. Şablon:

```
## GG.AA.YYYY – Adım N
- Yapılan:
- Test: beklenen ... / çıkan ... → PASS/FAIL
- Sorun / not:
- Sıradaki:
```

---

## 30.12.2026 – Adım 26, 28, 29, 30, 31 bitti (bütün senaryo ve testler tamam)
- **28 (`E4_uncertainty.m`):** 17 durum (nominal, 7 parametre ±%10, iki birleşik durum); ileri besleme nominal değerlerle (`p_ff`, `vehN`). Nominal 1.68 s / %1.4 / 0.0103 m. En kötü m +%10, Cf −%10: senaryo 1'de 2.69 s, %3.1; senaryo 3'te \|e_y\| 0.068 m. m +%10 tek başına 2.41 s, Cf −%10 tek başına 2.41 s. I_z, C_r, R, K_t, J etkisi küçük (1.66-1.74 s, ≤ 0.012 m). Python'la birebir → PASS (her durumda kararlı, aşım ≤ %10, \|e_y\| < 0.1 m).
  - Yorum: m ↑ veya Cf ↓ olunca aracın yanal tepkisi yavaşlıyor, ileri besleme de artık tam doğru değil; aşım %2 bandını geçtiği için yerleşme 2 s ölçütünü aşıyor (3 durum). Aşım hep küçük.
- **31 (`E7_ST.m`):** \|\|S\|\|∞ 1.49 (3.46 dB, 12.0 rad/s), \|\|T\|\|∞ 1.24 (1.89 dB, 2.2 rad/s), T bant genişliği 11.2 rad/s; S(0.1) −57 dB, T(50) −32 dB → PASS (\|\|S\|\|∞ < 2).
- **26 (`E2_lanechange.m`):** 3.5 m, 60 m'de 5. derece polinom şerit değiştirme yol eğriliği olarak verildi (κ_max 0.00559 1/m). İleri beslemeli \|e_y\| 0.0416 m, a_y 2.44 m/s² (0.25 g), \|δ\| 1.89°, Y(12 s) 3.500 m; beslemesiz 0.284 m → PASS. Python 0.0419 m / 2.44 m/s².
  - Not: a_y ilk sürümde v·r ile hesaplanıyordu (0.28 g); geçişte bu yanlış, doğrusu a_y = dv_y/dt + v r. Script düzeltildi.
- **29 (`E5_disturbance.m`, modele `D4_olcum_bozucu.m` ile bozucu girişleri eklendi, varsayılanlar 0):** yokuş %5 v_min 19.336 m/s (t 4.1 s), 0.1 m/s içine 23.7 s, u_gaz en fazla 177 V; karşı rüzgar 5 m/s v_min 19.896; yan rüzgar 1000 N e_y en fazla 0.120, son 0.117 m; yanal eğim 3° son −0.076 m; e_y ölçüm sıçraması 0.2 m → araç gerçekten −0.20 m'ye gidiyor → PASS.
  - Yorum: dış halkada integral yok, sabit yan kuvvet kalıcı e_y bırakıyor (19'da integral 0.5 m testinde yerleşmeyi 2 s üstüne çıkardığı için eklenmedi: ödünleşim). Ölçüm sıçraması gerçek hataya dönüşüyor: kontrolcü sensöre inanıyor.
- **30 (`E6_noise.m`):** hız gürültüsü 0.1 m/s → u_gaz RMS 2.98 V. e_y (0.02 m) ve e_psi (0.002 rad) gürültüsü: filtresiz V_eps RMS 7.32 V (sık sık ±12 V doyum), δ RMS 0.126°, e_y RMS 10.2 mm; τ_f = 0.04 s filtreyle V_eps RMS 2.11 V, δ 0.072°, e_y 1.7 mm → PASS. Filtre faz payını 59.8° → 48.3° düşürüyor (≥ 45°).
- Sıradaki: 36 (bütün şekiller İngilizce tek scriptle), rapor, 32, 34; bonus 37-38.

## 30.12.2026 – Adım 27 bitti
- Yapılan: `E_senaryolar_testler/E3_curve.m`, D4_full_test sonuçları yol mesafesine göre (κ, v ve v_hedef, a_y ≈ v·r, e_y ileri beslemeli/beslemesiz).
- Test: v(200 m) beklenen 19.06 / çıkan 19.18, v(250 m) 17.83 / 17.87, viraj içinde en az 17.33 / 17.33 m/s; a_y en fazla 2.16 / 2.19 m/s² (s ≈ 252 m, viraj girişi); |e_y| 0.0101 / 0.0103 m (ileri beslemesiz 0.360 m) → PASS. Yol 35.6 s'de bitiyor.
- Yorum: hız kuralı virajdan ~75 m önce yavaşlatmaya başlıyor; viraj girişinde hız döngüsünün gecikmesi yüzünden a_y kısa süre a_max'ın %10 üstüne çıkıyor; viraj içinde a_y = a_max.
- Sıradaki: 28.

## 30.12.2026 – Adım 25 bitti
- Yapılan: `E_senaryolar_testler/E1_offset.m`. Tam model (D4_full, Simscape EPS + çekiş + bütün kontrolcüler), 0.5 m sol kayma, sabit 20 m/s. Model değiştirilmeden `Simulink.SimulationInput` ile başlangıç koşulu, dış PD filtre başlangıcı, StopTime 4 s ve yolP.v_set = 20 verildi.
- Test: yerleşme beklenen 1.67 / çıkan 1.68 s, aşım 1.35 / 1.4 %, delta en az −2.12°, V_eps başta −12 V doyumda → PASS. Basit modelle (C3_cascade, EPS transfer fonksiyonu) 1.68 s / %1.3 idi: tasarım tam fiziksel modelde de aynı çalışıyor.
- Sıradaki: 27 (senaryo 3 yorumu, D4_full_test sonucu), 28 (±%10 belirsizlik).

## 30.12.2026 – Adım 24 bitti
- Yapılan: `D_hiz_kontrolu/D4_full.slx` (`main.slx` kopyası: Simscape EPS + çekiş motoru + araç). Yol blokları elle (s = ∫v dt, kappa_yol, s_ileri, kappa_ileri, |.|, kappa_eff = max(|κ(s)|, |κ(s+100)|)); hız ve direksiyon `D4_build.m` ile: hiz_kurali (MATLAB Function) → hiz_sinirlayici (Rate Limiter, +yolP.a_hiz = 1.5 m/s²) → hiz_PI (ctrlV, ±drv.V) → cekis_motoru; e_L → dis_PD (ctrlS) + ileri_besleme (eğrilik ileri beslemesi, sürekli hal bisiklet modeli) → delta_ref → ic_PID (2DOF, ±12 V) → V_PS.
- Tasarım değişiklikleri (Python ön hesabıyla bulundu): hız kuralı tek ileri nokta yerine kappa_eff kullanıyor (yoksa viraj içinde hızlanıp a_y 3.7 m/s²); viraj çıkışında hedef hız sıçramasın diye Rate Limiter (yoksa çekiş akımı 624 A > 600 A).
- Test (`D4_full_test.m`, 750 m yol, R = 150 m): |e_y|max ileri beslemeli beklenen 0.0101 / çıkan 0.0103 m, beslemesiz 0.359 / 0.360 m; v_min 17.33 / 17.331 m/s; |δ|max 1.83 / 1.837°; |V_eps|max 3.26 / 3.26 V; a_y (v·r) 2.19 m/s² → PASS.
- Not: Rate Limiter'ın başlangıç değeri (veh.Vx0) etkili olmadı, v_hedef t = 0'da 25 m/s; bu yüzden başta 20 → 25 m/s basamağı oluyor ve tepe akım 578 A (Python 392 A, Burakhan'ın 21. adım testiyle aynı durum), sınırın altında. Viraj girişinde a_y 2.19 m/s², a_max'ın %10 üstü (hız döngüsünün gecikmesi).
- Sıradaki: 25 (senaryo 1, 0.5 m kayma, tam modelde), 27 (senaryo 3 = bu test), 28.

## 28.12.2026 – Adım 18, 19 bitti; 20 gerçek kazançlarla tekrarlandı
- 18 (`C2_outer_analysis.m`): ideal iç halka, P kontrol, kesim 5 rad/s. La = 0'da faz payı −21.6°, kapalı çevrim kararsız (çift integratör). La arttıkça faz payı artıyor (5 m 39.5°, 10 m 54.6°, 13 m 58.5°, 20 m 63.1°). Seçilen La = 13 m (ileri bakma 0.65 s); K = 0.09 ile PM 58.6°, GM sonsuz → PASS. Not: `margin` çift integratör yüzünden Gm = 0 (−Inf dB) veriyordu; `allmargin` ile sadece w > 0 kesişimlerine bakılıyor.
- 19 (`C2_outer.m`): PD, Kp_o 0.09, Ki_o 0, Kd_o 0.006, N_o 100. Kd_o = 0'da PM 42.5° (ölçüt altı), 0.009'da kesim 5.80 > 5.73 rad/s; 0.006 seçildi. Gerçek iç halkayla PM 59.8° (ideal 77.2°), GM 13.1 dB, kesim 5.29 rad/s < wb/5 → PASS. Ki_o > 0 yerleşmeyi 2 s'nin üstüne çıkarıyor; virajdaki kalıcı hata 24'te eğrilik ileri beslemesiyle.
- La 12'den 13'e çıkarıldı: La = 12'de ideal kolda e_y(2 s) = −0.0097 m, ±0.01 m bandının sınırındaydı.
- 20 (`C3_cascade_test`, Simulink, ±12 V doyum): gerçek iç halka yerleşme beklenen ≈1.68 / çıkan 1.68 s, aşım 1.3 / 1.3 %, e_y(1 s) 0.138 / 0.1383; ideal 1.62 / 1.62 s. İşaret doğru (önce sağa), PASS.
- Sıradaki: 25 (senaryo 1), 24 (tam senaryo, hız PI Burakhan'dan; yoksa geçici).

## 28.12.2026 – Adım 17 bitti
- Yapılan: `C1_inner_bode.m`, iç halka kapalı çevrim Bode'u ($\delta/\delta_{ref}$) ve açık çevrim $L = G\,C_{fb}$ payları.
- Test: bant genişliği beklenen 28.66 / çıkan 28.7 rad/s (4.56 Hz), GM 22.0 / 22.0 dB (145 rad/s), PM 60.5 / 60.5° (27.2 rad/s), rezonans tepesi yok → PASS.
- Not: dış halka bant genişliği en fazla 28.66/5 = 5.73 rad/s olmalı (iç halka ideal sayılabilsin).
- Sıradaki: 18 (dış halka açık çevrim analizi).

## 28.12.2026 – Adım 16 bitti
- Yapılan: `C1_inner.m`, iç halka root locus tasarımı. 2DOF PID (b = 1, c = 0, türev ölçümden). PID sıfırları -4, -30 (N = 100 ile gerçekte -4.03, -22.2), Kd root locus'ta ζ ≈ 0.7 bölgesinden seçildi. Kd = 14 ile 17 arası ζ 0.70-0.715; 17 seçildi çünkü ±%10 Kt, R, J, Ks'de en kötü yerleşme 0.466 s (14'te 0.631 s). Kazançlar `ctrl_steer_prm.m`: Kp_i 578, Ki_i 2040, Kd_i 17, N_i 100.
- Test (1° basamak): aşım beklenen 3.05 / çıkan 3.05 %, yerleşme 0.192 / 0.192 s, |V|max 10.19 / 10.19 V, son değer 1.000° → PASS. Kapalı çevrim kutupları -249.4, -55.1, -22.97 ± 22.45j, -3.52.
- Not: 5° basamak 12 V ile doyumsuz yapılamaz (DC kazanç 0.49 °/V, en fazla 5.88°); dış halka büyük açı isterse doyum + anti-windup devreye girer.
- Sıradaki: 17 (iç halka Bode, bant genişliği).

## 28.12.2026 – Adım 20 (bitti, geçici kazançlarla)
- Yapılan: `C3_cascade.slx`, `C3_build.m` ile komutla kuruldu. İki kol var: gerçek iç halka (2DOF PID, ±12 V doyum + anti-windup, EPS transfer fonksiyonu `Ks_sa` ile) ve ideal iç halka (δ = δ_ref). Dış halka: $e_L = e_y + L_a e_\psi$ → PID → δ_ref. Kazançlar `ctrlS.*`'dan okunuyor. Ege'nin `ctrl_steer_prm.m`'si gelene kadar `C3_gecici_kazanc.m` eksik alanları dolduruyor.
- Test (20 m/s, 0.5 m kaymış başlangıç), `C3_cascade_test.m`: gerçek e_y(1 s) beklenen 0.1133 / çıkan 0.1135 m, e_y(2 s) −0.0407 / −0.0407, |δ|max 1.98 / 1.98°. İdeal e_y(1 s) 0.1087 / 0.1087, e_y(2 s) −0.0411 / −0.0411 → PASS. Yerleşme 2.72 s (ölçüt 2 s, geçici kazançlar sağlamıyor; Ege'nin kazançlarıyla tekrar bakılacak), aşım %8.5, |V|max 12 V (başta kısa süre doyumda).
- Not: 16-19'daki kazançlar gelince `C3_cascade_test` tekrar çalıştırılacak (ölçüt: aşım ≤ %10, yerleşme ≤ 2 s). Model değişmez.
- Sıradaki: 24'ün iskeleti (D4_full, geçici kazançlarla).

## 28.12.2026 – Adım 15 (çekiş kısmı) → Adım 15 bitti
- Yapılan: `B2_drive.slx` içindeki motor `cekis_motoru` subsystem'ine toplandı (girişler `u_gaz`, `Vx`; çıkış `F_cekis`; test sonucu değişmedi, v(30 s) = 6.007). `main.slx`'te sabit `F_cekis` yerine `cekis_motoru` + `u_gaz` sabiti (20 m/s denge gerilimi 146.13 V, parametrelerden hesaplanıyor). Çekiş akımı kaydı `i_drv`.
- Test (EPS 1 V + çekiş 146.13 V, 20 m/s): v(10 s) 19.9998 m/s (başta akım yükselirken 0.0006 m/s düşüp toparlanıyor), δ 0.5085° / 0.5085°, r 0.03499 / 0.03499, çekiş akımı 87.11 / 87.12 A → PASS.
- Adım 15 bitti: tek model (`main.slx`) iki motor gerilimiyle çalışıyor.
- Sıradaki: 24 (tam senaryo, geçici kazançlarla) veya 37 (Kalman).

## 28.12.2026 – Adım 14
- Yapılan: `B_simscape_motorlar/B2_drive.slx`: A2_longitudinal kopyası + Foundation DC motor (değerler `drv.*`). Motor mili Ideal Angular Velocity Source ile araç hızından döndürülüyor ($\omega_m = G V_x / r_w$, `v_to_w`), Ideal Torque Sensor torku ölçüyor, `T_to_F` ile $F_{cekis} = G T / r_w$. `W_PS` girişinde 1 ms birinci derece filtre (hız kaynağı türev istediği için).
- Test (duran araç, 50 V): akım tepesi beklenen 166.5 / çıkan 166.5 A; v(10 s) 4.012 / 4.011, v(30 s) 6.007 / 6.007, v(60 s) 6.291 / 6.291 m/s → PASS.
- Adım 14 bitti. Sıradaki: 15'in çekiş kısmı (motoru `main.slx`'e bağlamak).

## 28.12.2026 – Adım 22 ve 23
- Yapılan: `D_hiz_kontrolu/D2_road.m` (200 m düz, 50 m klotoid geçiş, R = 150 m viraj 150 m, 50 m geçiş, 300 m düz → `yol_profili.mat`). `00_parametreler/yol_prm.m` (yolP: v_set 25 m/s, a_max 2 m/s², L_ileri 100 m). `D3_speed_rule.m` (fonksiyon) ve `D3_speed_rule_test.m`.
- Test: uzunluk 750 m, k_max 1/150, yön değişimi 76.39° → PASS. Hedef hız: 0-124 m 25 m/s, 150-300 m 17.32 m/s, 326 m sonrası 25 m/s → beklenenle aynı, PASS.
- Adım 22 ve 23 bitti. Rate Limiter (ivme sınırı) 24. adımda Simulink'te eklenecek.
- Sıradaki: 37 (Kalman) veya 24'ün iskeleti (geçici kazançlarla).

## 28.12.2026 – Adım 15 (EPS kısmı)
- Yapılan: `main.slx` oluşturuldu (B1_eps kopyası + A_vehicle blokları). Kremayer yayı çıkarıldı; yerine lastik hizalama kuvveti: MATLAB Function `hizalama`, $F_{kremayer} = -(t_p+t_m)F_{yf}/N_L$, Ideal Force Source ile kremayere. Teker açısı (`NL_ters`) araca direksiyon girişi olarak bağlandı, elle verilen `delta` Step bloğu kaldırıldı. Araç 20 m/s'de sabit (F_cekis = 20 m/s'deki toplam direnç).
- Test (1 V, 20 m/s): δ_ss beklenen 0.5085° / çıkan 0.5085°, r_ss 0.03499 / 0.03499 rad/s, i_ss 2.7027 / 2.7027 A, tepe δ(0.6 s) 0.5754 / 0.5754° → PASS.
- Sıradaki: 15'in çekiş motoru kısmı Burakhan'ın 14. adımını bekliyor. Bu arada 22 (yol profili) ve 23 (hız kuralı).

## 27.12.2026 – Adım 12
- Yapılan: `B1_eps.slx` (EPS motoru, Gear Box, kolon, Wheel and Axle, kremayer, sensörler), Foundation blokları, bütün değerler `epsP.*` değişkenleriyle.
- Test: yüksüz 12 V: ω_ss beklenen 162.9 / çıkan 162.9 rad/s, akım tepesi 28.20 / 28.20 A → PASS. Yüklü 1 V: δ(9 s) beklenen 3.1347° / çıkan 3.1347° → PASS.
- Adım 12 bitti.
- Sıradaki: Adım 15 (`main.slx`, EPS'yi araç modeline bağlama).

## 19-20.12.2026 – Adım 3-11
- Repo, parametreler, A1/A2/A_vehicle modelleri. Testler: r_ss = 0.0688 rad/s, v(300 s) = 27.43 m/s → PASS.
