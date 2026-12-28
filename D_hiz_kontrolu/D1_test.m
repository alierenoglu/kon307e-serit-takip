% Proje kökünden: run('D_hiz_kontrolu/D1_test.m')
% run aynı adlı SLX dosyasını önce bulduğu için M dosyasını açıkça seç.
run(fullfile(fileparts(mfilename('fullpath')),'..','proje_baslat.m'));
eval(fileread(fullfile(fileparts(mfilename('fullpath')),'D1_speed.m')));
