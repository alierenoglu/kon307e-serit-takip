# İlerleme: Burakhan

Adımlar: 13, 21 (bitti). 26, 29, 30, 31 30 Aralık'ta Ali'ye geçti; rapor bölümlerinden iş verilecek (güncel liste `CALISMA.md` 3. bölümde)

Her oturumun sonunda **en üste** yeni bir giriş ekle. Şablon:

```
## GG.AA.YYYY – Adım N
- Yapılan:
- Test: beklenen ... / çıkan ... → PASS/FAIL
- Sorun / not:
- Sıradaki:
```

## 28.12.2026 – Adım 13 bitti
- B_simscape_motorlar/B1_eps_tf.m hazır. Ali'nin modeline dokunulmadı.
- Kayıtlı B1_eps_1V.mat ile bağımsız kontrol PASS. 118 noktada en büyük fark 0.001608° < 0.01°. DC kazançları 3.13501 ve 0.49008 °/V.
- Yerel MATLAB oturumunda tf bulunamadı. Pay/payda, roots ve analitik basamak yanıtına geçildi. mlint uyarı vermedi. Yeni MATLAB/Simscape testi PASS. Kutup hatası %0.0305 (sınır %0.5), en büyük açı farkı 0.001608° (sınır 0.01°). Çıktılar: B_simscape_motorlar/B1_eps_tf.mat ve rapor/sekiller/B1_eps_tf.png.
- Sonraki iş: Adım 21, hız PI tasarımı.
---

## 28.12.2026 – Adım 21
- Yapılan: B2 kopyasında PI, ±drv.V ve clamping. Kp=29.5875, Ki=3.292296. Çalıştırma: `D1_speed_test` (Ali 28.12'de D1_speed.m'yi D1_speed_test.m yaptı, D1_test.m kaldırıldı).
- Test: 20 → 25 m/s. Doğrusal model 8.689 s ve 578.12 A / Simscape 8.9194 s ve 578.16 A → PASS. Aşım %0, son saniye hata ≤0.000056 m/s, gerilim en çok 294.08 V. Hız farkı en çok 0.00989 m/s (doğrusal modelde filtre ve ikinci dereceden sürükleme terimi yok).
- Sorun / not: Motorun ilk hız hedefi ön koşu başında Simscape uyarısı veriyor. Ölçüm başladığında hız hatası 0.00000 m/s. R2024b biçimine dışa aktarımda Simscape uyumluluk uyarısı var. Kayıtlı model R2026b üzerinde test edildi. Gerekirse R2024b'de SLX'i ayrı yere alıp D1_test ile B2 üzerinden yeniden oluşturun.
- Sıradaki: Ali ile D4 entegrasyonu için kazançları paylaş, 29a ve 30a hız testlerine geç.
