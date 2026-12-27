# Kaynaklar ve makalelerden çıkarılan bilgiler

Proje en az **2 dergi makalesi** istiyor; PDF'ler teslim paketine girecek. Uydurma ya da yanlış künye = rapor **0**.

Aşağıdaki 4 makalenin PDF'i okundu (19.12.2026), künyeler PDF'in kendi başlık sayfasından alındı. PDF'leri `kaynaklar/pdf/` içine şu adlarla koyun: `xu2024.pdf`, `han2017.pdf`, `yu2015.pdf`, `arifin2024.pdf`.

## Özet: hangi bilgi nereden

| İhtiyaç | Kaynak | Durum |
| --- | --- | --- |
| Araç parametreleri (m, I_z, l_f, l_r, C_f, C_r) | **Xu 2024, Tablo 1** | ✅ Tam |
| Bisiklet modeli denklemleri | Xu 2024 (denk. 3–7), Han 2017 (denk. 1–7) | ✅ |
| Hız kontrolcüsü yapısı + başlangıç kazançları | Xu 2024 (bölüm 3.2, Tablo 2) | ✅ |
| Çift şerit değiştirme senaryosu (yol denklemi) | Xu 2024 (denk. 33) | ✅ |
| EPS model yapısı (2. derece, durum uzayı) | Yu 2015 (denk. 1–7) | ✅ Yapı var, **sayı yok** |
| EPS DC motoru transfer fonksiyonu (ölçülmüş) | Arifin 2024 (denk. 13) | ✅ Kara kutu, fiziksel parametre yok |
| EPS fiziksel parametreleri (R, L, K_t, J, B, N…) | **Marouf 2011, Tablo I** (konferans) | ✅ Tam |
| Hava direnci (C_d, A), yuvarlanma direnci, teker yarıçapı | MathWorks "Longitudinal Vehicle" dokümantasyonu | ✅ |
| Hizalama torku izleri (t_p, t_m) | Laws 2005 (IFAC) | ✅ |
| Direksiyon oranı | Rill & Arrieta Castro 2020 (kitap) | ✅ |
| Çekiş motoru | – | ⚠️ Kaynak yok, performans hedefinden **türetildi** (`drive_prm.m`) |

---

## 1. Xu et al. 2024 – ANA araç kaynağı + hız kontrolü

