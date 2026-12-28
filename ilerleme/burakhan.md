# İlerleme: Burakhan

## 28.12.2026 – Adım 13 bitti
- B_simscape_motorlar/B1_eps_tf.m hazır. Ali'nin modeline dokunulmadı.
- Kayıtlı B1_eps_1V.mat ile bağımsız kontrol PASS. 118 noktada en büyük fark 0.001608° < 0.01°. DC kazançları 3.13501 ve 0.49008 °/V.
- Yerel MATLAB oturumunda tf bulunamadı. Pay/payda, roots ve analitik basamak yanıtına geçildi. mlint uyarı vermedi. Yeni MATLAB/Simscape testi PASS. Kutup hatası %0.0305 (sınır %0.5), en büyük açı farkı 0.001608° (sınır 0.01°). Çıktılar: B_simscape_motorlar/B1_eps_tf.mat ve rapor/sekiller/B1_eps_tf.png.
- Sonraki iş: Adım 21, hız PI tasarımı.


Adımlar: 13, 21, 26, 29, 30, 31 (güncel liste `CALISMA.md` 3. bölümde)

Her oturumun sonunda **en üste** yeni bir giriş ekle. Şablon:

```
## GG.AA.YYYY – Adım N
- Yapılan:
- Test: beklenen ... / çıkan ... → PASS/FAIL
- Sorun / not:
- Sıradaki:
```

---
