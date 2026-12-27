# İlerleme: Ali

Adımlar: 1, 15, 22, 23, 24, 27, 28, 32, 34, 36, 37-38 (güncel liste `CALISMA.md` 3. bölümde)

Her oturumun sonunda **en üste** yeni bir giriş ekle. Şablon:

```
## GG.AA.YYYY – Adım N
- Yapılan:
- Test: beklenen ... / çıkan ... → PASS/FAIL
- Sorun / not:
- Sıradaki:
```

---

## 28.12.2026 – Adım 15 (EPS kısmı)
- Yapılan: `main.slx` oluşturuldu (B1_eps kopyası + A_vehicle blokları). Kremayer yayı çıkarıldı; yerine lastik hizalama kuvveti: MATLAB Function `hizalama`, $F_{kremayer} = -(t_p+t_m)F_{yf}/N_L$, Ideal Force Source ile kremayere. Teker açısı (`NL_ters`) araca direksiyon girişi olarak bağlandı, elle verilen `delta` Step bloğu kaldırıldı. Araç 20 m/s'de sabit (F_cekis = 20 m/s'deki toplam direnç).
- Test (1 V, 20 m/s): δ_ss beklenen 0.5085° / çıkan 0.5085°, r_ss 0.03499 / 0.03499 rad/s, i_ss 2.7027 / 2.7027 A, tepe δ(0.6 s) 0.5754 / 0.5754° → PASS.
- Sıradaki: 15'in çekiş motoru kısmı Burakhan'ın 14. adımını bekliyor. Bu arada 22 (yol profili) ve 23 (hız kuralı).

## 27.12.2026 – Adım 12
- Yapılan: `B1_eps.slx` (EPS motoru, Gear Box, kolon, Wheel and Axle, kremayer, sensörler), Foundation blokları, bütün değerler `epsP.*` değişkenleriyle.
- Test: yüksüz 12 V: ω_ss beklenen 162.9 / çıkan 162.9 rad/s, akım tepesi 28.20 / 28.20 A → PASS. Yüklü 1 V: δ(9 s) beklenen 3.1347° / çıkan 3.1347° → PASS.
- Adım 12 bitti.
- Sıradaki: Adım 15 (`main.slx`, EPS'yi araç modeline bağlama).

## 19-20.12.2026 – Adım 3-11
- Repo, parametreler, A1/A2/A_vehicle modelleri. Testler: r_ss = 0.0688 rad/s, v(300 s) = 27.43 m/s → PASS.
