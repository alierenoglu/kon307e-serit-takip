# Ekip çalışma rehberi

Ekip 5 kişi. Şu an Ali, Burakhan ve Ege çalışıyor, iki kişi daha sonra katılacak. Bu dosya herkesin aynı repoda birbirinin işini bozmadan çalışması için. Yeni gelen herkes önce bunu okusun.

- **Görev tablosu (Sheet):** Ali'nin paylaştığı link. Kim neyi yapıyor, ne bitti, orada.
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
- Commit mesajı aşama harfi + Sheet'teki adım numarasıyla başlar: `B13: ...`, `C16: ...`, `D23: ...`
- `git push` "rejected" derse: önce `git pull`, sonra tekrar `git push`.
- Proje klasörünün içine başka bir proje kopyası, ZIP veya ikinci bir `git clone` koyma.

## 3. Kim hangi adımı yapıyor (en önemli kural)

`.slx` dosyaları Git'te birleştirilemez. İki kişi aynı `.slx`'i değiştirirse biri kaybolur. Bu yüzden **her adımın ve dosyalarının tek sahibi var.** Bir adımın dosyalarını sadece sahibi değiştirir. Başkasının dosyasında değişiklik gerekiyorsa sahibine söyle.

Şimdilik sadece ilk adımlar dağıtıldı. **"Açık"** yazan adımlar henüz kimsenin değil. Elindeki adımları bitiren ya da ekibe yeni katılan biri açık bir adımı almak isterse önce Ali'ye haber verir, Ali bu tabloya adını yazar. Ondan sonra başlanır.

| Adım | İş | Dosyalar | Sahibi |
| --- | --- | --- | --- |
| 1 | Konuyu hocaya onaylatma | – | Ali |
| 2 | Toolbox kontrolü (`ver`) | – | Herkes |
| 3-11 | Hazırlık ve araç modeli (bitti) | `00_parametreler/vehicle_prm.m`, `eps_prm.m`, `drive_prm.m`, `proje_baslat.m`, `A_*` | Ali |
| 12 | EPS motoru, Simscape | `B1_eps.slx` | Ali |
| 13 | EPS transfer fonksiyonu, Simscape ile karşılaştırma | `B1_eps_tf.m` | Burakhan |
| 14 | Çekiş motoru, Simscape | `B2_*` | Burakhan |
| 15 | İki motoru araca bağlama | `main.slx` | Ali |
| 16-17 | İç halka (teker açısı) tasarımı, Bode | `C1_*`, `00_parametreler/ctrl_steer_prm.m` | Ege |
| 18-19 | Dış halka analizi ve PID tasarımı | `C2_*` | Ege |
| 20 | İç + dış halka birlikte | `C3_*` | Açık |
| 21 | Hız PI | `D1_*`, `00_parametreler/ctrl_speed_prm.m` | Açık |
| 22 | Yol profili | `D2_*` | Açık |
| 23 | Hedef hız kuralı | `D3_*` | Açık |
| 24 | Direksiyon + hız tam senaryo | `D4_full.slx` | Açık |
| 25 | Senaryo 1: kaymış başlama | `E1_*` | Açık |
| 26 | Senaryo 2: şerit değiştirme | `E2_*` | Açık |
| 27 | Senaryo 3: viraj + otomatik hız | `E3_*` | Açık |
| 28 | ±%10 belirsizlik | `E4_*` | Açık |
| 29 | Bozucular | `E5_*` | Açık |
| 30 | Gürültü + filtre | `E6_*` | Açık |
| 31 | S ve T analizi | `E7_*` | Açık |
| 32-36 | Teslim: zip, rapor, kaynaklar ve AI beyanı, sunum, son kontrol | `rapor/` | Açık (rapor ve sunumda herkes kendi bölümünü yazar) |
| 37-41 | Bonus: Kalman, kazanç programlama, Pacejka, MPC | `F_*` | Açık |

Ortak dosyalar: `README.md`, `CALISMA.md` ve bu tablo Ali'nindir. `rapor/ai_kullanim.md` dosyasına herkes kendi satırını ekler.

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
7. Grafikler `rapor/sekiller/<dosya_adı>.png`, sonuçlar scriptin yanında `<dosya_adı>.mat` olarak kaydedilir.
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
| Hız kuralı (adım 23) | `kappa_ileri` [1/m] | `v_hedef` [m/s] |
| Yol profili (`D2_road.m`, adım 22) | yol mesafesi `s` [m] | `kappa(s)`; `yol.s`, `yol.kappa` dizileri `D_hiz_kontrolu/yol_profili.mat` içinde |

İşaret: `kappa > 0` sola viraj, `delta > 0` sola direksiyon, `e_y > 0` araç şerit ortasının solunda.

## 6. Sheet ve yapay zeka beyanı

- Bir adımı bitirince Sheet'te **Durum**'u "Bitti" yap (erişimin yoksa Ali'ye yaz). "Dosya" sütununa dosya adını yaz.
- Ders yapay zekaya izin veriyor ama raporda beyan şart. Her kullanımda `rapor/ai_kullanim.md` dosyasına bir satır ekle.
- **Kaynak uydurmak raporu 0 yapar.** Sadece `kaynaklar/README.md` içindeki doğrulanmış kaynakları kullan. Yeni kaynak eklemeden önce makalenin kendi sayfasından künyeyi kontrol et, yapay zekanın verdiği künyeye güvenme.

## 7. Şu anki durum (27 Aralık)

- **Bitti:** Hazırlık (adım 3-5), araç modeli A1, A2, A_vehicle (adım 6-11). Hepsi testli: 1° direksiyonda `r = 0.0688 rad/s`, 500 N çekişte `v(300 s) = 27.43 m/s`.
- **Devam:** Adım 12, EPS Simscape modeli (Ali).
- **İlk görevler:** Ali adım 12 ve 15, Burakhan adım 13-14, Ege adım 16-19. Hepsine hemen başlanabilir (iç halka modeli `eps_prm.m` sonunda, dış halka için `A1_bicycle_ss` hazır).
- **Açık adımlar** (20-41) sonra dağıtılacak.
