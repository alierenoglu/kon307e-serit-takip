# Yapay zeka kullanım kaydı

Ders yapay zeka kullanımına izin veriyor, raporun sonunda beyan edilecek. Her kullanımda bir satır ekle.
Kaynak (makale, kitap) künyelerini yapay zekadan alma: yayıncının sayfasından kontrol et.

| Tarih | Araç / model | Ne için | Nasıl doğrulandı |
| --- | --- | --- | --- |
| 19-20.12.2026 | Claude (Anthropic), Claude Opus 5.5 | Proje planı, parametre derleme, A aşaması scriptleri (A1_tf, A1_step, A1_bode, yanal MATLAB Function) | Her sonuç Python ile bağımsız hesapla ve MATLAB simülasyonuyla kıyaslandı (r = 0.0688 rad/s, v(300 s) = 27.43 m/s) |
| 27.12.2026 | Claude (Anthropic), Claude Opus 5.5 | Ekip rehberi (CALISMA.md), ekip için yapay zeka promptları, beklenen test değerleri | Beklenen değerler Python (scipy, python-control) ile hesaplandı |
| 28.12.2026 | ChatGPT Codex (GPT-6) | EPS transfer fonksiyonu ve karşılaştırma betiği | Kayıtlı 118 örnekle analitik kontrol, maksimum fark 0.001608°. Yeni Simscape koşusu bekleniyor. |
| 28.12.2026 | ChatGPT Codex (GPT-6) | B13 için tf bağımlılığının kaldırılması | mlint kontrolü geçti, simülasyon bekleniyor. |
| 28.12.2026 | ChatGPT Codex (GPT-6) | B13 sonuç kontrolü | MATLAB ve Simscape çalıştırıldı. 1 V basamakta en büyük fark 0.001608°, kutup hatası %0.0305. PASS. |
| 28.12.2026 | ChatGPT Codex (GPT-6) | D21 hız PI tasarımı, model kurulumu ve test | Doğrusal model ile Simscape karşılaştırıldı. 8.9194 s, %0 aşım, 578.16 A. PASS. |
