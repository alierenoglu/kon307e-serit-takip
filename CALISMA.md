# Ekip çalışma rehberi

Bu dosya üç kişinin aynı repoda birbirinin işini bozmadan çalışması için. Yeni gelen herkes önce bunu okusun.

- **Görev tablosu (Sheet):** Ali'nin paylaştığı link. Kim neyi yapıyor, ne bitti, orada.
- **Yapay zeka promptları:** [`yapay_zeka/`](yapay_zeka/) klasörü. Kullandığın yapay zekaya kendi dosyanı olduğu gibi yapıştır.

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

## 3. Dosya sahipliği (en önemli kural)

`.slx` dosyaları Git'te birleştirilemez. İki kişi aynı `.slx`'i değiştirirse biri kaybolur. Bu yüzden **her dosyanın tek sahibi var**. Başkasının dosyasında değişiklik gerekiyorsa sahibine söyle.

| Sahibi | Dosyalar | Sheet adımları |
| --- | --- | --- |
| **Ali** | `00_parametreler/vehicle_prm.m`, `eps_prm.m`, `drive_prm.m`, `proje_baslat.m`, `A_*`, `B1_eps.slx`, `main.slx`, `D4_full.slx`, `E4_*`, `F1_*`, `F2_*`, `README.md`, `CALISMA.md` | 1, 12, 15, 24, 28, 34, 36, (bonus 37-38) |
| **Burakhan** | `B1_eps_tf.m`, `B2_*`, `D1_*`, `D2_*`, `D3_*`, `E3_*`, `E5_*`, `E6_*`, `00_parametreler/ctrl_speed_prm.m` | 13, 14, 21, 22, 23, 27, 29, 30 |
| **Ege** | `C1_*`, `C2_*`, `C3_*`, `E1_*`, `E2_*`, `E7_*`, `00_parametreler/ctrl_steer_prm.m` | 16, 17, 18, 19, 20, 25, 26, 31 |
| **Herkes** | `rapor/` içinde kendi bölümü, `rapor/ai_kullanim.md` (herkes kendi satırını ekler) | 2, 33, 35 |

## 4. Kodlama kuralları

1. **Sayı elle yazılmaz.** Bütün fiziksel değerler `00_parametreler/` içinde. Kodda ve blok ayarlarında değişken adı kullanılır: `epsP.R`, `veh.m`, `drv.Kt`. Böylece ±%10 belirsizlik analizi (adım 28) parametreyi değiştirip modeli yeniden çalıştırabilir.
2. Kendi kazançların/ayarların kendi dosyanda: Ege `ctrl_steer_prm.m` içinde `ctrlS.*`, Burakhan `ctrl_speed_prm.m` içinde `ctrlV.*`. `proje_baslat` bunları **otomatik** yükler.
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

Herkes kendi parçasını bu girişler/çıkışlarla yapar. Ali sonunda hepsini `main.slx` içinde birleştirir.

| Parça (sahibi) | Girişler | Çıkışlar |
| --- | --- | --- |
| Araç (Ali, `A_vehicle`) | `delta` [rad], `kappa` [1/m], `F_d` [N], `F_cekis` [N] | `v_y` [m/s], `r` [rad/s], `e_y` [m], `e_psi` [rad], `a_y` [m/s²], `Vx` [m/s] |
| EPS motoru (Ali, `B1_eps`) | `V_eps` [V], ±`epsP.Vmax` | `delta` [rad], `i_eps` [A], `w_eps` [rad/s motor] |
| Direksiyon kontrolcüsü (Ege) | `e_y`, `e_psi`, `delta` (ölçülen), `Vx` | `V_eps` [V] |
| Çekiş motoru (Burakhan, `B2_drive`) | `u_gaz` [V], ±`drv.V`; `Vx` [m/s] | `F_cekis` [N], `i_drv` [A] |
| Hız kontrolcüsü (Burakhan) | `v_hedef` [m/s], `Vx` | `u_gaz` [V] |
| Hız kuralı (Burakhan) | `kappa_ileri` [1/m] | `v_hedef` [m/s] |
| Yol profili (Burakhan, `D2_road.m`) | yol mesafesi `s` [m] | `kappa(s)`; `yol.s`, `yol.kappa` dizileri `D_hiz_kontrolu/yol_profili.mat` içinde |

İşaret: `kappa > 0` sola viraj, `delta > 0` sola direksiyon, `e_y > 0` araç şerit ortasının solunda.

## 6. Sheet ve yapay zeka beyanı

- Bir adımı bitirince Sheet'te **Durum**'u "Bitti" yap (erişimin yoksa Ali'ye yaz). "Dosya" sütununa dosya adını yaz.
- Ders yapay zekaya izin veriyor ama raporda beyan şart. Her kullanımda `rapor/ai_kullanim.md` dosyasına bir satır ekle.
- **Kaynak uydurmak raporu 0 yapar.** Sadece `kaynaklar/README.md` içindeki doğrulanmış kaynakları kullan. Yeni kaynak eklemeden önce makalenin kendi sayfasından künyeyi kontrol et, yapay zekanın verdiği künyeye güvenme.

## 7. Şu anki durum (27 Aralık)

- **Bitti:** Hazırlık (adım 3-5), araç modeli A1, A2, A_vehicle (adım 6-11). Hepsi testli: 1° direksiyonda `r = 0.0688 rad/s`, 500 N çekişte `v(300 s) = 27.43 m/s`.
- **Devam:** Adım 12, EPS Simscape modeli (Ali).
- **Hemen başlanabilir:** Ege adım 16-19 (iç halka modeli `eps_prm.m` sonunda, dış halka için `A1_bicycle_ss` hazır), Burakhan adım 13-14.
