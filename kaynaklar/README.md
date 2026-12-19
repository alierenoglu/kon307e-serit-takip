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
| EPS fiziksel parametreleri (R, L, K_t, J, B, N…) | – | ❌ **Eksik** |
| Hava direnci (C_d, A), yuvarlanma direnci | – | ❌ **Eksik** |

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

## Hâlâ eksik olanlar

1. **EPS fiziksel parametreleri** ($R_a$, $L_a$, $K_t$, $K_b$, $J_m$, $B_m$, $N$, $J_c$, $B_c$, $R_p$, $M_r$, $B_r$): Yu 2015 vermiyor, Arifin 2024 kara kutu. Seçenekler: (a) parametre tablosu olan bir EPS makalesi bulmak (Mehrabi et al., Proc. IMechE Part D, henüz doğrulanmadı), (b) tipik değerler seçip Simscape modelinin hız cevabını Arifin 2024'ün ölçülmüş modeline uydurmak ve bunu raporda "parametreler ölçülmüş motor cevabına göre ayarlandı" diye açıkça yazmak.
2. **Hava direnci ve yuvarlanma direnci** ($C_d$, $A$, $f_r$): boylamsal model (adım 10) için bir kaynak lazım.
3. **Çekiş motoru parametreleri:** aynı DC motor yapısı, farklı değerler; kaynak lazım.
