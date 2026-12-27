# KON 307E – Hızını Yola Göre Ayarlayan Şerit Takip Sistemi

KON 307E (Programming Techniques in Control) dönem projesi. MATLAB / Simulink / Simscape.

Araç iki işi aynı anda yapar: şeridin ortasında kalır (direksiyon kontrolü) ve ilerideki virajlara bakarak hızını ayarlar (hız kontrolü).

- **Ekip rehberi (önce bunu oku):** [`CALISMA.md`](CALISMA.md): kurulum, günlük Git akışı, dosya sahipliği, arayüzler
- **Yapay zeka:** [`yapay_zeka/baslangic_promptu.md`](yapay_zeka/baslangic_promptu.md) (herkes kendi yapay zekasına yapıştırır)
- **Kim ne yapıyor:** [`CALISMA.md`](CALISMA.md) 3. bölüm
- **Görev tablosu (canlı):** [Google Sheets](https://docs.google.com/spreadsheets/d/1T-PGsuhBa-eph8A9AawQslAtqQHL92N8xhPYUcl6EQ0/edit), kopyası [`gorev_tablosu.csv`](gorev_tablosu.csv)
- **İlerleme:** [`ilerleme/`](ilerleme/) klasöründe herkesin kendi dosyası (her oturum sonunda güncellenir)
- **Kaynaklar ve makale notları:** [`kaynaklar/README.md`](kaynaklar/README.md)

## Klasör yapısı

Klasörler yapılacaklar listesindeki aşamalarla aynı sırada.

| Klasör | Aşama | İçerik |
| --- | --- | --- |
| `00_parametreler/` | 0 · Hazırlık | `vehicle_prm.m`, `eps_prm.m`, `drive_prm.m` – her değerin yanında kaynağı |
| `A_arac_modeli/` | 1 · Araç modeli | Bisiklet modeli, transfer fonksiyonları, ileri hareket modeli, hava direnci (MATLAB Function) |
| `B_simscape_motorlar/` | 2 · Simscape motorlar | EPS motoru, çekiş motoru, motorların araç modeline bağlanması |
| `C_direksiyon_kontrolu/` | 3 · Direksiyon kontrolü | İç halka (açı), dış halka (ileri bakan şerit kontrolcüsü), analizler |
| `D_hiz_kontrolu/` | 4 · Hız kontrolü | Hız PI, yol profili, hedef hız kuralı, tam senaryo |
| `E_senaryolar_testler/` | 5 · Senaryolar ve testler | 3 senaryo, ±%10 belirsizlik, bozucular, gürültü, S/T analizi |
| `F_bonus/` | 7 · Bonus | Kalman, kazanç programlama, Pacejka lastik, MPC |
| `kaynaklar/` | – | Makale listesi + notlar; PDF'ler `kaynaklar/pdf/` içine |
| `rapor/` | 6 · Teslim | Rapor, şekiller, sunum |

## Dosya isim düzeni

Hocanın örnek projesinde olduğu gibi **her soru için ayrı dosya**. İsim: `<Aşama><Adım>_<kısa_ad>.<uzantı>`

| Örnek | Anlamı |
| --- | --- |
| `A1_bicycle.slx` | Aşama A, 1. dosya, bisiklet modeli (Simulink) |
| `A1_tf.m` | Aynı modelin transfer fonksiyonu analizi (script) |
| `B1_eps.slx` | EPS motoru Simscape modeli |
| `C2_outer.m` | Dış halka kontrolcü tasarımı |
| `E4_uncertainty.m` | ±%10 belirsizlik analizi |

Kurallar:

1. Küçük harf, Türkçe karakter yok, boşluk yerine `_`.
2. MATLAB'ı açınca önce proje kökündeki `proje_baslat.m`'yi çalıştır: bütün klasörleri yola ekler ve parametreleri (`veh`, `epsP`, `drv`) yükler. Parametre **sadece** `00_parametreler/` içinde tanımlanır, başka yerde sayı elle yazılmaz.
3. Her script tek başına çalışmalı (Run'a basınca grafikleri çizmeli). Zip teslimi buna göre hazırlanacak.
4. Grafikler `rapor/sekiller/` altına `A1_step.png` gibi aynı isimle kaydedilir.
5. Ortak ana model: `main.slx` (proje kökünde, Aşama 2'nin 15. adımında oluşacak).

## Çalışma düzeni (Git)

```bash
git pull                     # işe başlamadan önce
# ... çalış ...
git add <dosyalar>
git commit -m "A1: bisiklet modeli kuruldu"
git push
```

- Commit mesajı aşama koduyla başlar (`A1: ...`, `C2: ...`).
- `.slx` dosyaları birleştirilemez (binary). **Aynı `.slx` dosyasında iki kişi aynı anda çalışmasın.** Kimin hangi dosyada olduğunu yapılacaklar listesinin "Sorumlu" sütunu söyler.
- MATLAB sürümü herkeste aynı olmalı (en azından `.slx`'i kaydeden sürüm ≤ açan sürüm).

## Gerekli toolbox'lar

Simulink, Simscape (sadece Foundation Library bloklarını kullanıyoruz), Control System Toolbox. (Bonus MPC için Model Predictive Control Toolbox.) Kontrol: MATLAB'da `ver` komutu. MATLAB R2024b veya daha yeni.

## Yapay zeka kullanımı

Ders yapay zeka kullanımına izin veriyor; raporun sonunda kullanılan araç, model ve amaç yazılacak. Kayıt: [`rapor/ai_kullanim.md`](rapor/ai_kullanim.md). Her sonuç simülasyonla doğrulanmadan rapora girmez. Kaynaklar yapay zekadan değil, makalenin kendi sayfasından alınır (uydurma kaynak = rapor 0).
