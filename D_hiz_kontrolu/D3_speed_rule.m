function v_hedef = D3_speed_rule(kappa_ileri, v_set, a_max)
%D3_SPEED_RULE  Virajın eğriliğine göre hedef hız (adım 23).
%   v_hedef = min(v_set, sqrt(a_max/|kappa_ileri|)); kappa ~ 0 iken sıfıra bölmeyi önler.
v_hedef = min(v_set, sqrt(a_max / max(abs(kappa_ileri), 1e-6)));
end