# Güncel durum ve ekip yapay zekalarına not

> Bu dosya ekipteki herkesin kullandığı yapay zekalar (ChatGPT, Gemini, Claude...) için. Her oturumun başında okunur. Son güncelleme: 28 Aralık 2026.

## Ne bitti, ne hazır

| Ne | Dosya | Durum |
| --- | --- | --- |
| Parametreler | `00_parametreler/vehicle_prm.m`, `eps_prm.m`, `drive_prm.m` | Hazır, `proje_baslat` yükler |
| Yanal araç modeli (bisiklet + şerit hatası) | `A_arac_modeli/A1_bicycle_ss.m`, `A1_bicycle.slx` | Doğrulandı: kutuplar 0, 0, −7.5426 ± 5.1265j |
| Boyuna model + birleşik araç | `A2_longitudinal.slx`, `A_vehicle.slx` | Doğrulandı |
| EPS motoru, Simscape (motor, dişli, kolon, kremayer) | `B_simscape_motorlar/B1_eps.slx` | Doğrulandı: yüksüz 12 V'ta ω = 162.9 rad/s, yüklü 1 V'ta δ = 3.135° |
| EPS + araç birleşik model | `main.slx` | Doğrulandı: 20 m/s'de 1 V → δ = 0.5085°, r = 0.035 rad/s (çekiş motoru henüz yok, F_cekis sabit) |
| Yol profili ve hız kuralı | `D_hiz_kontrolu/D2_road.m`, `yol_profili.mat`, `D3_speed_rule.m`, `00_parametreler/yol_prm.m` | Doğrulandı: R = 150 m viraj, viraj hızı 17.32 m/s |

Bu dosyaları açıp okumak, kendi scriptinde kullanmak serbest. Değiştirmek gerekiyorsa sahibine söylenir (`CALISMA.md` 3. bölüm).

## Hemen başlanabilecek işler

- **Adım 13 (EPS transfer fonksiyonu):** `B1_eps.slx` hazır, sadece çalıştırılıp transfer fonksiyonuyla karşılaştırılacak.

- **Adım 14 (çekiş motoru) artık Ali'de.** Burakhan'ın 21. adımı (hız PI) bunu bekliyor, ama o bitene kadar `A2_longitudinal` ile başlanabilir. Arayüz değişmiyor: giriş `u_gaz` [V] ve `Vx`, çıkış `F_cekis` [N].
- **Adım 16-19 (direksiyon kontrolü):** İç halka plant'ının formülü `gorev_detaylari.md` "Ortak modeller" bölümünde. Dış halka için `A1_bicycle_ss.m` çalıştırılınca `sys_bike` hazır olur.
- **Adım 21 (hız PI):** Çekiş motoru bitmeden de `A2_longitudinal` ile başlanabilir.
- **Adım 29a, 30a:** Hız döngüsü hazır olunca, direksiyon döngüsünü beklemeden yapılabilir.

## Notlar

- **Her oturum GitHub'a gönderilerek biter.** `ilerleme/<ad>.md` güncellenir, sonra push yapılır. Yapay zekanın yazma izni yoksa öğrenciye terminal komutlarını ver (`ortak_kurallar.md`, "İlerlemeyi kaydetme").

- **13. adım yeniden tanımlandı:** Burakhan'ın eski `B1_build.m` taslağı kullanılmıyor, repoya girmeyecek. 13. adım sıfırdan, kısa bir script: transfer fonksiyonunu türet, hazır `B1_eps.slx` modelini çalıştır, ikisini aynı grafikte karşılaştır.
- **Foundation dışı blok yok.** Örneğin `Simple Gear` yerine `Gear Box`, `Rack & Pinion` yerine `Wheel and Axle` (`B1_eps.slx`'te nasıl kullanıldığına bakılabilir).
- **İşaret kuralı:** `delta > 0` sola direksiyon, `kappa > 0` sola viraj, `e_y > 0` araç şerit ortasının solunda.
- Başka bir yapay zekanın yazdığı bir şey bu repodaki doğrulanmış sonuçlarla çelişirse repo esas alınır. Şüphe varsa öğrenciye "bunu Ali'ye sor" de.
