# Kaynaklar

Proje en az **2 dergi makalesi** istiyor; makalelerin PDF'leri teslim paketine girecek. Uydurma ya da yanlış künye çıkarsa rapor **0** alıyor.

Aşağıdaki makalelerin **var olduğu ve künyesi** yayıncının/dizinin kendi sayfasından kontrol edildi (19.12.2026). Notlar özet ve tablo bilgisine dayanıyor: **PDF'i indirip okumadan raporda kullanmayın**, künyeyi de son halinde yayıncı sayfasından tekrar kopyalayın.

PDF'leri `kaynaklar/pdf/` içine `<ilkyazar><yıl>.pdf` adıyla koyun (örn. `han2017.pdf`).

## Ana kaynaklar (çekirdek proje)

### 1. Han et al. 2017 – bisiklet modeli + direksiyon sistemi + PID, araç parametreleri var

- **Künye:** G. Han, W. Fu, W. Wang, Z. Wu, "The Lateral Tracking Control for the Intelligent Vehicle Based on Adaptive PID Neural Network," *Sensors*, vol. 17, no. 6, art. 1244, 2017. DOI: [10.3390/s17061244](https://doi.org/10.3390/s17061244) · Açık erişim: [PMC5492364](https://pmc.ncbi.nlm.nih.gov/articles/PMC5492364/)
- **Ne işe yarar:** Aracı 2 serbestlik dereceli bisiklet modeliyle modelliyor, direksiyondan dönüş hızına transfer fonksiyonu veriyor; direksiyon sistemini 2. dereceden model olarak tanımlıyor; yanal takip için PID kullanıyor. Yapımızın birebir benzeri.
- **Parametre tablosu (Table 1):** m = 1100 kg, I_z = 2850 kg·m², l_f = 1,15 m, l_r = 1,05 m, K_f = K_r = 32000 N/rad, v ≤ 60 km/h.
- **Dikkat:** K_f, K_r'nin tek lastik mi yoksa aks başına mı olduğunu makalede kontrol edin (bizim modelde aks başına C_f, C_r kullanıyoruz). Hız sınırı 60 km/h; biz 20 m/s (72 km/h) civarında çalışacağız, raporda not edin.
- **Kullanılacağı adımlar:** 5 (parametreler), 6–9 (bisiklet modeli ve TF), 19 (PID).

### 2. Yu et al. 2015 – şerit takip sisteminde EPS modeli

- **Künye:** J. Y. Yu, W. Kim, Y. S. Son, C. C. Chung, "Sliding Mode Control for an Electric Power Steering System in an Autonomous Lane Keeping System," *Journal of Institute of Control, Robotics and Systems*, vol. 21, no. 2, pp. 95–101, 2015. DOI: [10.5302/J.ICROS.2015.14.9003](https://doi.org/10.5302/J.ICROS.2015.14.9003) · PDF: [koreascience](https://koreascience.kr/article/JAKO201512841570928.pdf)
- **Ne işe yarar:** Otonom şerit takibinde EPS için 2. dereceden model (durumlar: direksiyon açısı ve açısal hızı, giriş: motor akımı). Direksiyon simidi açısı ≈ pinyon açısı varsayımı. Bizim iç halka modelinin gerekçesi.
- **Dikkat:** Makale büyük ihtimalle **Korece** (özet ve şekiller İngilizce). Sayısal EPS parametreleri "ticari sır" diye **verilmemiş**, parametreleri buradan alamayız. Model yapısını referans göstermek için kullanın.
- **Kullanılacağı adımlar:** 12–13 (EPS modeli), 16 (iç halka).

### 3. Arifin et al. 2024 – EPS DC motoru modeli ve kontrolü

- **Künye:** B. Arifin, A. A. Nugroho, E. N. Budisusila, M. Khosyi'in, "System Identification and Control Strategy on Electric Power Steering DC Motor," *Journal of Robotics and Control (JRC)*, vol. 5, no. 3, p. 655 (ilk sayfa), 2024. DOI: [10.18196/jrc.v5i3.21614](https://doi.org/10.18196/jrc.v5i3.21614) · PDF: [journal.umy.ac.id](https://journal.umy.ac.id/index.php/jrc/article/download/21614/9080)
- **Ne işe yarar:** EPS DC motorunun sistem tanılama ile modeli ve kontrol stratejisi. Simscape'teki EPS motoru (adım 12) için motor parametreleri / transfer fonksiyonu kaynağı olabilir.
- **Dikkat:** Sayfa aralığını ve verdiği motor parametrelerini PDF'ten kontrol edin.
- **Kullanılacağı adımlar:** 5, 12–14.

### 4. Xu et al. 2024 – yanal + boylamsal (hız) entegre kontrol

- **Künye:** J. Xu, J. Zhao, J. Zheng, H. Liu, "Intelligent Vehicle Trajectory Tracking Based on Horizontal and Vertical Integrated Control," *World Electric Vehicle Journal*, vol. 15, no. 11, art. 513, 2024. DOI: [10.3390/wevj15110513](https://doi.org/10.3390/wevj15110513) · Açık erişim (MDPI)
- **Ne işe yarar:** Yanal kontrol (MPC ile direksiyon) ile boylamsal kontrolü (hız profilini takip eden gaz/fren) birleştiriyor; MATLAB/Simulink + CarSim ile doğruluyor. Hız kontrolünü direksiyonla birlikte yapmamızın literatür dayanağı.
- **Kullanılacağı adımlar:** 21–24 (hız kontrolü), 41 (MPC bonus).

## Bonus kaynak (Kalman, zaman kalırsa)

### 5. Sun et al. 2022 – EKF ile kayma açısı kestirimi

- **Künye:** W. Sun, Z. Wang, J. Wang, X. Wang, L. Liu, "Research on a Real-Time Estimation Method of Vehicle Sideslip Angle Based on EKF," *Sensors*, vol. 22, no. 9, art. 3386, 2022. DOI: [10.3390/s22093386](https://doi.org/10.3390/s22093386) · Açık erişim: [PMC9101503](https://pmc.ncbi.nlm.nih.gov/articles/PMC9101503)
- **Ne işe yarar:** 2 serbestlik dereceli araç modeliyle (kayma açısı β, dönüş hızı γ) EKF tasarımı.
- **Parametreler (Table 2):** m = 1270 kg, I_z = 1536,7 kg·m² (sayfada birim yanlış yazılmış görünüyor), a = 1,015 m, b = 1,895 m; viraj sertlikleri için sayı verilmemiş.
- **Dikkat:** Cilt/sayı bilgisi DOI'den çıkarıldı, PDF'ten teyit edin.
- **Kullanılacağı adımlar:** 37–38.

## Kitaplar (model denklemleri için, dergi şartına sayılmaz)

- R. Rajamani, *Vehicle Dynamics and Control*, 2nd ed., Springer. Bisiklet modeli, şeritten sapma hatası (e_y, e_ψ) denklemleri, ileri hareket modeli.
- H. B. Pacejka, *Tire and Vehicle Dynamics*. Magic Formula lastik modeli (bonus).

## Henüz doğrulanmadı

- N. Mehrabi ve ark., EPS için gözlemci tabanlı bozucu bastırma kontrolcüsü, *Proc. IMechE Part D: Journal of Automobile Engineering* ([core.ac.uk](https://core.ac.uk/download/159785629.pdf)). EPS parametreleri içerebilir; künyesi kontrol edilmeden kullanmayın.

## Hala eksik olan

- **Hava direnci için C_d, ön alan A, yuvarlanma direnci katsayısı:** Han 2017'de yok. Çekiş motoru ve ileri hareket modeli için (adım 10, 14) ayrı bir kaynak lazım.
- **EPS motor parametreleri (R, L, K_t, K_b, J, B, dişli oranı):** Yu 2015'te yok; Arifin 2024'ü kontrol et, yoksa Mehrabi'ye bak.