**Künye:** J. Xu, J. Zhao, J. Zheng, H. Liu, "Intelligent Vehicle Trajectory Tracking Based on Horizontal and Vertical Integrated Control," *World Electric Vehicle Journal*, vol. 15, no. 11, art. 513, 2024. DOI: [10.3390/wevj15110513](https://doi.org/10.3390/wevj15110513)

**Araç parametreleri (Tablo 1, CarSim C-Class aracı):**

| Parametre | Değer |
| --- | --- |
| Kütle $m$ | 1270 kg |
| Ağırlık merkezi – ön aks $a = l_f$ | 1.015 m |
| Ağırlık merkezi – arka aks $b = l_r$ | 1.895 m |
| Yaw atalet momenti $I_z$ | 1536.7 kg·m² |
| Ön teker yanal sertliği $C_{\alpha f}$ | −67 656 N/rad |
| Arka teker yanal sertliği $C_{\alpha r}$ | −65 000 N/rad |

- **İşaret:** Makale sertlikleri **negatif** veriyor (kendi işaret kuralı, denk. 4–6). Bizim modelde $F_y = C\,\alpha$ ve $\alpha_f = \delta - (v_y + l_f r)/V_x$ kuralıyla **pozitif** kullanıyoruz: $C_f = 67\,656$, $C_r = 65\,000$ N/rad. Raporda bu dönüşümü bir cümleyle yazın.
- Denklem (5)'te 2 çarpanı yok, yani değerler **aks başına** sertlik gibi kullanılmış. Biz de öyle kullanıyoruz.
- **Kontrol (bizim hesap, Simulink'te tekrar doğrulanacak):** Bu parametrelerle sistem understeer (az dönen):

$$K_{us} = \frac{m}{L}\left(\frac{l_r}{C_f} - \frac{l_f}{C_r}\right) \approx 5.41\times10^{-3}\ \text{rad/(m/s}^2), \qquad L = 2.91\ \text{m}$$

  $V_x = 20$ m/s'de dönüş hızı transfer fonksiyonu:

$$\frac{r(s)}{\delta(s)} = \frac{44.69\,s + 327.9}{s^2 + 15.09\,s + 83.17}, \qquad s_{1,2} \approx -7.54 \pm 5.13j$$

  Sürekli halde $r_{ss}/\delta = V_x/(L + K_{us}V_x^2) \approx 3.94$ 1/s. Bunlar **adım 7–8**'in kontrol değerleri.

**Hız (boylamsal) kontrolü (bölüm 3.2):**
- Konum–hız çift PID: hız hatası $e_v = v_r - \dot s$, konum hatası $e_s$. PID çıkışı ters güç aktarma / fren modeliyle gaz açıklığına veya fren basıncına çevriliyor (kalibrasyon tablosu).
- **Kazançlar (Tablo 2):** hız PID $k_p = 1.8$, $k_i = 0.8$, $k_d = 0.1$; konum PID $k_p = 2$, $k_i = 0.5$, $k_d = 0.1$. Örnekleme $T = 0.05$ s. Bizim hız PI'mız (adım 21) için **başlangıç** değeri olarak kullanılabilir, kendi sistemimize göre yeniden ayarlanacak.
- Yanal kontrol MPC ($N_p = N_c = 20$, $Q = \mathrm{diag}(30, 1, 6, 1)$, $R = 10$): bonus MPC (adım 41) için.

**Çift şerit değiştirme yolu (denk. 33)** → Senaryo 2 (adım 26) için hazır referans:

$$Y = \frac{d_{y1}}{2}(1+\tanh z_1) - \frac{d_{y2}}{2}(1+\tanh z_2)$$

$$z_1 = \frac{2.4}{25}(X - 27.19) - 1.2, \qquad z_2 = \frac{2.4}{21.95}(X - 56.46) - 1.2, \qquad d_{y1} = 4,\ d_{y2} = 5.75$$

**Sonuç:** Birleşik kontrolde yanal sapma −0.07…0.07 m, sadece yanal kontrolde −0.52…0.12 m (bölüm 4.2). Raporda "hız kontrolü neden gerekli" sorusunun literatür cevabı.

---

## 2. Han et al. 2017 – bisiklet modeli + yanal PID (karşılaştırma kaynağı)

**Künye:** G. Han, W. Fu, W. Wang, Z. Wu, "The Lateral Tracking Control for the Intelligent Vehicle Based on Adaptive PID Neural Network," *Sensors*, vol. 17, no. 6, art. 1244, 2017. DOI: [10.3390/s17061244](https://doi.org/10.3390/s17061244)

- **Model:** 2 serbestlik dereceli bisiklet modeli (denk. 1–3), direksiyondan dönüş hızına 2. derece transfer fonksiyonu (denk. 6–7):

$$W_1(s) = \frac{\omega(s)}{\delta(s)} = \frac{11.79\,s + 43.12}{s^2 + 5.125\,s + 6.814}$$

- **Parametreler (Tablo 1):** $m = 1100$ kg, $I_z = 2850$ kg·m², $l_f = 1.15$ m, $l_r = 1.05$ m, $K_f = K_r = 32\,000$ N/rad, $v \le 60$ km/h.
- **Dikkat:** Tablodaki parametrelerle standart bisiklet modeli 60 km/h'de $\approx (12.9s + 43.0)/(s^2 + 5.11s + 4.55)$ veriyor; makaledeki $W_1$'e yakın ama sabit terim tutmuyor. Makalenin denklemlerinde de dizgi hataları var (ör. $\mu = 2$ "yol sürtünme katsayısı"). **Bu yüzden parametreleri Xu 2024'ten alıyoruz**, Han'ı yapı ve karşılaştırma için kaynak gösteriyoruz.
- **Direksiyon sistemi:** CARMA modeli + unutma faktörlü RLS ile tanılanmış 2. derece model (denk. 13–14):

$$W_2(s) = \frac{-0.0008623\,s^2 - 0.09355\,s + 53.2}{s^2 + 19.02\,s + 378.2}$$

  Girişi step motor darbe sayısı, fiziksel bir EPS modeli değil. Bizim iç halkanın "2. derece direksiyon modeli yeterli" varsayımını desteklemek için kullanılabilir.
- **Kontrolcü:** BP sinir ağıyla ayarlanan artımlı PID (denk. 15). Biz klasik PID kullanıyoruz; "literatürde PID yanal kontrol için kullanılıyor" diye referans.

---

## 3. Yu et al. 2015 – EPS modeli (iç halka)

**Künye:** J. Y. Yu, W. Kim, Y. S. Son, C. C. Chung, "Sliding Mode Control for an Electric Power Steering System in an Autonomous Lane Keeping System," *Journal of Institute of Control, Robotics and Systems*, vol. 21, no. 2, pp. 95–101, 2015. DOI: [10.5302/J.ICROS.2015.14.9003](https://doi.org/10.5302/J.ICROS.2015.14.9003)

- Gövde metni **İngilizce**, sadece başlık ve şekil yazıları Korece.
- **Kolon tipi EPS denklemleri (denk. 1–3):** direksiyon simidi, motor, kremayer:

$$J_c\ddot\theta_h + B_c\dot\theta_h + K_c(\theta_h - \theta_p) = T_d$$
$$J_m\ddot\theta_m + B_m\dot\theta_m = K_t\, i - \tau_l$$
$$M_r\ddot x_r + B_r\dot x_r + K_r x_r = \frac{\tau_p}{R_p} - T_r$$

  $\theta_m = N\theta_p$, $x_r = R_p\theta_p$. Burulma çubuğu çok sert kabulüyle $\theta_h \approx \theta_p$.
- **İndirgenmiş 2. derece model (denk. 5–7):** Bizim Simscape modelinin ve elle türetilen transfer fonksiyonunun (adım 12–13) yapısı:

$$\ddot\theta_h = -\frac{K_r R_p^2}{J_{eq} N}\theta_h - \frac{B_{eq}}{J_{eq}}\dot\theta_h + \frac{K_t}{J_{eq}}\, i + \frac{1}{J_{eq}}\, d, \qquad d = T_d - \frac{R_p}{N}T_r$$

  $J_{eq}$ ve $B_{eq}$ ifadeleri makalede denk. (5)'in altında. Yazarken PDF'ten kopyalayın, burada eşdeğer atalet/sönüm terimleri var.
- **Sayısal parametre YOK:** Makale EPS parametrelerini ticari sır olduğu için vermiyor. Sadece model yapısının kaynağı.
- Ek bilgi: şerit takibinden gelen direksiyon açısı referansı otoyol virajlarında 0.05 Hz'in altında. İç halka bant genişliği seçiminde gerekçe olarak kullanılabilir.

---

## 4. Arifin et al. 2024 – EPS DC motorunun ölçülmüş modeli

**Künye:** B. Arifin, A. A. Nugroho, E. N. Budisusila, M. Khosyi'in, "System Identification and Control Strategy on Electric Power Steering DC Motor," *Journal of Robotics and Control (JRC)*, vol. 5, no. 3, pp. 655–666, 2024. DOI: [10.18196/jrc.v5i3.21614](https://doi.org/10.18196/jrc.v5i3.21614)

- **Motor:** Honda Brio EPS DC motoru, 12 V'ta 2500 rpm. N4SID ile tanılanmış, örnekleme 0.02 s.
- **Ölçülmüş 3. derece transfer fonksiyonu (denk. 13), çıkış rpm:**

$$G(s) = \frac{1.26\,s^2 + 27.86\,s + 52\,734.82}{1.47\,s^3 + 112.27\,s^2 + 38\,552.43\,s + 50\,915.38}$$

  DC kazancı ≈ 1.04 (giriş muhtemelen sürücüye verilen rpm komutu). **Fiziksel R, L, K_t, J değeri yok**, kara kutu model.
- **Bize faydası:** (1) Simscape EPS motorumuzun hız cevabını bununla kıyaslayıp "gerçek bir EPS motoruna benziyor mu" diye doğrulama. (2) Analiz örneği: kazanç payı 44.1 dB, PI/PID ayarı (Ziegler–Nichols, Tyreus–Luyben, Haugen); en iyisi Haugen PI ($K_p = 60$, $T_i = 0.0278$ s, %6.99 aşım). (3) Duyarlılık tepe değerleri $M_S = 1.0085$, $M_T = 0.5088$: bizim S/T analizinde (adım 31) "literatürde böyle yapılıyor" diye referans.

---

## Bonus kaynak (Kalman)

**Sun et al. 2022:** W. Sun, Z. Wang, J. Wang, X. Wang, L. Liu, "Research on a Real-Time Estimation Method of Vehicle Sideslip Angle Based on EKF," *Sensors*, vol. 22, no. 9, art. 3386, 2022. DOI: [10.3390/s22093386](https://doi.org/10.3390/s22093386). PDF henüz okunmadı. İlginç: araç parametreleri Xu 2024 ile **aynı** ($m = 1270$ kg, $a = 1.015$ m, $b = 1.895$ m, $I_z = 1536.7$), yani aynı CarSim aracı. Kalman kısmında tutarlılık sağlar.

## Kitaplar (dergi şartına sayılmaz)

- R. Rajamani, *Vehicle Dynamics and Control*, 2nd ed., Springer: şeritten sapma hatası ($e_y$, $e_\psi$) denklemleri, boylamsal model.
- H. B. Pacejka, *Tire and Vehicle Dynamics*: Magic Formula (bonus).

## Parametre kaynakları (dergi şartına sayılmaz, ama rapordaki kaynakçaya girer)

Bunlar parametre almak için kullanıldı. Kaynakçaya girdikleri için **PDF'leri de teslim paketine konmalı** (web sayfası için "Yazdır → PDF olarak kaydet").

### 5. Marouf et al. 2011 – EPS parametre tablosu

- **Künye:** A. Marouf, C. Sentouh, M. Djemaï, P. Pudlo, "Control of an Electric Power Assisted Steering System Using Reference Model," *50th IEEE Conference on Decision and Control and European Control Conference (CDC-ECC)*, Orlando, FL, 2011, pp. 6684–6690. PDF: [skoge.folk.ntnu.no](https://skoge.folk.ntnu.no/prost/proceedings/cdc-ecc-2011/data/papers/1678.pdf)
- **Tablo I** (iki ayrı okumada aynı değerler çıktı; PDF'ten bir kez de siz bakın):

| Sembol | Anlamı | Değer |
| --- | --- | --- |
| $J_c$ | kolon ataleti | 0.04 kg·m² |
| $B_c$ | kolon viskoz sönüm | 0.072 N·m/(rad/s) |
| $K_c$ | kolon sertliği | 115 N·m/rad |
| $F_c$ | kolon sürtünmesi | 0.027 N·m |
| $M_r$ | kremayer kütlesi | 32 kg |
| $B_r$ | kremayer viskoz sönüm | 3820 N/(m/s) |
| $R_p$ | pinyon yarıçapı | 0.007 m |
| $K_r$ | lastik yay katsayısı (kremayerde) | 43 000 N/m |
| $J_m$ | motor ataleti | 0.0004 kg·m² |
| $B_m$ | motor viskoz sönüm | 0.0032 N·m/(rad/s) |
| $F_m$ | motor sürtünmesi | 0.056 N·m |
| $K_t$ | tork / gerilim sabiti | 0.05 N·m/A |
| $L$ | motor endüktansı | 0.0015 H |
| $R$ | motor direnci | 0.37 Ω |
| $N$ | motor dişli oranı | 13.65 |

- **Tutarlılık kontrolü (bizim hesap):** 12 V'ta ideal boşta hız $V/K_t \approx 240$ rad/s $\approx 2290$ rpm. Arifin 2024'te ölçülen gerçek EPS motoru 12 V'ta 2500 rpm. Aynı mertebe, yani parametreler gerçekçi. Bu cümle raporda "parametrelerin doğrulanması" olarak kullanılabilir.
- **Yeterlilik kontrolü:** 0.3 g yanal ivmede ön teker hizalama torku ≈ 127 N·m, bu motor tarafında ≈ 0.58 N·m ≈ 11.6 A demek. Motorun 12 V'taki durma akımı ≈ 32 A, yani motor yeterli.
- **Uyarı:** $K_r$ araç modeline bağlıyken kullanılmamalı (bkz. `eps_prm.m`): yolun geri itmesi zaten hizalama torkuyla geliyor, ikisi birlikte olursa iki kez sayılır.

### 6. Laws et al. 2005 – hizalama torku izleri

- **Künye:** S. Laws, C. Gadda, S. Kohn, P. Yih, J. C. Gerdes, J. C. Milroy, "Steer-by-wire suspension and steering design for controllability and observability," *IFAC World Congress*, 2005. PDF: [skoge.folk.ntnu.no](https://skoge.folk.ntnu.no/prost/proceedings/ifac2005/Fullpapers/04857.pdf). Kongre adını ve yerini PDF'ten kontrol edin.
- Hizalama torku (denk. 3): $\tau_a = -C_{\alpha f}(t_p + t_m)\,\alpha_f$ (kendi işaret kuralında).
- Pnömatik iz $t_p$: binek araçta tipik 20–25 mm. Biz 23 mm aldık. Mekanik iz $t_m$: tipik 15–50 mm, Stanford P1 aracında 28 mm (Tablo 1). Biz 28 mm aldık.

### 7. MathWorks – boylamsal model parametreleri

- **Kaynak:** MathWorks, Simscape Driveline dokümantasyonu, "Longitudinal Vehicle" bloğu, hazır set "Typical medium-sized car". [Sayfa](https://de.mathworks.com/help/sdl/ref/longitudinalvehicle.html)
- $C_d = 0.31$, $A = 0.9 \times 1.75 \times 1.5 = 2.36$ m², $f_r = 0.0136$, teker yarıçapı 0.3 m, $\rho = 1.184$ kg/m³.
- Not: Bu set 1800 kg'lık bir araç için. Biz kütleyi Xu 2024'ten (1270 kg) alıyoruz, sadece direnç katsayılarını buradan alıyoruz. Raporda belirtin.

### 8. Rill & Arrieta Castro 2020 – direksiyon oranı

- **Kaynak:** G. Rill, A. Arrieta Castro, *Road Vehicle Dynamics*, Taylor & Francis (CRC Press), 2020. Binek araçlarda direksiyon oranı 12:1–20:1, örnek 16:1 (480° direksiyon simidi → 30° teker). Biz $i_s = 16$ aldık.

## Kaynağı olmayan tek kısım: çekiş motoru

Çekiş motoru (DC motor) için güvenilir bir parametre tablosu bulunamadı. Değerler **performans hedeflerinden türetildi**: en yüksek hız ≥ 150 km/h, 0–100 km/h ≈ 10–12 s. Hesap adım adım `00_parametreler/drive_prm.m` içinde.

Sonuç (bizim hesap, Python ile kontrol edildi): en yüksek hız ≈ 152 km/h (motor sönümü `drv.B` ihmal edilerek; dahil edilince ≈ 143.5 km/h, 27 Ara düzeltmesi), 0–100 km/h ≈ 11.6 s, 600 A akım sınırında en büyük çekiş kuvveti 3600 N. Raporda bunu "motor, performans gereksinimlerine göre boyutlandırıldı" diye açıkça yazın. Bu da bir mühendislik adımı, uydurma sayılmaz.
