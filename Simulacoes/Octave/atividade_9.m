% =========================================================================
% Sinal sintetico simulando vibracao de motor a 1800 rpm (f_r = 30 Hz)
% com 2o e 3o harmonicos. Analise espectral revela o padrao tipico
% de diagnostico: desbalanceamento + desalinhamento + folgas.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros de aquisicao
% -------------------------------------------------------------------------
Fs = 1000;                                  % taxa de amostragem (Hz)
N  = 2048;                                  % numero de amostras
n  = 0:N-1;
t  = n / Fs;
df = Fs / N;                                % resolucao espectral

% -------------------------------------------------------------------------
% Componentes do sinal
% -------------------------------------------------------------------------
f1 = 30;                                    % rotacao do eixo (1800 rpm)
A1 = 1.00;                                  % desbalanceamento residual
A2 = 0.40;                                  % desalinhamento (2o harmonico)
A3 = 0.15;                                  % folga (3o harmonico)

x = A1 * sin(2*pi*f1   * t) ...
  + A2 * sin(2*pi*2*f1 * t) ...
  + A3 * sin(2*pi*3*f1 * t);

% -------------------------------------------------------------------------
% FFT com janela Hann
% -------------------------------------------------------------------------
w  = 0.5 * (1 - cos(2*pi*n/(N-1)));
X  = abs(fft(x .* w)) / N;
f  = (0:N-1) * Fs / N;
metade = 1:floor(N/2);

X_dB = 20*log10(X + 1e-12);
X_dB_rel = X_dB - max(X_dB(metade));        % em dB rel. ao fundamental

% -------------------------------------------------------------------------
% Identificacao dos picos esperados
% -------------------------------------------------------------------------
% Procura pico em cada banda esperada
freq_alvo = [f1 2*f1 3*f1];
picos = struct('f', {}, 'A', {}, 'dB', {});
for k = 1:length(freq_alvo)
    fa = freq_alvo(k);
    janela_busca = (f >= fa - 3) & (f <= fa + 3);
    idx = find(janela_busca);
    [valor, ip] = max(X(idx));
    idx_global = idx(ip);
    picos(k).f  = f(idx_global);
    picos(k).A  = X(idx_global);
    picos(k).dB = X_dB_rel(idx_global);
end

% -------------------------------------------------------------------------
% Relatorio
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 9 - Analise de harmonicos (vibracao de motor)');
disp('=========================================================');
disp(['Fs = ' num2str(Fs) ' Hz   N = ' num2str(N) ...
      '   T = ' num2str(N/Fs) ' s']);
disp(['Resolucao espectral df = Fs/N = ' num2str(df, '%.4f') ' Hz']);
disp(' ');
disp(['Rotacao nominal: 1800 rpm  =>  f_r = ' num2str(f1) ' Hz']);
disp(' ');
disp('Picos identificados:');
disp('  Esperado    Medido       Amp        dB rel.');
for k = 1:length(picos)
    printf('  %5.1f Hz   %6.2f Hz   %8.4f   %6.2f dB\n', ...
           freq_alvo(k), picos(k).f, picos(k).A, picos(k).dB);
end
disp(' ');
disp('Diagnostico inferido:');
disp('  - Pico em f_r: desbalanceamento');
disp('  - Pico em 2*f_r: desalinhamento');
disp('  - Pico em 3*f_r: folga generalizada');
disp('=========================================================');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1200 900], 'Color', 'white');

% Painel 1: sinal no tempo (0 a 0.3 s)
subplot(3, 1, 1);
plot(t, x, 'Color', '#1f77b4', 'LineWidth', 1.0);
grid on;
xlabel('Tempo (s)');
ylabel('Vibracao (m/s^2)');
title('Sinal de vibracao no tempo  -  janela de 0 a 0.3 s');
xlim([0 0.3]);

% Painel 2: espectro em escala linear (0 a 200 Hz)
subplot(3, 1, 2);
plot(f(metade), X(metade), 'Color', '#d62728', 'LineWidth', 1.2);
hold on;
% marcar os picos esperados
cores_picos = {'#1f77b4', '#ff7f0e', '#2ca02c'};
labels = {'f_r (30 Hz)', '2 f_r (60 Hz)', '3 f_r (90 Hz)'};
for k = 1:3
    plot(picos(k).f, picos(k).A, 'o', 'MarkerSize', 12, ...
         'MarkerEdgeColor', cores_picos{k}, 'LineWidth', 2);
    text(picos(k).f+2, picos(k).A, labels{k}, ...
         'FontSize', 9, 'Color', cores_picos{k}, 'FontWeight', 'bold');
end
hold off;
grid on;
xlabel('Frequencia (Hz)');
ylabel('|X(f)| / N');
title('Espectro de magnitude  (escala linear, 0 a 200 Hz)');
xlim([0 200]);

% Painel 3: espectro em dB
subplot(3, 1, 3);
plot(f(metade), X_dB_rel(metade), 'Color', '#9467bd', 'LineWidth', 1.0);
hold on;
for k = 1:3
    plot(picos(k).f, picos(k).dB, 'o', 'MarkerSize', 12, ...
         'MarkerEdgeColor', cores_picos{k}, 'LineWidth', 2);
end
hold off;
grid on;
xlabel('Frequencia (Hz)');
ylabel('|X(f)|  (dB rel. ao fundamental)');
title('Espectro em dB - harmonicos visiveis ate o piso de ruido numerico');
xlim([0 200]);
ylim([-70 5]);

sgtitle('Atividade 9 - Analise de harmonicos em sinal de vibracao mecanica', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim9_atividade9_harmonicos.png');

disp('Figura salva em: Resultados/sim9_atividade9_harmonicos.png');
