% IS-Lab1. Klasifikavimas naudojant perceptrona
% Obuoliai (d = 1) ir kriaušės (d = -1) pagal du požymius:
%   x1 - spalva (vidutinė HSV atspalvio reikšmė)
%   x2 - apvalumas (4*pi*plotas/perimetras^2)
clear; clc; close all;

% Požymių šaltinis:
%   false - požymiai skaičiuojami iš paveikslėlių (reikia Image Processing Toolbox)
%   true  - požymiai nuskaitomi iš Data.txt (formatas: požymis1, požymis2, norimas_atsakymas)
naudoti_data_txt = false;

%% 1. Mokymo pavyzdžių rinkinys

folder = fileparts(mfilename('fullpath'));
if isempty(folder) || contains(folder, 'Editor_')
    % running unsaved/selected code: use the fixed folder instead
    folder = 'C:\Users\20222613\Downloads\IS-Lab1-master';
end
if ~naudoti_data_txt
    % Obuolių paveikslėliai
    % Obuolių paveikslėliai
    A1 = imread(fullfile(folder, 'apple_04.jpg'));
    A2 = imread(fullfile(folder, 'apple_05.jpg'));
    A3 = imread(fullfile(folder, 'apple_06.jpg'));
    A4 = imread(fullfile(folder, 'apple_07.jpg'));
    A5 = imread(fullfile(folder, 'apple_11.jpg'));
    A6 = imread(fullfile(folder, 'apple_12.jpg'));
    A7 = imread(fullfile(folder, 'apple_13.jpg'));
    A8 = imread(fullfile(folder, 'apple_17.jpg'));
    A9 = imread(fullfile(folder, 'apple_19.jpg'));
    % Kriaušių paveikslėliai
    P1 = imread(fullfile(folder, 'pear_01.jpg'));
    P2 = imread(fullfile(folder, 'pear_02.jpg'));
    P3 = imread(fullfile(folder, 'pear_03.jpg'));
    P4 = imread(fullfile(folder, 'pear_09.jpg'));

    % Kiekvienam paveikslėliui apskaičiuojama spalva ir apvalumas
    vaizdai = {A1, A2, A3, A4, A5, A6, A7, A8, A9, P1, P2, P3, P4};
    X1_visi = zeros(1, numel(vaizdai));
    X2_visi = zeros(1, numel(vaizdai));
    for k = 1:numel(vaizdai)
        X1_visi(k) = spalva_color(vaizdai{k});        % spalva
        X2_visi(k) = apvalumas_roundness(vaizdai{k}); % apvalumas
    end
    D_visi = [1 1 1 1 1 1 1 1 1 -1 -1 -1 -1];
else
    duomenys = load('Data.txt');   % 13 eilučių x 3 stulpeliai
    X1_visi = duomenys(:, 1)';
    X2_visi = duomenys(:, 2)';
    D_visi  = duomenys(:, 3)';
end
pavadinimai = {'apple_04','apple_05','apple_06','apple_07','apple_11','apple_12', ...
               'apple_13','apple_17','apple_19','pear_01','pear_02','pear_03','pear_09'};

% Kaip šablone: mokymui imami 3 obuoliai (A1, A2, A3) ir 2 kriaušės (P1, P2)
mok = [1 2 3 10 11];
x1 = X1_visi(mok);
x2 = X2_visi(mok);
P  = [x1; x2];          % požymių matrica 2x5
T  = D_visi(mok);       % norimi atsakymai: [1 1 1 -1 -1]
N  = numel(T);

%% 2. Pradinės parametrų reikšmės (atsitiktinės)
w1 = randn(1);
w2 = randn(1);
b  = randn(1);
eta = 0.1;              % mokymo žingsnis, 0 < eta < 1
fprintf('Pradiniai parametrai: w1 = %.4f, w2 = %.4f, b = %.4f\n', w1, w2, b);

