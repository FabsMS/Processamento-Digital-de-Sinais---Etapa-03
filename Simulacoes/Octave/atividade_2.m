% =========================================================================
% Soma de duas senoides de frequencias distintas e calculo da FFT.
% Verifica se o espectro distingue corretamente as duas componentes.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros do sinal
% -------------------------------------------------------------------------
N  = 256;                                   % numero de amostras
f1 = 0.05;                                  % frequencia normalizada 1
f2 = 0.20;                                  % frequencia normalizada 2
n  = 0:N-1;

% Sinal composto: soma de duas senoides
x1 = cos(2*pi*f1*n);
x2 = cos(2*pi*f2*n);
x  = x1 + x2;

% -------------------------------------------------------------------------
% Calculo da FFT
% -------------------------------------------------------------------------
X       = fft(x);
mag     = abs(X) / N;
f_norm  = (0:N-1) / N;

% Identificacao dos dois picos na metade informativa
metade  = 1:floor(N/2);
[mag_s, idx_s] = sort(mag(metade), 'descend');
% pega os dois maiores
f_picos = f_norm(idx_s(1:2));
m_picos = mag_s(1:2);

% -------------------------------------------------------------------------
% Relatorio
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 2 - Soma de duas senoides e FFT');
disp('=========================================================');
disp(['N           = ' num2str(N) ' amostras']);
disp(['f1 esperada = ' num2str(f1)]);
disp(['f2 esperada = ' num2str(f2)]);
disp(['Resolucao espectral  df = 1/N = ' num2str(1/N, '%.5f')]);
disp(' ');
disp('Picos identificados:');
for k = 1:2
    disp(['  Pico ' num2str(k) ':  f = ' num2str(f_picos(k), '%.4f') ...
          '   |X|/N = ' num2str(m_picos(k), '%.4f')]);
end
disp('=========================================================');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1100 900], 'Color', 'white');

% Painel 1: sinal no tempo
subplot(3, 1, 1);
plot(n, x, 'Color', '#1f77b4', 'LineWidth', 1.0);
grid on;
xlabel('n  (amostras)');
ylabel('x[n]');
title(['Sinal composto  x[n] = cos(2\pi \cdot ' num2str(f1) ' n)' ...
       ' + cos(2\pi \cdot ' num2str(f2) ' n)']);
xlim([0 N-1]);

% Painel 2: espectro completo (mostra simetria conjugada)
subplot(3, 1, 2);
stem(f_norm, mag, 'filled', 'Color', '#ff7f0e', ...
     'LineWidth', 0.8, 'MarkerSize', 2);
grid on;
xlabel('Frequencia normalizada  f');
ylabel('|X(f)| / N');
title('Espectro completo  [0 , 1]  -  observe a simetria conjugada');
xlim([0 1]);
ylim([0 max(mag)*1.15]);

% Painel 3: metade informativa, com picos marcados
subplot(3, 1, 3);
stem(f_norm(metade), mag(metade), 'filled', ...
     'Color', '#d62728', 'LineWidth', 1.0, 'MarkerSize', 3);
hold on;
plot(f_picos, m_picos, 'o', 'MarkerSize', 14, ...
     'MarkerEdgeColor', '#2ca02c', 'LineWidth', 2);
text(f_picos(1)+0.01, m_picos(1), ['f_1 = ' num2str(f_picos(1), '%.4f')], ...
     'FontSize', 10, 'Color', '#2ca02c', 'FontWeight', 'bold');
text(f_picos(2)+0.01, m_picos(2), ['f_2 = ' num2str(f_picos(2), '%.4f')], ...
     'FontSize', 10, 'Color', '#2ca02c', 'FontWeight', 'bold');
hold off;
grid on;
xlabel('Frequencia normalizada  f');
ylabel('|X(f)| / N');
title('Metade informativa do espectro  [0 , 0.5]  com os dois picos');
xlim([0 0.5]);
ylim([0 max(mag)*1.15]);

sgtitle('Atividade 2 - Separacao espectral de duas senoides via FFT', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim2_atividade2_duas_senoides.png');

disp('Figura salva em: Resultados/sim2_atividade2_duas_senoides.png');
