%% proje_baslat.m  -  Her MATLAB oturumunun başında BİR KEZ çalıştır.
% Proje klasörünü ve alt klasörlerini MATLAB yoluna ekler ve parametreleri yükler.
% Böylece hangi klasörde olursan ol, dosyalar birbirini adıyla bulur.

kok = fileparts(mfilename('fullpath'));
klasorler = strsplit(genpath(kok), pathsep);
klasorler = klasorler(~contains(klasorler, [filesep '.git']) & ~cellfun(@isempty, klasorler));
addpath(strjoin(klasorler, pathsep));

% 1) Ortak fiziksel parametreler (sahibi Ali), bu sırayla:
vehicle_prm;   % veh.*
eps_prm;       % epsP.*  (veh'e ihtiyaç duyar)
drive_prm;     % drv.*

% 2) 00_parametreler/ içindeki diğer bütün *_prm.m dosyaları (kontrolcü kazançları vb.)
%    Örn. ctrl_steer_prm.m (ctrlS.*), ctrl_speed_prm.m (ctrlV.*), yol_prm.m (yolP.*)
%    Yeni dosya ekleyince burayı değiştirmen GEREKMEZ, otomatik yüklenir.
ekler = dir(fullfile(kok, '00_parametreler', '*_prm.m'));
for k = 1:numel(ekler)
    ad = erase(ekler(k).name, '.m');
    if ~ismember(ad, {'vehicle_prm','eps_prm','drive_prm'})
        run(fullfile(ekler(k).folder, ekler(k).name));
    end
end

fprintf('Proje yolu eklendi, parametreler yüklendi: veh, epsP, drv');
if exist('ctrlS','var'), fprintf(', ctrlS'); end
if exist('ctrlV','var'), fprintf(', ctrlV'); end
if exist('yolP','var'),  fprintf(', yolP');  end
fprintf('\n');