%% 3. Perceptrono išėjimas su pradiniais parametrais ir bendra klaida
e = 0;
for n = 1:N
    v = x1(n)*w1 + x2(n)*w2 + b;   % svertinė suma
    if v > 0
        y = 1;
    else
        y = -1;
    end
    e = e + abs(T(n) - y);         % klaidų modulių suma
end
fprintf('Bendra klaida prieš mokymą: %d\n', e);

%% 4. Mokymo algoritmas
epocha = 0;
max_epochu = 100000;               % apsauga, jei duomenys nebūtų tiesiškai atskiriami
while e ~= 0 && epocha < max_epochu
    epocha = epocha + 1;

    % Einama per visus mokymo pavyzdžius ir atnaujinami parametrai
    for n = 1:N
        % išėjimas einamajam pavyzdžiui
        v = x1(n)*w1 + x2(n)*w2 + b;
        if v > 0
            y = 1;
        else
            y = -1;
        end
        % momentinė klaida
        e_n = T(n) - y;
        % parametrų atnaujinimas
        w1 = w1 + eta*e_n*x1(n);
        w2 = w2 + eta*e_n*x2(n);
        b  = b  + eta*e_n;
    end

    % Patikriname atnaujintus parametrus su visais mokymo pavyzdžiais
    e = 0;
    for n = 1:N
        v = x1(n)*w1 + x2(n)*w2 + b;
        if v > 0
            y = 1;
        else
            y = -1;
        end
        e = e + abs(T(n) - y);
    end
end

if e == 0
    fprintf('Mokymas baigtas po %d epochų.\n', epocha);
else
    fprintf('Per %d epochų klaida nepasiekė 0 (liko %d).\n', epocha, e);
end
fprintf('Galutiniai parametrai: w1 = %.4f, w2 = %.4f, b = %.4f\n', w1, w2, b);

%% 5. Patikrinimas su visais 13 pavyzdžių (8 iš jų mokyme nedalyvavo)
fprintf('\n%-10s %9s %9s %4s %4s\n', 'Vaizdas', 'x1', 'x2', 'd', 'y');
teisingi = 0;
for k = 1:numel(D_visi)
    v = X1_visi(k)*w1 + X2_visi(k)*w2 + b;
    if v > 0
        y = 1;
    else
        y = -1;
    end
    zyma = '';
    if ismember(k, mok), zyma = ' (mokymo)'; end
    fprintf('%-10s %9.5f %9.5f %4d %4d%s\n', pavadinimai{k}, X1_visi(k), X2_visi(k), D_visi(k), y, zyma);
    teisingi = teisingi + (y == D_visi(k));
end
fprintf('Teisingai suklasifikuota: %d iš %d\n', teisingi, numel(D_visi));

%% 6. Grafikas: pavyzdžiai ir skiriamoji tiesė x2 = -(w1/w2)*x1 - b/w2
figure; hold on; grid on;
obuol = D_visi == 1;
plot(X1_visi(obuol),  X2_visi(obuol),  'ro', 'MarkerSize', 8, 'DisplayName', 'Obuoliai');
plot(X1_visi(~obuol), X2_visi(~obuol), 'gx', 'MarkerSize', 10, 'LineWidth', 2, 'DisplayName', 'Kriaušės');
plot(x1, x2, 'ks', 'MarkerSize', 13, 'DisplayName', 'Mokymo pavyzdžiai');
xr = [min(X1_visi)-0.05, max(X1_visi)+0.05];
plot(xr, -(w1/w2)*xr - b/w2, 'b-', 'LineWidth', 1.5, 'DisplayName', 'Skiriamoji tiesė');
xlabel('x_1 (spalva)'); ylabel('x_2 (apvalumas)');
ylim([min(X2_visi)-0.05, max(X2_visi)+0.05]);
legend('Location', 'best');
title('Perceptrono klasifikavimas: obuoliai ir kriaušės');