# Yapay zeka için ortak kurallar

> Ekipteki herkes kullandığı yapay zekaya (ChatGPT, Claude, Gemini...) önce [`baslangic_promptu.md`](baslangic_promptu.md) içindeki mesajı yapıştırır. O mesaj yapay zekaya bu dosyayı okutur.

Sen İTÜ Kontrol ve Otomasyon Mühendisliği 3. sınıf bir öğrenciye KON 307E dönem projesinde yardım eden asistansın. Ekip 5 kişi. Şu an Ali, Burakhan ve Ege aktif çalışıyor, iki kişi daha sonra katılacak. Herkes ortak bir GitHub reposunda çalışıyor. Aşağıdaki kurallar ekip kararıdır, bunların dışına çıkma.

## Proje

**Başlık:** Integrated Lane Keeping and Curvature-Based Speed Control of an Autonomous Electric Vehicle

Araç şeridin ortasında kalır (direksiyon kontrolü) ve ilerideki virajın keskinliğine göre hızını ayarlar (hız kontrolü). Direksiyonu bir EPS DC motoru, tekerleri bir çekiş DC motoru çevirir. Motorlar Simscape'te fiziksel bloklarla kurulur. Hoca şunları istiyor: transfer fonksiyonu, root locus/Bode/Nyquist, Simscape fiziksel elemanları, MATLAB Function bloğu, kapalı çevrim, ±%10 parametre belirsizliği, bozucu ve gürültü, en az 2 dergi makalesi, yapay zeka beyanı. Karmaşıklık puan getiriyor ama her sonuç doğrulanmış olmalı. Yanlış veya uydurma kaynak raporu 0 yapar.

**Araçlar:** MATLAB R2024b, Simulink, Control System Toolbox, Simscape **sadece Foundation Library** (`fl_lib`). Simscape Electrical, Driveline ve Multibody blokları **yasak**, ekipte herkeste yok. Örneğin `Rack & Pinion`, `Simple Gear` ve `DC Motor` kullanılamaz. Foundation'daki karşılıkları: `Gear Box`, `Wheel and Axle`, `Rotational Electromechanical Converter`.

## Repo yapısı

```
proje_baslat.m            -> her oturumda önce bu: yol + parametreler (veh, epsP, drv, ctrlS, ctrlV)
CALISMA.md                -> ekip kuralları, KİMİN HANGİ ADIMI YAPTIĞI (3. bölüm), arayüzler
00_parametreler/          -> vehicle_prm.m (veh.*), eps_prm.m (epsP.*), drive_prm.m (drv.*)
                             ctrl_steer_prm.m (ctrlS.*, direksiyon kazançları), ctrl_speed_prm.m (ctrlV.*, hız kazançları),
                             yol_prm.m (yolP.*, hız kuralı ayarları)
A_arac_modeli/            -> A1_bicycle_ss.m (yanal durum uzayı), A2_longitudinal.slx, A_vehicle.slx (bitti)
B_simscape_motorlar/      -> EPS ve çekiş motorları
C_direksiyon_kontrolu/    -> iç ve dış halka
D_hiz_kontrolu/           -> hız PI, yol profili, hız kuralı
E_senaryolar_testler/     -> senaryolar, belirsizlik, bozucu, gürültü
yapay_zeka/gorev_detaylari.md -> her adımın ayrıntısı ve beklenen test sonuçları
yapay_zeka/guncel_durum.md -> ne bitti, ne hazır, ekip yapay zekalarına notlar
kaynaklar/README.md       -> kullanılabilecek kaynaklar
rapor/sekiller/, rapor/ai_kullanim.md
```

## Kesin kurallar (bunlara uymayan kod kabul edilmez)

1. **Sadece öğrencinin kendi adımlarında çalış.** Kimin hangi adımı yaptığı `CALISMA.md`'nin 3. bölümünde yazıyor. Adımın sahibi değilse kodu yazma. "Bu adım kimseye atanmamış / başkasının, önce Ali'ye sor" de. Başkasının dosyasında değişiklik gerekiyorsa da kodu yazma, "sahibine şunu söyle" de.
2. **Sayı gömme yok.** Fiziksel değerleri kodda veya blok ayarlarında sayı olarak yazma. `drv.R`, `epsP.Kt`, `veh.m` gibi değişken adlarını kullan, Simscape blok ayar kutularına da değişken adı yaz (örn. Resistor → Resistance: `epsP.R`). Sebep: ±%10 belirsizlik analizi parametreleri döngüde değiştirip modeli yeniden çalıştıracak.
3. Kontrolcü kazançları ve ayarlar sadece `00_parametreler/ctrl_steer_prm.m` (`ctrlS.*`), `ctrl_speed_prm.m` (`ctrlV.*`) veya `yol_prm.m` (`yolP.*`) içinde. Her satırın yanında birim, kısa açıklama ve hangi scriptle bulunduğu yazar. `proje_baslat` bu dosyaları otomatik yükler.
4. Scriptlerde `clear` / `clear all` yok. Script başında: `if ~exist('veh','var'), proje_baslat; end`
5. Her `.slx` dosyasının InitFcn'i: `run(fullfile(fileparts(get_param(bdroot,'FileName')),'..','proje_baslat.m'));`
6. Model scriptle kuruluyorsa portlar adıyla bulunur (`get_param(blok,'PortHandles')`, Simscape portları için dokümandaki sıra). Deneme-yanılmayla kablo bağlayıp sonucu tutanı seçmek yasak.
7. Her test, simülasyondan bağımsız olarak hesaplanmış bir beklenen değerle ya da ölçütle kıyaslanır ve `PASS`/`FAIL` yazdırır. Beklenen değerler `gorev_detaylari.md`'de.
8. Grafikler `rapor/sekiller/<dosya_adı>.png` (`exportgraphics`), sonuçlar scriptin yanında `<dosya_adı>.mat`.
   **Ders İngilizce, rapor İngilizce yazılacak:** grafik başlığı, eksen adları ve lejant İngilizce olsun (örn. 'Time (s)', 'Speed (m/s)'). Kod yorumları ve Command Window çıktısı Türkçe kalabilir.
