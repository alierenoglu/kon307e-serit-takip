%% eps_prm.m  -  (değişken adı epsP: MATLAB'in yerleşik eps fonksiyonuyla çakışmasın diye)
%  Elektrikli direksiyon (EPS) parametreleri, kolon tipi EPS
% Kaynak:
%   A. Marouf, C. Sentouh, M. Djemaï, P. Pudlo, "Control of an Electric Power
%   Assisted Steering System Using Reference Model," 50th IEEE Conference on
%   Decision and Control and European Control Conference (CDC-ECC), Orlando,
%   2011, pp. 6684-6690. Tablo I.
% Model yapısı: J. Y. Yu et al., J. Inst. Control Robot. Syst., 21(2), 2015, denk. 1-7.
%
% Simscape zinciri: gerilim kaynağı -> R, L -> elektromekanik dönüştürücü (Kt)
%   -> motor ataleti Jm, sönüm Bm -> dişli N -> kolon ataleti Jc, sönüm Bc
%   -> pinyon (Rp) -> kremayer kütlesi Mr, sönüm Br -> ön teker açısı delta = x_r / epsP.NL
%
% Doğrulama (bizim hesap): 12 V'ta ideal boşta hız V/Kt ~ 2290 rpm. Arifin et al. 2024'teki
% ölçülmüş EPS DC motoru (Honda Brio) 12 V'ta 2500 rpm -> aynı mertebe.

%% Motor (elektrik)
epsP.R   = 0.37;      % [Ohm]        motor direnci                  (Marouf 2011, Tablo I)
epsP.L   = 0.0015;    % [H]          motor endüktansı               (Marouf 2011, Tablo I)
epsP.Kt  = 0.05;      % [N*m/A]      tork sabiti (= zıt EMK sabiti, V*s/rad) (Marouf 2011, Tablo I)
epsP.Vmax = 12;       % [V]          araç aküsü; kontrolcü çıkışı +-12 V ile sınırlanacak

%% Motor (mekanik)
epsP.Jm  = 0.0004;    % [kg*m^2]     motor ataleti                  (Marouf 2011, Tablo I)
epsP.Bm  = 0.0032;    % [N*m/(rad/s)] motor mili viskoz sönüm       (Marouf 2011, Tablo I)
epsP.Fm  = 0.056;     % [N*m]        motor sürtünmesi (Coulomb)     (Marouf 2011, Tablo I)
epsP.N   = 13.65;     % [-]          motor dişli oranı              (Marouf 2011, Tablo I)

%% Direksiyon kolonu
epsP.Jc  = 0.04;      % [kg*m^2]     kolon ataleti                  (Marouf 2011, Tablo I)
epsP.Bc  = 0.072;     % [N*m/(rad/s)] kolon viskoz sönüm            (Marouf 2011, Tablo I)
epsP.Kc  = 115;       % [N*m/rad]    kolon (burulma çubuğu) sertliği (Marouf 2011, Tablo I)
epsP.Fc  = 0.027;     % [N*m]        kolon sürtünmesi               (Marouf 2011, Tablo I)

%% Kremayer ve pinyon
epsP.Mr  = 32;        % [kg]         kremayer kütlesi               (Marouf 2011, Tablo I)
epsP.Br  = 3820;      % [N/(m/s)]    kremayer viskoz sönüm          (Marouf 2011, Tablo I)
epsP.Rp  = 0.007;     % [m]          pinyon yarıçapı                (Marouf 2011, Tablo I)
epsP.Kr  = 43000;     % [N/m]        lastik yay katsayısı, kremayere indirgenmiş (Marouf 2011, Tablo I)
% DİKKAT: Araç modeline bağlarken Kr KULLANILMAZ (=0): yolun geri itmesi zaten
% hizalama torku T_sa = (tp+tm)*F_yf ile araç modelinden gelecek. Kr sadece EPS'i
% araçsız tek başına test ederken (adım 12) kullanılabilir. Raporda açıklayın.

%% Ön teker açısına çeviri
% delta = x_r / NL ve direksiyon oranı i_s = NL / Rp  ->  NL = i_s * Rp
epsP.NL  = 16 * epsP.Rp;  % [m] ~0.112 m, eşdeğer rot kolu (vehicle_prm.m'deki i_s = 16'dan türetildi)

%% Türetilmiş: motor miline indirgenmiş eşdeğer atalet ve sönüm (elle TF için, adım 13)
% (Kolon rijit kabul: Yu 2015'teki gibi direksiyon simidi açısı ~ pinyon açısı)
epsP.Jeq = epsP.Jm + (epsP.Jc + epsP.Mr*epsP.Rp^2)/epsP.N^2;   % ~6.23e-4 kg*m^2
epsP.Beq = epsP.Bm + (epsP.Bc + epsP.Br*epsP.Rp^2)/epsP.N^2;   % ~4.59e-3 N*m*s/rad

%% Türetilmiş: motor açısı -> teker açısı ve yay sertlikleri (motor miline indirgenmiş)
epsP.g       = epsP.Rp/(epsP.N*epsP.NL);         % [-] delta = g*theta_m, g = 1/(N*i_s) ~ 1/218.4
epsP.Ks_rack = epsP.Kr*epsP.Rp^2/epsP.N^2;       % [N*m/rad] ~0.0113, SADECE araçsız tek başına test (adım 12-13)
% Hizalama torku T_sa = (tp+tm)*Cf*delta (yaklaşık, v_y = r = 0 kabulü) motor miline indirgenince:
if exist('veh','var')
    epsP.Ks_sa = (veh.tp+veh.tm)*veh.Cf/(veh.i_s^2*epsP.N^2);   % [N*m/rad] ~0.0723, iç halka tasarım modeli (adım 16)
end
% EPS transfer fonksiyonu (Burakhan, adım 13), Ks = Ks_rack veya Ks_sa:
%   delta(s)/V(s) = Kt*g / ( (L s + R)(Jeq s^2 + Beq s + Ks) + Kt^2 s )
