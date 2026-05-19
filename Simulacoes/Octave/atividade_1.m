% =========================================================================
% Gera senoide discreta de frequencia normalizada f0 = 0.1
% comprimento N = 128 e calcula seu espectro via FFT.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros do sinal
% -------------------------------------------------------------------------
N  = 128;                                   % numero de amostras
f0 = 0.1;                                   % frequencia normalizada
n  = 0:N-1;                                 % eixo de amostras

% Sinal: senoide discreta
x = cos(2*pi*f0*n);

% -------------------------------------------------------------------------
% Calculo da FFT
% -------------------------------------------------------------------------
X      = fft(x);
mag    = abs(X) / N;                        % magnitude normalizada
f_norm = (0:N-1) / N;                       % eixo de frequencia normalizada

% Indice e valor do pico (apenas na primeira metade do espectro)
metade   = 1:floor(N/2);
[mag_pico, idx_pico] = max(mag(metade));
f_pico   = f_norm(idx_pico);

% -------------------------------------------------------------------------
% Relatorio
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 1 - Senoide discreta e FFT');
disp('=========================================================');
disp(['N             = ' num2str(N) ' amostras']);
disp(['f0 (esperada) = ' num2str(f0)]);
disp(['Pico na FFT   = bin k = ' num2str(idx_pico-1) ...
      '   ->   f = ' num2str(f_pico, '%.4f')]);
disp(['Magnitude do pico = ' num2str(mag_pico, '%.4f') ...
      '   (esperado ~0.5 para A=1)']);
disp('=========================================================');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1100 750], 'Color', 'white');

% Painel 1: sinal no tempo
subplot(2, 1, 1);
stem(n, x, 'filled', 'Color', '#1f77b4', 'LineWidth', 1.0, 'MarkerSize', 3);
grid on;
xlabel('n  (amostras)');
ylabel('x[n]');
title(['Senoide discreta  x[n] = cos(2\pi f_0 n)  com  f_0 = ' ...
       num2str(f0) ',  N = ' num2str(N)]);
xlim([0 N-1]);
ylim([-1.2 1.2]);

% Painel 2: espectro de magnitude (metade informativa)
subplot(2, 1, 2);
stem(f_norm(metade), mag(metade), 'filled', ...
     'Color', '#d62728', 'LineWidth', 1.0, 'MarkerSize', 3);
hold on;
plot(f_pico, mag_pico, 'o', 'MarkerSize', 12, ...
     'MarkerEdgeColor', '#2ca02c', 'LineWidth', 2);
text(f_pico + 0.02, mag_pico, ...
     ['f_{dom} = ' num2str(f_pico, '%.4f')], ...
     'FontSize', 10, 'Color', '#2ca02c', 'FontWeight', 'bold');
hold off;
grid on;
xlabel('Frequencia normalizada  f');
ylabel('|X(f)| / N');
title('Espectro de magnitude  -  metade informativa  [0 , 0.5]');
xlim([0 0.5]);
ylim([0 max(mag)*1.15]);

sgtitle('Atividade 1 - Senoide discreta e identificacao de frequencia via FFT', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim1_atividade1_senoide_fft.png');

disp('Figura salva em: Resultados/sim1_atividade1_senoide_fft.png');
