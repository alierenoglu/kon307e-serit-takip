# Görev ayrıntıları ve beklenen test sonuçları

Her adımın ne istediği, dosya adı, arayüzü ve bitiş ölçütü burada. **Kimin hangi adımı yaptığı burada değil, [`CALISMA.md`](../CALISMA.md)'nin 3. bölümünde.** Beklenen sayılar Python (scipy, python-control) ile bağımsız hesaplandı. Kendi kodun aynı sayıları bulmalı.

## 0. Ortak bilgiler

### Ortak modeller ve beklenen değerler (kendi kodunla bunları tekrar bul, tutuyorsa doğru yoldasın)

#### Araç (yanal), `A1_bicycle_ss.m`, Vx = `veh.Vx0` = 20 m/s
- Durumlar $x=[v_y;\ r;\ e_y;\ e_\psi]$, girişler $u=[\delta;\ \kappa;\ F_d]$, çıkışlar $[v_y;\ r;\ e_y;\ e_\psi;\ a_y]$
  $$\dot e_y=v_y+V_x e_\psi,\qquad \dot e_\psi=r-V_x\kappa$$
- `eig(A)`: **0, 0, −7.5426 ± 5.1265j**. $\delta\to r$ DC kazancı **3.942** (1° direksiyonda $r=0.0688$ rad/s). $\delta\to e_y$'de orijinde **iki kutup** var (çift integratör).
- Script `sys_bike` adlı `ss` nesnesini oluşturur: `sys_bike('e_y','delta')` gibi kullan.
- İşaret: `delta > 0` sola direksiyon, `kappa > 0` sola viraj, `e_y > 0` araç şerit ortasının solunda.

#### EPS (direksiyon motoru), iç halkanın plant'ı
Gerilim → ön teker açısı (13. adımda `B1_eps_tf.m` de aynısını hesaplıyor):
$$G_{eps}(s)=\frac{\delta(s)}{V(s)}=\frac{K_t\,g}{(Ls+R)(J_{eq}s^2+B_{eq}s+K_s)+K_t^2 s}$$
Değişkenler: `epsP.Kt`, `epsP.g`, `epsP.L`, `epsP.R`, `epsP.Jeq`, `epsP.Beq`. **İç halka tasarımında** `Ks = epsP.Ks_sa` (lastiğin geri getirme torkunun motor miline indirgenmiş yay karşılığı) kullanılır.
- Beklenen: kutuplar **−234.94, −9.55 ± 5.54j**, DC kazancı **0.490 °/V**. Gerilim ±`epsP.Vmax` = ±12 V ile sınırlı, yani sürekli halde en fazla ~5.9° teker açısı.
- Dayanıklılık için tasarımı ayrıca `Ks = 0` ve `Ks = 1.5*epsP.Ks_sa` ile de kontrol et.

## 2 · Simscape motorlar

### Adım 12: `B_simscape_motorlar/B1_eps.slx`. EPS motoru (Simscape) ✔ BİTTİ
- Foundation bloklarıyla, ayrı fiziksel parçalar halinde: Controlled Voltage Source, Resistor (`epsP.R`), Inductor (`epsP.L`), Rotational Electromechanical Converter (`epsP.Kt`), motor Inertia/Rotational Damper (`epsP.Jm`, `epsP.Bm`), Gear Box (`epsP.N`), kolon Inertia/Rotational Damper (`epsP.Jc`, `epsP.Bc`), Wheel and Axle (pinyon, `epsP.Rp`), kremayer Mass/Translational Damper (`epsP.Mr`, `epsP.Br`), araçsız testte Translational Spring (`epsP.Kr`), sensörler.
- Arayüz: giriş Step bloğu `V_komut` (genliği `V_test`), çıkışlar To Workspace (Timeseries) `delta_out` [rad], `i_out` [A], `w_out` [rad/s].
- Beklenen: motor yüksüz 12 V'ta $\omega_{ss} = 162.9$ rad/s, akım tepesi ≈ 28.2 A (t ≈ 0.012 s), sürekli akım 10.42 A. Yükle 1 V'ta son teker açısı 3.135°.
- **Durum:** Bitti, iki test de Python sonucuyla %0.1 içinde tuttu. Model repoda, başkaları açıp kullanabilir (sadece değiştirmesin). Basamak zamanı `V_komut` bloğunda 0.1 s.

