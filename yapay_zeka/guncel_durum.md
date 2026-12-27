# Güncel durum ve ekip yapay zekalarına not

> Bu dosya ekipteki herkesin kullandığı yapay zekalar (ChatGPT, Gemini, Claude...) için. Her oturumun başında okunur. Son güncelleme: 27 Aralık 2026 akşam.

## Ne bitti, ne hazır

| Ne | Dosya | Durum |
| --- | --- | --- |
| Parametreler | `00_parametreler/vehicle_prm.m`, `eps_prm.m`, `drive_prm.m` | Hazır, `proje_baslat` yükler |
| Yanal araç modeli (bisiklet + şerit hatası) | `A_arac_modeli/A1_bicycle_ss.m`, `A1_bicycle.slx` | Doğrulandı: kutuplar 0, 0, −7.5426 ± 5.1265j |
| Boyuna model + birleşik araç | `A2_longitudinal.slx`, `A_vehicle.slx` | Doğrulandı |
| EPS motoru, Simscape (motor, dişli, kolon, kremayer) | `B_simscape_motorlar/B1_eps.slx` | Doğrulandı: yüksüz 12 V'ta ω = 162.9 rad/s, yüklü 1 V'ta δ = 3.135° |

Bu dosyaları açıp okumak, kendi scriptinde kullanmak serbest. Değiştirmek gerekiyorsa sahibine söylenir (`CALISMA.md` 3. bölüm).

## Hemen başlanabilecek işler

- **Adım 13 (EPS transfer fonksiyonu):** `B1_eps.slx` hazır, sadece çalıştırılıp transfer fonksiyonuyla karşılaştırılacak.

- **Adım 14 (çekiş motoru):** `B1_eps.slx` iyi bir örnek. Aynı Foundation bloklarıyla (Controlled Voltage Source, Resistor, Inductor, Rotational Electromechanical Converter, Inertia, Rotational Damper) kurulmuş ve test edilmiş. Blok ayarlarına değişken adı yazılmış (`epsP.R` gibi). Çekiş motoru da aynı şekilde `drv.*` ile kurulmalı.
- **Adım 16-19 (direksiyon kontrolü):** İç halka plant'ının formülü `gorev_detaylari.md` "Ortak modeller" bölümünde. Dış halka için `A1_bicycle_ss.m` çalıştırılınca `sys_bike` hazır olur.
- **Adım 21 (hız PI):** Çekiş motoru bitmeden de `A2_longitudinal` ile başlanabilir.
- **Adım 29a, 30a:** Hız döngüsü hazır olunca, direksiyon döngüsünü beklemeden yapılabilir.

## Notlar

- **Her oturum GitHub'a gönderilerek biter.** `ilerleme/<ad>.md` güncellenir, sonra push yapılır. Yapay zekanın yazma izni yoksa öğrenciye terminal komutlarını ver (`ortak_kurallar.md`, "İlerlemeyi kaydetme").

- **13. adım yeniden tanımlandı:** Burakhan'ın eski `B1_build.m` taslağı kullanılmıyor, repoya girmeyecek. 13. adım sıfırdan, kısa bir script: transfer fonksiyonunu türet, hazır `B1_eps.slx` modelini çalıştır, ikisini aynı grafikte karşılaştır.
- **Foundation dışı blok yok.** Örneğin `Simple Gear` yerine `Gear Box`, `Rack & Pinion` yerine `Wheel and Axle` (`B1_eps.slx`'te nasıl kullanıldığına bakılabilir).
- **İşaret kuralı:** `delta > 0` sola direksiyon, `kappa > 0` sola viraj, `e_y > 0` araç şerit ortasının solunda.
- Başka bir yapay zekanın yazdığı bir şey bu repodaki doğrulanmış sonuçlarla çelişirse repo esas alınır. Şüphe varsa öğrenciye "bunu Ali'ye sor" de.
