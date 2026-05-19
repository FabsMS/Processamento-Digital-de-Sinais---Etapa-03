% =========================================================================
% Compara o efeito de tres janelas (retangular, Hann, Hamming) sobre o
% vazamento espectral. Sinal: senoide com f0 = 0.1234, frequencia que NAO
% cai exatamente em um bin da DFT -- justamente para evidenciar o vazamento.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros
% -------------------------------------------------------------------------
N  = 256;
f0 = 0.1234;                                % frequencia fora do bin
n  = 0:N-1;

% Sinal puro
x = cos(2*pi*f0*n);

% -------------------------------------------------------------------------
% Definicao das janelas
% -------------------------------------------------------------------------
w_rect = ones(1, N);
w_hann = 0.5  * (1 - cos(2*pi*n/(N-1)));
w_hamm = 0.54 - 0.46 * cos(2*pi*n/(N-1));

% Sinais janelados
x_rect = x .* w_rect;
x_hann = x .* w_hann;
x_hamm = x .* w_hamm;

% -------------------------------------------------------------------------
% Espectros (magnitude normalizada)
% -------------------------------------------------------------------------
X_rect = abs(fft(x_rect)) / N;
X_hann = abs(fft(x_hann)) / N;
X_hamm = abs(fft(x_hamm)) / N;

f_norm  = (0:N-1) / N;
metade  = 1:floor(N/2);

% Em dB (normalizado pelo pico de cada um)
dB_rect = 20*log10(X_rect / max(X_rect) + 1e-12);
dB_hann = 20*log10(X_hann / max(X_hann) + 1e-12);
dB_hamm = 20*log10(X_hamm / max(X_hamm) + 1e-12);

% -------------------------------------------------------------------------
% Relatorio
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 4 - Janelamento e vazamento espectral');
disp('=========================================================');
disp(['N  = ' num2str(N)]);
disp(['f0 = ' num2str(f0) '  (fora do bin: f0*N = ' ...
      num2str(f0*N) ' nao inteiro)']);
disp(' ');
disp('Pico maximo em cada caso:');
disp(['  Retangular : ' num2str(max(X_rect), '%.4f')]);
disp(['  Hann       : ' num2str(max(X_hann), '%.4f')]);
disp(['  Hamming    : ' num2str(max(X_hamm), '%.4f')]);
disp(' ');
disp('Primeiro lobulo lateral (em dB rel. ao pico):');
% pega o segundo maior pico de cada espectro
[~, ip] = max(X_rect); X_rect_aux = X_rect; X_rect_aux(ip) = 0;
X_rect_aux(end-ip+2) = 0;  % zera o espelho
disp(['  Retangular : ' num2str(20*log10(max(X_rect_aux)/max(X_rect)), '%.1f') ' dB']);
[~, ip] = max(X_hann); X_hann_aux = X_hann; X_hann_aux(ip) = 0;
X_hann_aux(end-ip+2) = 0;
disp(['  Hann       : ' num2str(20*log10(max(X_hann_aux)/max(X_hann)), '%.1f') ' dB']);
[~, ip] = max(X_hamm); X_hamm_aux = X_hamm; X_hamm_aux(ip) = 0;
X_hamm_aux(end-ip+2) = 0;
disp(['  Hamming    : ' num2str(20*log10(max(X_hamm_aux)/max(X_hamm)), '%.1f') ' dB']);
disp('=========================================================');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1200 900], 'Color', 'white');

% Painel 1: as tres janelas no tempo
subplot(3, 1, 1);
plot(n, w_rect, 'Color', '#1f77b4', 'LineWidth', 1.5); hold on;
plot(n, w_hann, 'Color', '#ff7f0e', 'LineWidth', 1.5);
plot(n, w_hamm, 'Color', '#2ca02c', 'LineWidth', 1.5);
hold off;
grid on;
xlabel('n  (amostras)');
ylabel('w[n]');
title('Janelas no dominio do tempo');
legend('Retangular', 'Hann', 'Hamming', 'Location', 'best');
xlim([0 N-1]);
ylim([-0.05 1.15]);

% Painel 2: sinal janelado (apenas Hann como exemplo)
subplot(3, 1, 2);
plot(n, x_rect, 'Color', '#1f77b4', 'LineWidth', 0.8); hold on;
plot(n, x_hann, 'Color', '#ff7f0e', 'LineWidth', 1.2);
hold off;
grid on;
xlabel('n  (amostras)');
ylabel('x[n] \cdot w[n]');
title('Sinal: retangular (azul) vs janela Hann aplicada (laranja)');
xlim([0 N-1]);

% Painel 3: espectros em dB sobrepostos -- zoom em volta de f0
subplot(3, 1, 3);
plot(f_norm(metade), dB_rect(metade), 'Color', '#1f77b4', 'LineWidth', 1.5);
hold on;
plot(f_norm(metade), dB_hann(metade), 'Color', '#ff7f0e', 'LineWidth', 1.5);
plot(f_norm(metade), dB_hamm(metade), 'Color', '#2ca02c', 'LineWidth', 1.5);
xline(f0, '--k', 'LineWidth', 1.0);
hold off;
grid on;
xlabel('Frequencia normalizada  f');
ylabel('|X(f)|  (dB)');
title(['Espectros sobrepostos em dB - vazamento espectral em f_0 = ' ...
       num2str(f0)]);
legend('Retangular', 'Hann', 'Hamming', 'f_0 esperada', 'Location', 'best');
xlim([0.05 0.20]);
ylim([-80 5]);

sgtitle('Atividade 4 - Janelamento e vazamento espectral', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim4_atividade4_janelamento.png');

disp('Figura salva em: Resultados/sim4_atividade4_janelamento.png');