### Adım 13: `B_simscape_motorlar/B1_eps_tf.m`. EPS transfer fonksiyonu ve model doğrulama
Eski `B1_build.m` taslağı kullanılmıyor, bu adım sıfırdan ve kısa bir script olarak yapılır. `B1_eps.slx` hazır ve doğrulanmış, **değiştirilmez, sadece çalıştırılır.**
- Transfer fonksiyonunu (motor gerilimi → ön teker açısı) elle türet ve adımları yorum satırlarında yaz, raporda kullanılacak:
  $$\frac{\delta(s)}{V(s)}=\frac{K_t\,g}{(Ls+R)(J_{eq}s^2+B_{eq}s+K_s)+K_t^2 s}$$
  Parametreler `epsP.Kt`, `epsP.g`, `epsP.L`, `epsP.R`, `epsP.Jeq`, `epsP.Beq` değişkenlerinden okunur. İki durum: `Ks = epsP.Ks_rack` (araçsız) ve `Ks = epsP.Ks_sa` (araçlı, 16. adımda kullanılıyor).
- `V_test = 1;` yap, `out = sim('B1_eps');` ile modeli çalıştır (basamak 0.1 s'de, çıkış `out.delta_out`, rad). Aynı basamağı transfer fonksiyonuna da ver (`Ks_rack` ile) ve iki eğriyi aynı grafikte çiz: `rapor/sekiller/B1_eps_tf.png`.
- **Beklenen değerler:**
  - `Ks_rack`: kutuplar −234.92, −18.06, −1.055; son açı **3.135°**. Simscape modeli t = 0.6 / 1.1 / 2.1 / 4.1 / 9.0 s'de 1.1605 / 1.9687 / 2.7293 / 3.0862 / 3.1347° veriyor.
  - `Ks_sa`: kutuplar −234.94, −9.55 ± 5.54j, DC kazancı **0.490 °/V**.
  - PASS: kutuplar ±%0.5, Simscape ile transfer fonksiyonu arasındaki en büyük fark < 0.01°.

### Adım 14: `B_simscape_motorlar/B2_drive.slx`. Çekiş motoru
- Aynı DC motor yapısı, Foundation bloklarıyla: Controlled Voltage Source (girişi Simulink-PS Converter'dan `u_gaz`), Resistor (`drv.R`), Inductor (`drv.L`), Rotational Electromechanical Converter (`drv.Kt`), Inertia (`drv.J`), Rotational Damper (`drv.B`), Electrical Reference, Mechanical Rotational Reference, Solver Configuration, Current Sensor.
- **Araca bağlantı (bu yöntemi kullan):** motor mili hızı araç hızından gelir: $\omega_m = G\,V_x/r_w$. Bunun için Ideal Angular Velocity Source (girişi `Vx*drv.G/veh.rw`) + aradaki Ideal Torque Sensor. Ölçülen tork $T$ ise çekiş kuvveti:
  $$F_{cekis}=\frac{G\,T}{r_w}$$
  Böylece arayüz: giriş `u_gaz` [V] ve `Vx` [m/s], çıkış `F_cekis` [N] ve `i_drv` [A]. Bunu bir Subsystem yap (adı `cekis_motoru`), 15. adımda `main.slx`'e kopyalanacak.
- Test için aynı modelde `A2_longitudinal` döngüsünü kopyala (kütle, hava ve yuvarlanma direnci MATLAB Function `direnc`), F_cekis'i oraya bağla. Kütleye rotor ataleti eklenmesin, Simscape tarafında zaten var.
- **Beklenen değerler (araç durgun, `u_gaz` = 50 V basamak t = 0'da):** akım tepesi ≈ **166 A** (başta), `v(10 s) = 4.01`, `v(30 s) = 6.01`, `v(60 s) = 6.29`, son hız **6.305 m/s**, son akım **40.6 A**. 300 V'ta en yüksek hız **39.9 m/s** (143.5 km/h). PASS ölçütü ±%1.
- `u_gaz`'ı `[-drv.V, drv.V]` ile sınırla. Negatif gerilim frenleme demek.

### Adım 15: `main.slx`. İki motoru araç modeline bağla
`A_vehicle` + `B1_eps` (kremayer yayı çıkarılır, yerine hizalama torku $T_{sa}=(t_p+t_m)F_{yf}$ gelir) + `cekis_motoru` subsystem'i. Girişler motor gerilimleri (`V_eps`, `u_gaz`). Arayüz tablosu `CALISMA.md` 5. bölümde.

## 3 · Direksiyon kontrolü

### Adım 16: `C_direksiyon_kontrolu/C1_inner.m`. İç halka (teker açısı kontrolü)
- Giriş `delta_ref`, ölçülen `delta`, çıkış `V_eps` (±12 V doyum + integral varsa anti-windup).
- Root locus ile tasarla (PI, PID veya lead + integral). Türev varsa türevi **ölçüm üzerinden** al, referans basamağında gerilim sıçramasın. Tasarım kararlarını yaz.
- **Ölçüt:** 1° basamakta aşım ≤ %10, yerleşme (%2) ≤ 0.5 s, kalıcı hata 0, $|V_{eps}|\le 12$ V (doyuma girmeden). Ön hesap bu ölçütün ulaşılabilir olduğunu gösteriyor. Ulaşamazsan nedenini göster ve "Ali'ye ölçütü sor" de.
- Kazançlar `ctrlS.Kp_i`, `ctrlS.Ki_i`, `ctrlS.Kd_i` (ve filtre sabiti).

### Adım 17: `C1_inner_bode.m`. İç halka kapalı çevrim Bode'u, bant genişliği (−3 dB)
Bu bant genişliği, dış halkanın en az 5 kat daha yavaş tasarlanması için kullanılacak.

### Adım 18: `C2_outer_analysis.m`. Dış halka açık çevrim analizi
- İleri bakma hatası: $e_L = e_y + L_a\,e_\psi$ (`ctrlS.La`, metre; seçimini gerekçelendir, tipik 5-20 m). Plant: $\delta_{ref}\to e_L$, önce **ideal iç halka** ($\delta=\delta_{ref}$) ile, 20 m/s'de.
- Root locus, Bode, Nyquist, kazanç payı ve faz payı (`margin`). Çift integratör ve $L_a$'nın faz payına etkisini yorumla ($L_a$ bir sıfır ekler).

### Adım 19: `C2_outer.m`. Dış halka PID
- Giriş $e_L$, çıkış `delta_ref`. Kazançlar `ctrlS.Kp_o`, `ctrlS.Ki_o`, `ctrlS.Kd_o`.
- **Ölçüt:** 0.5 m kaymış başlangıçta aşım ≤ %10, yerleşme ≤ 2 s, kazanç payı ≥ 6 dB, faz payı ≥ 45°.
- İşareti simülasyonla kontrol et: araç solda başlıyorsa ($e_y=+0.5$) sağa dönüp ($\delta<0$) şeride gelmeli.

### Adım 20: `C3_cascade.slx` + `C3_build.m` (kurulum) + `C3_cascade_test.m` (test). İç + dış halka birlikte
- Kendi Simulink modelin: State-Space bloğu (A1_bicycle_ss'in A, B, C, D'si), Transfer Fcn bloğu ($G_{eps}$, `Ks = epsP.Ks_sa`), iki kontrolcün, ±12 V Saturation.
- Aynı grafikte: ideal iç halka ve gerçek iç halka cevapları. Fark yorumlanır.
- Simscape EPS modeli (`B1_eps.slx`) hazır olunca Transfer Fcn yerine onu kullanıp tekrar karşılaştırma ileride yapılacak, şimdi gerek yok.

## 4 · Hız kontrolü

### Adım 21: `D_hiz_kontrolu/D1_speed.m` (+ gerekiyorsa `D1_speed.slx`). Hız PI
- Plant: `B2_drive` + araç boyuna modeli. `B2_drive` bitmeden başlamak istersen önce `A2_longitudinal` modeliyle (girişi doğrudan kuvvet) tasarla, sonra motoru ekleyip tekrar kontrol et. Giriş `v_hedef`, çıkış `u_gaz` (PI + **anti-windup**, çıkış ±`drv.V`).
- Tasarımı 20 m/s etrafında doğrusallaştırarak yap ve gerekçesini yaz (kutup yerleşimi veya root locus). Kazançlar `ctrlV.Kp`, `ctrlV.Ki` (`00_parametreler/ctrl_speed_prm.m`).
- Ölçüt: 20 → 25 m/s basamakta aşım ≤ %5, yerleşme ≤ 10 s, kalıcı hata 0, akım 600 A'yı aşmıyor (aşıyorsa göster ve yorumla).

### Adım 22: `D_hiz_kontrolu/D2_road.m`. Yol profili
- Yol mesafesine `s` [m] göre eğrilik: düz → giriş kıvrımı (klotoid, κ doğrusal artar) → sabit viraj → çıkış kıvrımı → düz. Örnek: 200 m düz, 50 m geçiş, R = 150 m viraj 150 m, 50 m geçiş, 300 m düz.
- Çıktı: `yol.s`, `yol.kappa` dizileri, `D_hiz_kontrolu/yol_profili.mat` dosyasına kaydet. Grafik: κ(s).
- İşaret: `kappa > 0` sola viraj.

### Adım 23: hedef hız kuralı (MATLAB Function bloğu, `D3_speed_rule.slx` veya fonksiyon dosyası `D3_speed_rule.m`)
$$v_{hedef}=\min\!\left(v_{set},\ \sqrt{\frac{a_{max}}{\max(|\kappa_{ileri}|,\ 10^{-6})}}\right)$$
- `kappa_ileri` = aracın `yolP.L_ileri` metre önündeki yol eğriliği (`yol` tablosundan, `s + L_ileri` noktasında).
- `yolP.v_set`, `yolP.a_max`, `yolP.L_ileri` değerleri `00_parametreler/yol_prm.m` içinde. Seçimin gerekçesini yaz (konfor için tipik yanal ivme sınırı ve frenleme mesafesinden).
- Hedef hızdaki ani sıçramaları yumuşatmak için ivme sınırı (Rate Limiter) ekle.
- Örnek kontrol: κ = 1/150, a_max = 2 m/s² → √300 = **17.3 m/s**.

### Adım 24: `D4_full.slx`. Direksiyon ve hız kontrolü birlikte
`main.slx` + direksiyon kontrolcüsü (`ctrlS`) + hız kontrolcüsü (`ctrlV`) + hız kuralı ve yol profili (`yolP`, `yol`). Kazançlar hazır olmadan geçici kazançlarla kurulur, `ctrlS`/`ctrlV` dolunca kendiliğinden güncellenir. Grafik: $e_y$, $\delta$, $v$, $v_{hedef}$, `u_gaz` aynı figürde.

## 5 · Senaryolar ve testler

### Adım 25: `E_senaryolar_testler/E1_offset.m`. Senaryo 1
0.5 m kaymış başlama, sabit 20 m/s, düz yol. Grafikler: $e_y$, $e_\psi$, $\delta$, $V_{eps}$. Ölçütler sağlanıyor mu yorumu.

### Adım 26: `E2_lanechange.m`. Senaryo 2
3.5 m şerit değiştirme: yumuşak bir yanal referans $y_{ref}(t)$ (5. dereceden polinom veya Xu 2024'teki çift şerit değiştirme, denk. 33), kontrolcüye $e_y - y_{ref}$ girer. Grafikler + en büyük $a_y$ (konfor: ≤ 0.3g).

### Adım 27: `E3_curve.m`. Senaryo 3 (`D4_full.slx` hazır olunca)
Virajlı yol + otomatik hız. Grafikler: $v$, $v_{hedef}$, $e_y$, $\delta$, $a_y$.

### Adım 29: `E5_disturbance.m`. Bozucular (iki parça)
- **29a, hemen yapılabilir (hız döngüsü, `D1_speed` modeli):** yokuş ($F = m g \sin\theta$, %5 eğim basamağı) ve karşı rüzgar (hava direncinde $v \to v + v_w$). Hız düşüşü ve toparlanma süresi.
- **29b, 20. adım bitince (direksiyon döngüsü, `C3_cascade` modeli):** yan rüzgar ($F_d$ basamağı), yanal yol eğimi ($F_d = m g \sin\phi$), $e_y$ ölçümünde ani 0.2 m sıçrama. Her biri için grafik + yorum.

### Adım 30: `E6_noise.m`. Gürültü + filtre (iki parça)
- **30a, hemen yapılabilir:** hız ölçümüne beyaz gürültü (Band-Limited White Noise), `u_gaz` üzerindeki etkisi.
- **30b, 20. adım bitince:** $e_y$ ve $e_\psi$ ölçümüne beyaz gürültü + birinci dereceden alçak geçiren filtre. Filtreli/filtresiz karşılaştırma, kesim frekansının gerekçesi.

### Adım 28: `E4_uncertainty.m`. ±%10 parametre belirsizliği
`veh.m`, `veh.Iz`, `veh.Cf`, `veh.Cr`, `epsP.R`, `epsP.Kt`, `epsP.Jeq` için ±%10 (köşe noktaları veya Monte Carlo). Senaryo 1 ve 3'ü her kombinasyonla tekrar çalıştır. Zarf grafiği + aşım ve yerleşme süresi tablosu. Parametreler sayı gömülmeden değişkenlerle kullanıldıysa bu döngü kendiliğinden çalışır.

### Adım 31: `E7_ST.m`. Duyarlılık analizi
Dış halka için (Ege'nin 19. adımdaki kazançlarıyla, `ctrlS`) $S = 1/(1+L)$ ve $T = L/(1+L)$ Bode'ları. Düşük frekansta bozucu bastırma, yüksek frekansta gürültü bastırma yorumu, $\|S\|_\infty$ (tepe değeri).

## 7 · Bonus (zaman kalırsa)
37-38 Kalman filtresi (yanal durumları gürültülü ölçümden kestirme, MATLAB Function), 39 hıza göre kazanç programlama, 40 Pacejka lastik / ıslak yol, 41 MPC. Ayrıntılar başlanınca eklenecek.
