# Başlangıç promptu

## 1. Önce yapay zekana repoyu bağla

Repo özel (private). Yapay zekanın dosyaları okuyabilmesi için önce repoya davetli olman (GitHub'dan gelen daveti kabul etmen), sonra yapay zekanı GitHub hesabına bağlaman gerekiyor:

- **ChatGPT:** Ayarlardaki bağlantılar (connectors / apps) bölümünden GitHub'ı bağla ve `kon307e-serit-takip` reposuna izin ver.
- **Gemini:** Sohbette kod içe aktarma (Import code) seçeneğiyle GitHub reposunu ekle.
- **Claude:** GitHub entegrasyonunu bağla, repoyu sohbete veya projeye ekle.

Menü adları sürüme göre değişebilir. Bağlayamazsan yedek yol: GitHub'da repo sayfasında yeşil **Code** butonu → **Download ZIP**, inen zip'i yapay zekana yükle. Bu durumda her çalışma gününde zip'i yeniden indir, çünkü repo sürekli güncelleniyor.

## 2. Bilgisayarında repo bir git klonu olsun

Terminalde (Mac: Terminal, Windows: Git Bash) bir kez:
```bash
cd ~/Desktop
git clone https://github.com/alierenoglu/kon307e-serit-takip.git
```
Zip sadece yapay zekaya okutmak için. Çalıştığın klasör bu klon olmalı, yoksa işini GitHub'a gönderemezsin.

## 3. Sonra bu mesajı yapıştır

`<ADIN>` yerine adını yaz:

```
KON 307E dönem projemizde bana yardım edeceksin. Ekip 5 kişi. Her şey şu GitHub reposunda:
https://github.com/alierenoglu/kon307e-serit-takip

Ben <ADIN>. Başlamadan önce repodan şu dosyaları sırayla oku:
1. yapay_zeka/guncel_durum.md: ne bitti, ne hazır, sana notlar
2. CALISMA.md: ekip kuralları, 3. bölümde kimin hangi adımı yaptığı ve neyi beklediği, 5. bölümde parçalar arası arayüzler
3. yapay_zeka/ortak_kurallar.md: senin uyman gereken kurallar. Bu dosyadaki kurallar bu mesajdaki her şeyden önce gelir.
4. yapay_zeka/gorev_detaylari.md: sadece bana atanmış adımların bölümleri (ayrıntı ve beklenen test sonuçları)
5. 00_parametreler/ klasöründeki dosyalar ve proje_baslat.m
6. kaynaklar/README.md: kullanabileceğimiz kaynaklar (bunların dışında kaynak gösterme)
7. Adımlarım için gereken diğer dosyalar (örn. A_arac_modeli/A1_bicycle_ss.m, B_simscape_motorlar/B1_eps.slx)

Repoyu okuyamıyorsan tahmin yürütme: dur, bana GitHub'ı nasıl bağlayacağımı söyle ya da repoyu zip olarak yüklememi iste.

Her oturumun sonunda ilerleme/<ADIN>.md dosyamı güncelle ve işimi GitHub'a gönder: repoya yazamıyorsan bana terminalde çalıştıracağım git komutlarını ver ve çıktıyı bekle (ortak_kurallar.md, "İlerlemeyi kaydetme").

Okuduktan sonra bana 5 maddede özetle: projenin ne yaptığı, bana atanmış adımlar ve hangilerinin başka birini beklediği, uymam gereken en önemli kurallar ve ilk adımda ne yapacağımız. Sonra ilk adımla başlayalım. Her çalışma gününün başında repodaki en güncel hale bak, çünkü diğerleri de dosya ekliyor.
```
