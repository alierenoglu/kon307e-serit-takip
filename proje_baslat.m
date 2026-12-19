%% proje_baslat.m  -  Her MATLAB oturumunun başında BİR KEZ çalıştır.
% Proje klasörünü ve alt klasörlerini MATLAB yoluna ekler ve parametreleri yükler.
% Böylece hangi klasörde olursan ol, dosyalar birbirini adıyla bulur.

kok = fileparts(mfilename('fullpath'));
addpath(genpath(kok));
rmpath(genpath(fullfile(kok, '.git')));

vehicle_prm;   % veh.*
eps_prm;       % epsP.*
drive_prm;     % drv.*

fprintf('Proje yolu eklendi, parametreler yüklendi: veh, epsP, drv\n');
