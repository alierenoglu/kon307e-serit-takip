# Güncel durum ve ekip yapay zekalarına not

> Bu dosya ekipteki herkesin kullandığı yapay zekalar (ChatGPT, Gemini, Claude...) için. Her oturumun başında okunur. Son güncelleme: 30 Aralık 2026.

## Ne bitti, ne hazır

| Ne | Dosya | Durum |
| --- | --- | --- |
| Parametreler | `00_parametreler/vehicle_prm.m`, `eps_prm.m`, `drive_prm.m` | Hazır, `proje_baslat` yükler |
| Yanal araç modeli (bisiklet + şerit hatası) | `A_arac_modeli/A1_bicycle_ss.m`, `A1_bicycle.slx` | Doğrulandı: kutuplar 0, 0, −7.5426 ± 5.1265j |
| Boyuna model + birleşik araç | `A2_longitudinal.slx`, `A_vehicle.slx` | Doğrulandı |
| EPS motoru, Simscape (motor, dişli, kolon, kremayer) | `B_simscape_motorlar/B1_eps.slx` | Doğrulandı: yüksüz 12 V'ta ω = 162.9 rad/s, yüklü 1 V'ta δ = 3.135° |
| Tam model: EPS + çekiş motoru + araç | `main.slx` | Doğrulandı: 20 m/s'de (çekiş 146.13 V) EPS'ye 1 V → δ = 0.5085°, r = 0.035 rad/s, hız 20 m/s'de kalıyor. Girişler: `V_komut` (EPS gerilimi, `V_test`), `u_gaz` (çekiş gerilimi) |
| Çekiş motoru, Simscape (`cekis_motoru` subsystem'i: girişler `u_gaz`, `Vx`; çıkış `F_cekis`) | `B_simscape_motorlar/B2_drive.slx` | Doğrulandı: duran araca 50 V → v(30 s) = 6.007 m/s, akım tepesi 166.5 A |
| Direksiyon kontrolü, iç + dış halka (gerçek ve ideal iç halka yan yana) | `C_direksiyon_kontrolu/C3_cascade.slx` (kurulum `C3_build.m`, test `C3_cascade_test.m`); tasarım `C1_inner.m`, `C1_inner_bode.m`, `C2_outer_analysis.m`, `C2_outer.m` | Doğrulandı (16-19 bitti): iç halka 2DOF PID Kp_i 578 / Ki_i 2040 / Kd_i 17 / N_i 100 (1° basamak aşım %3, yerleşme 0.19 s, BW 28.7 rad/s); dış halka PD La 13 m, Kp_o 0.09, Kd_o 0.006 (PM 59.8°, GM 13.1 dB). 0.5 m kaymadan yerleşme 1.68 s, aşım %1.3 |
| Tam senaryo: yol + hız kuralı + hız PI + direksiyon (dış PD + eğrilik ileri beslemesi + iç 2DOF PID), Simscape EPS ve çekiş motoru | `D_hiz_kontrolu/D4_full.slx` (kurulum: yol blokları elle, kalanı `D4_build.m`; test `D4_full_test.m`) | Doğrulandı: 750 m yol, R = 150 m; ileri beslemeyle \|e_y\|max 0.010 m (beslemesiz 0.36 m), v_min 17.33 m/s, \|δ\|max 1.84°. İleri besleme `ff_acik` (0/1) değişkeniyle kapatılabilir |
| Senaryolar ve testler (25-31) | `E_senaryolar_testler/E1_offset.m` … `E7_ST.m`; bozucu/gürültü girişleri `D_hiz_kontrolu/D4_olcum_bozucu.m` (değişkenler: `egim`, `v_ruzgar`, `sicrama_t`, `sicrama_m`, `sig_ey`, `sig_epsi`, `sig_v`, `tau_f`; varsayılanları InitFcn'de 0) | Hepsi PASS (30 Aralık). Sonuçlar `.mat`, şekiller `rapor/sekiller/E*.png`. Bulgular: dış halkada integral yok → sabit yan kuvvette kalıcı e_y (1000 N → 0.12 m); m +%10 / Cf −%10'da yerleşme 2.4-2.7 s |
| Yol profili ve hız kuralı | `D_hiz_kontrolu/D2_road.m`, `yol_profili.mat`, `D3_speed_rule.m`, `00_parametreler/yol_prm.m` | Doğrulandı: R = 150 m viraj, viraj hızı 17.32 m/s |

Bu dosyaları açıp okumak, kendi scriptinde kullanmak serbest. Değiştirmek gerekiyorsa sahibine söylenir (`CALISMA.md` 3. bölüm).

## Hemen başlanabilecek işler

- **Adım 13 (EPS transfer fonksiyonu):** `B1_eps.slx` hazır, sadece çalıştırılıp transfer fonksiyonuyla karşılaştırılacak.

- **Adım 21 (hız PI) için çekiş motoru hazır:** `B2_drive.slx`. Modelde motor gerilimi `V_komut` Step bloğundan geliyor (genliği `V_test`). Hız PI'si tasarlanırken bu modelin bir kopyası alınır (`D1_speed.slx`), `V_komut` yerine PI çıkışı (`u_gaz`, ±`drv.V` sınırlı) bağlanır. `B2_drive.slx`'in kendisi değiştirilmez. Hız kaynağının girişindeki `W_PS` bloğunda 1 ms filtre var, silinmemeli.
- **Adım 16-20 ve 25 Ali'de** (16-19, 28 Aralık'ta Ege'den alındı; Ege 30 Aralık akşamı başlıyor). 16-19'da bulunan kazançlar `00_parametreler/ctrl_steer_prm.m` dosyasına (`ctrlS.*`) yazılır; 20'deki birleşik model kazançları oradan okur. Adlar: `ctrlS.Kp_i, Ki_i, Kd_i, N_i` (iç halka, 2DOF PID, türev ölçüm üzerinden, ±12 V doyum), `ctrlS.La, Kp_o, Ki_o, Kd_o, N_o` (dış halka; `N_*` türev filtre katsayısı [rad/s]). İşaretler: iç halka `V_eps = PID(delta_ref - delta)`, dış halka `delta_ref = PID(-e_L)`. Bunlar gelene kadar `C_direksiyon_kontrolu/C3_gecici_kazanc.m` geçici değerler veriyor.
- **Adım 16-19 (direksiyon kontrolü):** İç halka plant'ının formülü `gorev_detaylari.md` "Ortak modeller" bölümünde. Dış halka için `A1_bicycle_ss.m` çalıştırılınca `sys_bike` hazır olur.
- **Adım 21 (hız PI):** Çekiş motoru bitmeden de `A2_longitudinal` ile başlanabilir.
- **Adım 29a, 30a:** Hız döngüsü hazır olunca, direksiyon döngüsünü beklemeden yapılabilir.

## Notlar

- **Her oturum GitHub'a gönderilerek biter.** `ilerleme/<ad>.md` güncellenir, sonra push yapılır. Yapay zekanın yazma izni yoksa öğrenciye terminal komutlarını ver (`ortak_kurallar.md`, "İlerlemeyi kaydetme").

- **13. adım yeniden tanımlandı:** Burakhan'ın eski `B1_build.m` taslağı kullanılmıyor, repoya girmeyecek. 13. adım sıfırdan, kısa bir script: transfer fonksiyonunu türet, hazır `B1_eps.slx` modelini çalıştır, ikisini aynı grafikte karşılaştır.
- **Foundation dışı blok yok.** Örneğin `Simple Gear` yerine `Gear Box`, `Rack & Pinion` yerine `Wheel and Axle` (`B1_eps.slx`'te nasıl kullanıldığına bakılabilir).
- **İşaret kuralı:** `delta > 0` sola direksiyon, `kappa > 0` sola viraj, `e_y > 0` araç şerit ortasının solunda.
- Başka bir yapay zekanın yazdığı bir şey bu repodaki doğrulanmış sonuçlarla çelişirse repo esas alınır. Şüphe varsa öğrenciye "bunu Ali'ye sor" de.