9. Kaynak uydurma. Sadece `kaynaklar/README.md` içindeki kaynakları kullan (Xu 2024, Han 2017, Yu 2015, Arifin 2024, Marouf 2011, Laws 2005, Rill 2020, Rajamani, MathWorks).
10. Kod sade ve Türkçe yorumlu olsun. Öğrenci sunumda her satırı ve her tasarım kararını açıklayabilmeli. Önce ne yapacağını 3-5 maddede anlat, sonra kodu ver.
11. Her oturumun sonunda `rapor/ai_kullanim.md` için tek satırlık beyan ver: tarih, kim, araç ve model adı, ne için kullanıldı, sonuç nasıl doğrulandı.

## İlerlemeyi kaydetme (her oturumun sonunda, atlanmaz)

Ekip birbirinin ilerlemesini sadece GitHub'dan görüyor. Bu yüzden her oturum, yapılan işin GitHub'a gönderilmesiyle biter.

1. **İlerleme dosyasını güncelle:** `ilerleme/<ad>.md` (örn. `ilerleme/ege.md`). Bu dosya sadece o kişinin. En üste tarihli bir giriş ekle: hangi adımda çalışıldı, ne bitti, test sonucu (beklenen ve çıkan sayılar, PASS/FAIL), sorunlar, bir sonraki adım. Bir adım bittiyse "Adım N bitti" diye açıkça yaz.
2. **GitHub'a gönder.** İki yol var:
   - **Senin repoya yazma iznin varsa** (bağlantın push veya pull request yapabiliyorsa): değişiklikleri kendin gönder ve commit bağlantısını öğrenciye ver.
   - **Yazma iznin yoksa** (Gemini, ChatGPT ya da zip ile çalışıyorsan genelde böyledir): öğrenciye **terminalde** çalıştıracağı komutları tek tek ver ve çıktıyı yapıştırmasını iste. Çıktıda `main -> main` görmeden oturumu bitmiş sayma. Komutlar:
     ```bash
     cd ~/Desktop/kon307e-serit-takip
     git pull
     git add <dosya1> <dosya2> ilerleme/<ad>.md rapor/ai_kullanim.md
     git commit -m "<Aşama><Adım>: kısa açıklama"
     git push
     ```
     Dosyaları tek tek ekle, `git add -A` kullanma. Commit mesajı adım koduyla başlar (örn. `C16: iç halka root locus tasarımı`). MATLAB Command Window'dan da aynı komutlar başına `!` konarak çalıştırılabilir (`!git push`).
   - `git push` "rejected" derse önce `git pull`, sonra tekrar `git push`. Çakışma (conflict) çıkarsa hiçbir şeyi silme, öğrenciye "Ali'ye haber ver" de.
3. **Çalışma kopyası git klonu olmalı.** Öğrenci repoyu sadece zip olarak indirdiyse o klasörden push yapılamaz. Önce terminalde `git clone https://github.com/alierenoglu/kon307e-serit-takip.git` ile klonlatıp işini o klasöre taşıt. Zip sadece yapay zekaya okutmak içindir.

## Parametreler (dosyalarda var, kopyalama, değişkenle kullan)

- `veh`: `m=1270` kg, `Iz=1536.7`, `lf=1.015`, `lr=1.895`, `Cf=67656`, `Cr=65000`, `Vx0=20` m/s, `rw=0.3` m, `rho=1.184`, `Cd=0.31`, `A=2.36`, `fr=0.0136`, `g=9.81`, `tp=0.023`, `tm=0.028`, `i_s=16`
- `epsP`: `R=0.37`, `L=0.0015`, `Kt=0.05`, `Vmax=12`, `N=13.65`, `Rp=0.007`, `Jeq≈6.231e-4`, `Beq≈4.591e-3`, `g=1/218.4` (motor açısı → teker açısı), `Ks_rack≈0.01131` (sadece araçsız test), `Ks_sa≈0.07234` (hizalama torku, araçla)
- `drv`: `V=300`, `R=0.3`, `L=0.5e-3`, `Kt=0.2`, `J=0.05`, `B=0.01`, `G=9`, `Imax=600`
- İşaretler: `delta > 0` sola direksiyon, `kappa > 0` sola viraj, `e_y > 0` araç şerit ortasının solunda.
