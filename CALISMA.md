# Ekip çalışma rehberi

Ekip 5 kişi. Şu an Ali, Burakhan ve Ege çalışıyor, iki kişi daha sonra katılacak. Bu dosya herkesin aynı repoda birbirinin işini bozmadan çalışması için. Yeni gelen herkes önce bunu okusun.

- **Kim neyi yapıyor:** bu dosyanın 3. bölümü. **Ne bitti:** `ilerleme/<ad>.md` dosyaları ve commit geçmişi.
- **Yapay zeka:** [`yapay_zeka/baslangic_promptu.md`](yapay_zeka/baslangic_promptu.md) içindeki mesajı adını yazarak kullandığın yapay zekaya yapıştır. Kurallar [`ortak_kurallar.md`](yapay_zeka/ortak_kurallar.md), her adımın ayrıntısı ve beklenen sonuçları [`gorev_detaylari.md`](yapay_zeka/gorev_detaylari.md) içinde.

## 1. Kurulum (bir kez)

1. GitHub davetini kabul et (e-postana gelir).
2. Terminal (Mac) / Git Bash (Windows):
   ```bash
   cd ~/Desktop
   git clone https://github.com/alierenoglu/kon307e-serit-takip.git
   ```
3. MATLAB **R2024b veya daha yeni** olmalı (modeller R2024b ile kaydedildi, eski sürüm açamaz).
4. MATLAB'da `ver` yaz. Şu üçü listede olmalı: **Simulink, Simscape, Control System Toolbox.**
   - Simscape'in sadece **Foundation Library** bloklarını kullanıyoruz (`fl_lib`). Simscape Electrical, Driveline, Multibody blokları **kullanılmaz**, herkeste yok.
5. MATLAB'da proje klasörüne geç ve şunu çalıştır:
   ```matlab
   cd ~/Desktop/kon307e-serit-takip
   proje_baslat
   ```
   Çıktı: `Proje yolu eklendi, parametreler yüklendi: veh, epsP, drv`

## 2. Her çalışma günü

```bash
git pull                          # 1) işe başlamadan ÖNCE, her seferinde
# 2) MATLAB'da proje_baslat, sonra SADECE kendi dosyalarında çalış
git status                        # 3) neyi değiştirdiğine bak
git add C_direksiyon_kontrolu/C1_inner.m rapor/sekiller/C1_inner_step.png
git commit -m "C16: iç halka root locus tasarımı"
git push                          # 4) gün bitmeden
```

- `git add -A` yerine dosyaları **tek tek** ekle. Başkasının dosyasını yanlışlıkla göndermezsin.
- Commit mesajı aşama harfi + adım numarasıyla başlar (3. bölümdeki numaralar): `B13: ...`, `C16: ...`, `D23: ...`
- `git push` "rejected" derse: önce `git pull`, sonra tekrar `git push`.
- Proje klasörünün içine başka bir proje kopyası, ZIP veya ikinci bir `git clone` koyma.

## 3. Kim hangi adımı yapıyor (en önemli kural)

`.slx` dosyaları Git'te birleştirilemez. İki kişi aynı `.slx`'i değiştirirse biri kaybolur. Bu yüzden **her adımın ve dosyalarının tek sahibi var.** Bir adımın dosyalarını sadece sahibi değiştirir. Başkasının dosyasını açıp okumak serbest, değişiklik gerekiyorsa sahibine söyle.

Adımlar şu an çalışan üç kişiye, olabildiğince birbirinden bağımsız ilerleyecek şekilde dağıtıldı. "Bekler" sütunu, bir adımın başka birinin işini beklediği yerleri gösteriyor. Ekibe sonradan katılanlar açık adımları alır, gerekirse bazı adımlar bölünür. Tablo değişikliklerini Ali yapar.

