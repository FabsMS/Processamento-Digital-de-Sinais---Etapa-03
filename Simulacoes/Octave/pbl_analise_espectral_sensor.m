% =========================================================================
% PBL (Atividade 10 / Desafio): analise espectral de sinal sintetico
% realista de sensor de vibracao industrial.
% Motor 1755 rpm com desbalanceamento, desalinhamento, folgas, frequencia
% de linha 60 Hz, ressonancia estrutural em 420 Hz, ruido branco gaussiano
% e deriva de baixa frequencia.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros de aquisicao
% -------------------------------------------------------------------------
Fs = 2000;                                  % taxa de amostragem (Hz)
N  = 4096;                                  % comprimento (T = 2.048 s)
n  = 0:N-1;
t  = n / Fs;
df = Fs / N;

% -------------------------------------------------------------------------
% Frequencias caracteristicas
% -------------------------------------------------------------------------
rpm  = 1755;                                % rotacao real (com escorregamento)
fr   = rpm / 60;                            % = 29.25 Hz
fL   = 60.00;                               % linha eletrica
fres = 420.00;                              % ressonancia da carcaca

% -------------------------------------------------------------------------
% Amplitudes (m/s^2)
% -------------------------------------------------------------------------
A1  = 1.50;                                 % fundamental fr
A2  = 0.80;                                 % 2 fr (desalinhamento)
A3  = 0.30;                                 % 3 fr (folga)
AL  = 0.50;                                 % linha 60 Hz
Ar  = 0.40;                                 % ressonancia 420 Hz

% -------------------------------------------------------------------------
% Componentes deterministicas
% -------------------------------------------------------------------------
s = A1 * sin(2*pi*fr   * t) ...             % rotacao
  + A2 * sin(2*pi*2*fr * t) ...             % 2o harmonico
  + A3 * sin(2*pi*3*fr * t) ...             % 3o harmonico
  + AL * sin(2*pi*fL   * t) ...             % 60 Hz linha
  + Ar * sin(2*pi*fres * t);                % ressonancia

% -------------------------------------------------------------------------
% Ruido aditivo:  branco gaussiano + deriva de baixa frequencia
% -------------------------------------------------------------------------
randn('state', 42);
r_branco = 0.15 * randn(1, N);

% Deriva: ruido branco passa-baixa (filtro IIR de 1a ordem)
r_baixo_raw = 0.50 * randn(1, N);
r_baixo = filter(0.02, [1 -0.98], r_baixo_raw);

x = s + r_branco + r_baixo;

% -------------------------------------------------------------------------
% FFT com janela Hann
% -------------------------------------------------------------------------
w  = 0.5 * (1 - cos(2*pi*n/(N-1)));
X  = abs(fft(x .* w)) / N;
f  = (0:N-1) * Fs / N;
metade = 1:floor(N/2);

X_dB = 20*log10(X + 1e-12);

% -------------------------------------------------------------------------
% Identificacao dos picos
% -------------------------------------------------------------------------
freq_esperadas = [fr 2*fr 3*fr fL fres];
labels         = {'f_r (rotacao)', '2 f_r (desalin.)', '3 f_r (folga)', ...
                  '60 Hz (linha)', 'ressonancia'};
picos = zeros(1, length(freq_esperadas));
amp_picos = zeros(1, length(freq_esperadas));

for k = 1:length(freq_esperadas)
    fa = freq_esperadas(k);
    janela_busca = (f >= fa - 1.5) & (f <= fa + 1.5);
    idx = find(janela_busca);
    [valor, ip] = max(X(idx));
    idx_global = idx(ip);
    picos(k)     = f(idx_global);
    amp_picos(k) = X(idx_global);
end

% -------------------------------------------------------------------------
% Relatorio
% -------------------------------------------------------------------------
disp('=========================================================');
disp('PBL / Desafio - Analise espectral de sinal de sensor industrial');
disp('=========================================================');
disp(['Fs = ' num2str(Fs) ' Hz   N = ' num2str(N) ...
      '   T = ' num2str(N/Fs, '%.3f') ' s']);
