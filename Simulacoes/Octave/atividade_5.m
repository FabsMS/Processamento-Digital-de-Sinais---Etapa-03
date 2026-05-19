% =========================================================================
% Senoide imersa em ruido gaussiano: SNR temporal desfavoravel (-3 dB)
% mas pico claramente detectavel no espectro gracas ao ganho de
% processamento da analise espectral.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros
% -------------------------------------------------------------------------
N     = 512;
f0    = 0.07;                               % frequencia normalizada
A     = 1.0;                                % amplitude da senoide
sigma = 1.0;                                % desvio padrao do ruido
n     = 0:N-1;

% Reprodutibilidade
randn('state', 42);

% Componentes
s = A * cos(2*pi*f0*n);                     % componente util
r = sigma * randn(1, N);                    % ruido branco gaussiano
x = s + r;                                  % sinal medido

% SNR temporal teorica
P_s   = A^2 / 2;
P_r   = sigma^2;
SNR_t = 10*log10(P_s / P_r);

% -------------------------------------------------------------------------
% FFT com janela Hann
% -------------------------------------------------------------------------
w  = 0.5 * (1 - cos(2*pi*n/(N-1)));
X  = abs(fft(x .* w)) / N;
f_norm = (0:N-1) / N;
metade = 1:floor(N/2);

X_dB = 20*log10(X + 1e-12);

% Pico identificado
[mag_pico, idx_pico] = max(X(metade));
f_pico = f_norm(idx_pico);

% Estimativa do piso de ruido (mediana fora do pico)
mask = true(size(metade));
mask(max(1,idx_pico-3):min(length(metade),idx_pico+3)) = false;
piso = median(X(metade(mask)));

% Relacao pico/piso em dB
SNR_freq = 20*log10(mag_pico / piso);

% -------------------------------------------------------------------------
% Relatorio
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 5 - Senoide imersa em ruido');
disp('=========================================================');
disp(['N            = ' num2str(N)]);
disp(['f0           = ' num2str(f0)]);
disp(['Amplitude    = ' num2str(A)]);
disp(['Sigma ruido  = ' num2str(sigma)]);
disp(['SNR temporal = ' num2str(SNR_t, '%.1f') ' dB']);
disp(' ');
disp(['Pico identificado: f = ' num2str(f_pico, '%.4f') ...
      '   |X| = ' num2str(mag_pico, '%.4f')]);
disp(['Piso de ruido medio (mediana): ' num2str(piso, '%.4f')]);
disp(['Relacao pico/piso na FFT: ' num2str(SNR_freq, '%.1f') ' dB']);
disp(['Ganho de processamento aproximado: ' ...
      num2str(SNR_freq - SNR_t, '%.1f') ' dB']);
disp('=========================================================');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1200 900], 'Color', 'white');

% Painel 1: sinal no tempo (impossivel distinguir a senoide)
subplot(3, 1, 1);
plot(n, x, 'Color', '#9467bd', 'LineWidth', 0.7); hold on;
plot(n, s, '--', 'Color', '#d62728', 'LineWidth', 1.2);
hold off;
grid on;
xlabel('n  (amostras)');
ylabel('x[n]');
title(['Sinal medido (lilas) e senoide util (vermelho tracejado) - ' ...
       'SNR = ' num2str(SNR_t, '%.1f') ' dB']);
xlim([0 N-1]);
legend('x[n] = s[n] + r[n]', 's[n] (util, oculto pelo ruido)', ...
       'Location', 'best');

% Painel 2: espectro linear
subplot(3, 1, 2);
plot(f_norm(metade), X(metade), 'Color', '#1f77b4', 'LineWidth', 1.0);
hold on;
plot(f_pico, mag_pico, 'o', 'MarkerSize', 12, ...
     'MarkerEdgeColor', '#2ca02c', 'LineWidth', 2);
text(f_pico+0.02, mag_pico, ['f_0 = ' num2str(f_pico, '%.4f')], ...
     'FontSize', 10, 'Color', '#2ca02c', 'FontWeight', 'bold');
hold off;
grid on;
xlabel('Frequencia normalizada  f');
ylabel('|X(f)| / N');
title('Espectro de magnitude - pico em f_0 destacado contra piso de ruido');
xlim([0 0.5]);

% Painel 3: espectro em dB
subplot(3, 1, 3);
plot(f_norm(metade), X_dB(metade), 'Color', '#ff7f0e', 'LineWidth', 1.0);
hold on;
yline(20*log10(piso), '--k', 'LineWidth', 1.0, 'Label', 'piso');
hold off;
grid on;
xlabel('Frequencia normalizada  f');
ylabel('|X(f)|  (dB)');
title(['Espectro em dB - pico ~' num2str(SNR_freq, '%.0f') ...
       ' dB acima do piso']);
xlim([0 0.5]);

sgtitle('Atividade 5 - Senoide em ruido: deteccao espectral apesar de SNR desfavoravel', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim5_atividade5_senoide_ruido.png');

disp('Figura salva em: Resultados/sim5_atividade5_senoide_ruido.png');
