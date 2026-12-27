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

## 27.12.2026 – Adım 12
- Yapılan: `B1_eps.slx` (EPS motoru, Gear Box, kolon, Wheel and Axle, kremayer, sensörler), Foundation blokları, bütün değerler `epsP.*` değişkenleriyle.
- Test: yüksüz 12 V: ω_ss beklenen 162.9 / çıkan 162.9 rad/s, akım tepesi 28.20 / 28.20 A → PASS. Yüklü 1 V: δ(9 s) beklenen 3.1347° / çıkan 3.1347° → PASS.
- Adım 12 bitti.
- Sıradaki: Adım 15 (`main.slx`, EPS'yi araç modeline bağlama).

## 19-20.12.2026 – Adım 3-11
- Repo, parametreler, A1/A2/A_vehicle modelleri. Testler: r_ss = 0.0688 rad/s, v(300 s) = 27.43 m/s → PASS.