disp(['Resolucao espectral df = ' num2str(df, '%.4f') ' Hz']);
disp(['Frequencia de Nyquist  = ' num2str(Fs/2) ' Hz']);
disp(' ');
disp(['Rotacao real: ' num2str(rpm) ' rpm  =>  f_r = ' ...
      num2str(fr, '%.3f') ' Hz']);
disp(' ');
disp('Picos identificados:');
disp('  Componente              Esperado    Medido       Amplitude');
for k = 1:length(freq_esperadas)
    printf('  %-22s  %6.2f Hz   %6.2f Hz   %8.4f\n', ...
           labels{k}, freq_esperadas(k), picos(k), amp_picos(k));
end
disp(' ');
disp('Verificacao critica: 2*f_r vs f_L');
disp(['  2*f_r = ' num2str(2*fr, '%.3f') ' Hz']);
disp(['  f_L   = ' num2str(fL, '%.3f') ' Hz']);
disp(['  Separacao: ' num2str(abs(fL-2*fr), '%.3f') ' Hz']);
disp(['  Resolucao  df = ' num2str(df, '%.4f') ' Hz']);
if df < abs(fL - 2*fr) / 2
    disp('  -> Resolucao SUFICIENTE para distinguir as duas componentes');
else
    disp('  -> Resolucao INSUFICIENTE (componentes se fundiriam)');
end
disp('=========================================================');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1300 1000], 'Color', 'white');

% Painel 1: sinal no tempo (0 a 0.5 s)
subplot(4, 1, 1);
plot(t, x, 'Color', '#1f77b4', 'LineWidth', 0.8);
grid on;
xlabel('Tempo (s)');
ylabel('Vibracao (m/s^2)');
title('Sinal de vibracao no tempo  -  janela de 0 a 0.5 s');
xlim([0 0.5]);

% Painel 2: espectro completo (escala linear)
subplot(4, 1, 2);
plot(f(metade), X(metade), 'Color', '#d62728', 'LineWidth', 1.0);
hold on;
cores_picos = {'#1f77b4', '#ff7f0e', '#2ca02c', '#9467bd', '#8c564b'};
for k = 1:length(picos)
    plot(picos(k), amp_picos(k), 'o', 'MarkerSize', 11, ...
         'MarkerEdgeColor', cores_picos{k}, 'LineWidth', 2);
end
hold off;
grid on;
xlabel('Frequencia (Hz)');
ylabel('|X(f)| / N');
title('Espectro completo  (0 a 1000 Hz)');
xlim([0 1000]);

% Painel 3: zoom em baixa frequencia (0 a 200 Hz)
subplot(4, 1, 3);
plot(f(metade), X(metade), 'Color', '#ff7f0e', 'LineWidth', 1.0);
hold on;
for k = 1:4
    plot(picos(k), amp_picos(k), 'o', 'MarkerSize', 11, ...
         'MarkerEdgeColor', cores_picos{k}, 'LineWidth', 2);
    text(picos(k)+1.5, amp_picos(k), labels{k}, ...
         'FontSize', 8, 'Color', cores_picos{k}, 'FontWeight', 'bold');
end
hold off;
grid on;
xlabel('Frequencia (Hz)');
ylabel('|X(f)| / N');
title('Zoom 0 a 200 Hz - harmonicos de rotacao e linha eletrica');
xlim([0 200]);

% Painel 4: espectro em dB
subplot(4, 1, 4);
plot(f(metade), X_dB(metade), 'Color', '#9467bd', 'LineWidth', 0.9);
hold on;
for k = 1:length(picos)
    plot(picos(k), 20*log10(amp_picos(k)), 'o', 'MarkerSize', 11, ...
         'MarkerEdgeColor', cores_picos{k}, 'LineWidth', 2);
end
hold off;
grid on;
xlabel('Frequencia (Hz)');
ylabel('|X(f)|  (dB)');
title('Espectro em dB - visualiza componentes fracas e piso de ruido');
xlim([0 1000]);
ylim([-80 5]);

sgtitle('PBL / Desafio - Analise espectral de sinal de sensor de vibracao', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim10_desafio_sinal_real.png');

disp('Figura salva em: Resultados/sim10_desafio_sinal_real.png');