| Adım | İş | Dosyalar | Sahibi | Bekler |
| --- | --- | --- | --- | --- |
| 1 | Konuyu hocaya onaylatma | – | Ali | Bitti (hoca onayladı) |
| 2 | Toolbox kontrolü (`ver`) | – | Herkes | – |
| 3-12 | Hazırlık, araç modeli, EPS motoru (bitti) | `00_parametreler/vehicle_prm.m`, `eps_prm.m`, `drive_prm.m`, `proje_baslat.m`, `A_*`, `B1_eps.slx` | Ali | – |
| 13 | EPS transfer fonksiyonu türetme + `B1_eps` ile doğrulama grafiği | `B1_eps_tf.m` | Burakhan | Bitti (28 Aralık, PASS) |
| 14 | Çekiş motoru, Simscape | `B2_*` | Ali | – |
| 15 | Motorları araca bağlama | `main.slx` | Ali | – |
| 16-17 | İç halka (teker açısı) tasarımı, Bode | `C1_*`, `00_parametreler/ctrl_steer_prm.m` | Ali | Bitti |
| 18-19 | Dış halka analizi ve PID tasarımı | `C2_*` | Ali | Bitti |
| 20 | İç + dış halka birlikte | `C3_*` | Ali | Bitti (16-19 kazançlarıyla PASS, yerleşme 1.68 s) |
| 21 | Hız PI | `D1_*`, `00_parametreler/ctrl_speed_prm.m` | Burakhan | Bitti (28 Aralık, PASS: Ts 8.92 s, aşım %0, akım 578 A) |
| 22 | Yol profili | `D2_*` | Ali | – |
| 23 | Hedef hız kuralı (MATLAB Function) | `D3_*`, `00_parametreler/yol_prm.m` | Ali | – |
| 24 | Direksiyon + hız tam senaryo | `D4_full.slx` | Ali | Bitti (PASS, |e_y|max 0.010 m) |
| 25 | Senaryo 1: kaymış başlama | `E1_*` | Ali | Bitti (PASS, 1.68 s) |
| 26 | Senaryo 2: şerit değiştirme | `E2_*` | Ali | Bitti (30 Aralık, PASS: \|e_y\| 0.042 m, a_y 0.25 g) |
| 27 | Senaryo 3: viraj + otomatik hız | `E3_*` | Ali | Bitti (PASS) |
| 28 | ±%10 belirsizlik | `E4_*` | Ali | Bitti (30 Aralık, PASS: 17 durumda kararlı, en kötü m+10%/Cf−10% 2.69 s) |
| 29 | Bozucular (a: hız döngüsü, b: direksiyon döngüsü) | `E5_*` | Ali | Bitti (30 Aralık, PASS) |
| 30 | Gürültü + filtre (a: hız, b: direksiyon) | `E6_*` | Ali | Bitti (30 Aralık, PASS: V_eps RMS 7.3 → 2.1 V) |
| 31 | S ve T analizi | `E7_*` | Ali | Bitti (30 Aralık, PASS: \|\|S\|\|∞ 1.49) |
| 32, 34, 36 | Teslim: zip, kaynaklar ve AI beyanı, son kontrol | `rapor/` | Ali | Hepsi |
| 33, 35 | Rapor ve sunum | `rapor/` | Herkes (kendi bölümü) | – |
| 37-38 | Bonus: Kalman filtresi | `F1_*`, `F2_*` | Ali | – |
| 39-41 | Bonus: kazanç programlama, Pacejka, MPC | `F3_*`, `F4_*`, `F5_*` | Açık | – |

Ortak dosyalar (`README.md`, `CALISMA.md`, `proje_baslat.m`, `00_parametreler/vehicle_prm.m`, `eps_prm.m`, `drive_prm.m`) değişecekse önce gruba yazılır. `rapor/ai_kullanim.md` dosyasına herkes kendi satırını ekler.

## 4. Kodlama kuralları

1. **Sayı elle yazılmaz.** Bütün fiziksel değerler `00_parametreler/` içinde. Kodda ve blok ayarlarında değişken adı kullanılır: `epsP.R`, `veh.m`, `drv.Kt`. Böylece ±%10 belirsizlik analizi (adım 28) parametreyi değiştirip modeli yeniden çalıştırabilir.
2. Kontrolcü kazançları ve ayarlar kendi dosyalarında: direksiyon `ctrl_steer_prm.m` içinde `ctrlS.*`, hız `ctrl_speed_prm.m` içinde `ctrlV.*`. Sahipleri yukarıdaki tabloda. `proje_baslat` bunları **otomatik** yükler.
3. Scriptlerde `clear` / `clear all` **yok** (parametreleri siler). `close all` ve `clc` serbest.
4. Her `.slx` modelin **InitFcn**'i parametreleri yükler. Yeni model açınca şunu çalıştır:
   ```matlab
   set_param(bdroot,'InitFcn','run(fullfile(fileparts(get_param(bdroot,''FileName'')),''..'',''proje_baslat.m''));')
   ```
