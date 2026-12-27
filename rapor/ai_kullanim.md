# Yapay zeka kullanım kaydı

Ders yapay zeka kullanımına izin veriyor, raporun sonunda beyan edilecek. Her kullanımda bir satır ekle.
Kaynak (makale, kitap) künyelerini yapay zekadan alma: yayıncının sayfasından kontrol et.

| Tarih | Araç / model | Ne için | Nasıl doğrulandı |
| --- | --- | --- | --- |
| 19-20.12.2026 | Claude (Anthropic), Claude Opus 5.5 | Proje planı, parametre derleme, A aşaması scriptleri (A1_tf, A1_step, A1_bode, yanal MATLAB Function) | Her sonuç Python ile bağımsız hesapla ve MATLAB simülasyonuyla kıyaslandı (r = 0.0688 rad/s, v(300 s) = 27.43 m/s) |
| 27.12.2026 | Claude (Anthropic), Claude Opus 5.5 | Ekip rehberi (CALISMA.md), ekip için yapay zeka promptları, beklenen test değerleri | Beklenen değerler Python (scipy, python-control) ile hesaplandı |
