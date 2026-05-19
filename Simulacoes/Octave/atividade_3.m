% =========================================================================
% Demonstra o fenomeno de aliasing: uma senoide analogica de 70 Hz
% amostrada com duas taxas distintas (400 Hz e 100 Hz) produz espectros
% completamente diferentes -- a violacao de Nyquist (Fs < 2 f0) causa
% rebatimento da frequencia para  fap = |f0 - Fs| = 30 Hz.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros gerais
% -------------------------------------------------------------------------
f0 = 70;                                    % frequencia do sinal (Hz)
T  = 0.5;                                   % duracao do experimento (s)

% -------------------------------------------------------------------------
% Caso A - Amostragem adequada  (Fs = 400 Hz, Nyquist = 200 Hz, ok)
% -------------------------------------------------------------------------
Fs_A = 400;
n_A  = 0 : round(Fs_A*T)-1;
t_A  = n_A / Fs_A;
x_A  = cos(2*pi*f0*t_A);

N_A     = length(x_A);
X_A     = abs(fft(x_A)) / N_A;
f_A     = (0:N_A-1) * Fs_A / N_A;
metade_A = 1:floor(N_A/2);

% -------------------------------------------------------------------------
% Caso B - Subamostragem  (Fs = 100 Hz, Nyquist = 50 Hz, ALIASING)
% -------------------------------------------------------------------------
Fs_B = 100;
n_B  = 0 : round(Fs_B*T)-1;
t_B  = n_B / Fs_B;
x_B  = cos(2*pi*f0*t_B);

N_B     = length(x_B);
X_B     = abs(fft(x_B)) / N_B;
f_B     = (0:N_B-1) * Fs_B / N_B;
metade_B = 1:floor(N_B/2);

% Frequencia aparente teorica
f_ap = abs(f0 - Fs_B);

% Picos identificados
[~, idx_A] = max(X_A(metade_A));
[~, idx_B] = max(X_B(metade_B));
f_pico_A = f_A(idx_A);
f_pico_B = f_B(idx_B);

% -------------------------------------------------------------------------
% Relatorio
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 3 - Aliasing por subamostragem');
disp('=========================================================');
disp(['Frequencia do sinal analogico f0 = ' num2str(f0) ' Hz']);
disp(' ');
disp('CASO A (correto)  Fs = 400 Hz   Nyquist = 200 Hz');
disp(['   2*f0 = ' num2str(2*f0) ' Hz  <=  Fs = ' num2str(Fs_A) ...
      ' Hz  -> OK (sem aliasing)']);
disp(['   Pico no espectro: ' num2str(f_pico_A, '%.2f') ' Hz']);
disp(' ');
disp('CASO B (subamostragem)  Fs = 100 Hz   Nyquist = 50 Hz');
disp(['   2*f0 = ' num2str(2*f0) ' Hz  >  Fs = ' num2str(Fs_B) ...
      ' Hz  -> VIOLACAO de Nyquist']);
disp(['   Frequencia aparente teorica: |f0 - Fs| = ' ...
      num2str(f_ap) ' Hz']);
disp(['   Pico no espectro: ' num2str(f_pico_B, '%.2f') ' Hz']);
disp('=========================================================');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1200 900], 'Color', 'white');

% --- CASO A ---
subplot(2, 2, 1);
stem(t_A*1000, x_A, 'filled', 'Color', '#1f77b4', ...
     'LineWidth', 0.8, 'MarkerSize', 2);
grid on;
xlabel('Tempo (ms)');
ylabel('x[n]');
title(['CASO A  -  F_s = ' num2str(Fs_A) ' Hz  (amostragem adequada)']);
xlim([0 100]);
ylim([-1.2 1.2]);

subplot(2, 2, 2);
stem(f_A(metade_A), X_A(metade_A), 'filled', 'Color', '#2ca02c', ...
     'LineWidth', 1.0, 'MarkerSize', 3);
hold on;
xline(f0, '--', 'Color', '#2ca02c', 'LineWidth', 1.5, ...
      'Label', ['f_0 = ' num2str(f0) ' Hz'], 'LabelHorizontalAlignment', 'left');
hold off;
grid on;
xlabel('Frequencia (Hz)');
ylabel('|X(f)| / N');
title('Espectro - pico CORRETAMENTE em 70 Hz');
xlim([0 Fs_A/2]);

% --- CASO B ---
subplot(2, 2, 3);
stem(t_B*1000, x_B, 'filled', 'Color', '#d62728', ...
     'LineWidth', 1.2, 'MarkerSize', 4);
grid on;
xlabel('Tempo (ms)');
ylabel('x[n]');
title(['CASO B  -  F_s = ' num2str(Fs_B) ' Hz  (subamostragem - ALIASING)']);
xlim([0 100]);
ylim([-1.2 1.2]);

subplot(2, 2, 4);
stem(f_B(metade_B), X_B(metade_B), 'filled', 'Color', '#d62728', ...
     'LineWidth', 1.2, 'MarkerSize', 4);
hold on;
xline(f_ap, '--', 'Color', '#d62728', 'LineWidth', 1.5, ...
      'Label', ['f_{ap} = ' num2str(f_ap) ' Hz'], ...
      'LabelHorizontalAlignment', 'left');
hold off;
grid on;
xlabel('Frequencia (Hz)');
ylabel('|X(f)| / N');
title('Espectro - pico REBATIDO para 30 Hz (alias de 70 Hz)');
xlim([0 Fs_B/2]);

sgtitle('Atividade 3 - Aliasing: senoide de 70 Hz com duas taxas de amostragem', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim3_atividade3_aliasing.png');

disp('Figura salva em: Resultados/sim3_atividade3_aliasing.png');