5. Her script tek başına çalışır (Run'a basınca sonucu ve grafiği üretir).
6. **Her test önceden hesaplanmış bir beklenen değerle kıyaslanır** ve sonunda `PASS`/`FAIL` yazdırır. Beklenen değer elle ya da formülle hesaplanır, simülasyonun kendisinden alınmaz.
7. Grafikler `rapor/sekiller/<dosya_adı>.png`, sonuçlar scriptin yanında `<dosya_adı>.mat` olarak kaydedilir. **Rapor İngilizce:** grafik başlıkları, eksen adları ve lejantlar İngilizce yazılır. Simulink blok adları ve kod yorumları Türkçe kalır (raporda blok adları için kısa bir İngilizce karşılık tablosu verilecek).
8. Simscape blokları programla kurulursa portlar **adıyla** bulunur, deneme-yanılmayla kablo bağlanmaz.

## 5. Bloklar arası arayüz (sinyal adları ve birimleri)

Herkes kendi parçasını bu girişler/çıkışlarla yapar. Hepsi sonunda `main.slx` (15. adım) ve `D4_full.slx` (24. adım) içinde birleşir.

| Parça (sahibi) | Girişler | Çıkışlar |
| --- | --- | --- |
| Araç (`A_vehicle`) | `delta` [rad], `kappa` [1/m], `F_d` [N], `F_cekis` [N] | `v_y` [m/s], `r` [rad/s], `e_y` [m], `e_psi` [rad], `a_y` [m/s²], `Vx` [m/s] |
| EPS motoru (`B1_eps`, adım 12) | `V_eps` [V], ±`epsP.Vmax` | `delta` [rad], `i_eps` [A], `w_eps` [rad/s motor] |
| Direksiyon kontrolcüsü (adım 16-20) | `e_y`, `e_psi`, `delta` (ölçülen), `Vx` | `V_eps` [V] |
| Çekiş motoru (`B2_drive`, adım 14) | `u_gaz` [V], ±`drv.V`; `Vx` [m/s] | `F_cekis` [N], `i_drv` [A] |
| Hız kontrolcüsü (adım 21) | `v_hedef` [m/s], `Vx` | `u_gaz` [V] |
| Hız kuralı (adım 23, `yolP`) | `kappa_ileri` [1/m] | `v_hedef` [m/s] |
| Yol profili (`D2_road.m`, adım 22) | yol mesafesi `s` [m] | `kappa(s)`; `yol.s`, `yol.kappa` dizileri `D_hiz_kontrolu/yol_profili.mat` içinde |

İşaret: `kappa > 0` sola viraj, `delta > 0` sola direksiyon, `e_y > 0` araç şerit ortasının solunda.

## 6. İlerleme kaydı ve yapay zeka beyanı

- **Her oturumun sonunda** kendi ilerleme dosyanı (`ilerleme/<adın>.md`) güncelle ve GitHub'a gönder. Yapay zekan repoya yazamıyorsa sana terminal komutlarını verecek (`yapay_zeka/ortak_kurallar.md`, "İlerlemeyi kaydetme"). Bitmeyen iş GitHub'da görünmez, görünmeyen iş de birleştirmede kullanılamaz.

- Bir adımı bitirince ilerleme dosyana "Adım N bitti" yaz, test sonucunu ve dosya adlarını ekle. Ortak tabloyu Ali buradan günceller.
- Ders yapay zekaya izin veriyor ama raporda beyan şart. Her kullanımda `rapor/ai_kullanim.md` dosyasına bir satır ekle.
- **Kaynak uydurmak raporu 0 yapar.** Sadece `kaynaklar/README.md` içindeki doğrulanmış kaynakları kullan. Yeni kaynak eklemeden önce makalenin kendi sayfasından künyeyi kontrol et, yapay zekanın verdiği künyeye güvenme.

## 7. Şu anki durum (27 Aralık akşam)

- **Bitti:** Hazırlık (3-5), araç modeli (6-11), EPS motoru Simscape (12). Hepsi testli: 1° direksiyonda `r = 0.0688 rad/s`; EPS yüksüz 12 V'ta `ω = 162.9 rad/s`, yüklü 1 V'ta `δ = 3.135°`.
- **Bitti (28 Aralık):** 12, 14, 15, 22, 23. `main.slx` tam model (iki motor + araç) çalışıyor.
- **Hemen başlanabilir:** Burakhan 13 ve 21, Ali 16-19 ve 24. Ege çarşamba (30 Aralık) akşamı başlıyor.
- **30 Aralık:** 16-21 ve 24-31 bitti, bütün senaryo ve testler tamam. Kalan: rapor (32-36) ve bonus (37-38).
- Güncel not ve ipuçları: [`yapay_zeka/guncel_durum.md`](yapay_zeka/guncel_durum.md).
