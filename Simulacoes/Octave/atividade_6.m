% =========================================================================
% Implementacao direta da DFT (laco duplo, transcricao da definicao
% matematica) e comparacao com a funcao fft do Octave.
% Demonstra equivalencia numerica e diferenca de custo computacional.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Sinal de teste: N=8 amostras, duas senoides exatas nos bins
% -------------------------------------------------------------------------
N = 8;
n = 0:N-1;
x = cos(2*pi*(1/N)*n) + 0.5*cos(2*pi*(2/N)*n);

% -------------------------------------------------------------------------
% DFT direta -- transcricao literal da definicao
% X[k] = sum_{n=0}^{N-1} x[n] * exp(-j 2*pi*k*n / N)
% -------------------------------------------------------------------------
X_dft = zeros(1, N);
tic;
for k = 0:N-1
    soma = 0;
    for nn = 0:N-1
        soma = soma + x(nn+1) * exp(-1j * 2*pi * k * nn / N);
    end
    X_dft(k+1) = soma;
end
t_dft = toc;

% -------------------------------------------------------------------------
% FFT pela funcao do Octave
% -------------------------------------------------------------------------
tic;
X_fft = fft(x);
t_fft = toc;

% -------------------------------------------------------------------------
% Verificacao da equivalencia numerica
% -------------------------------------------------------------------------
erro = max(abs(X_dft - X_fft));

% -------------------------------------------------------------------------
% Tabela comparativa
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 6 - DFT direta vs FFT');
disp('=========================================================');
disp(['N = ' num2str(N) ' amostras']);
disp(' ');
disp(' k  |  |X_dft[k]|   |X_fft[k]|   diferenca');
disp('--------------------------------------------------------');
for k = 1:N
    printf('%2d  |  %10.6f   %10.6f   %.2e\n', ...
           k-1, abs(X_dft(k)), abs(X_fft(k)), ...
           abs(X_dft(k) - X_fft(k)));
end
disp('--------------------------------------------------------');
disp(['Erro maximo: ' num2str(erro, '%.2e') ...
      '  (limite de precisao do double)']);
disp(' ');
disp(['Tempo DFT direta : ' num2str(t_dft*1e6, '%.1f') ' us']);
disp(['Tempo FFT        : ' num2str(t_fft*1e6, '%.1f') ' us']);
disp('=========================================================');

% -------------------------------------------------------------------------
% Demonstracao de escalabilidade -- DFT direta vs FFT em N maior
% -------------------------------------------------------------------------
Ns_test = [16 64 256 1024];
t_dft_v = zeros(1, length(Ns_test));
t_fft_v = zeros(1, length(Ns_test));

disp(' ');
disp('Escalabilidade (sinal aleatorio gaussiano):');
disp('  N    |  T_DFT (ms)  |  T_FFT (ms)  |  Razao');
disp('--------------------------------------------------------');
for ii = 1:length(Ns_test)
    Nt = Ns_test(ii);
    xt = randn(1, Nt);

    % DFT direta
    tic;
    Xt_dft = zeros(1, Nt);
    for k = 0:Nt-1
        soma = 0;
        for nn = 0:Nt-1
            soma = soma + xt(nn+1) * exp(-1j * 2*pi * k * nn / Nt);
        end
        Xt_dft(k+1) = soma;
    end
    t_dft_v(ii) = toc;

    % FFT
    tic;
    Xt_fft = fft(xt);
    t_fft_v(ii) = toc;

    printf('%5d  |  %10.3f  |  %10.3f  |  %5.0fx\n', ...
           Nt, t_dft_v(ii)*1000, t_fft_v(ii)*1000, ...
           t_dft_v(ii)/t_fft_v(ii));
end
disp('--------------------------------------------------------');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1200 800], 'Color', 'white');

% Painel 1: sinal no tempo
subplot(2, 2, 1);
stem(n, x, 'filled', 'Color', '#1f77b4', 'LineWidth', 1.2, 'MarkerSize', 6);
grid on;
xlabel('n');
ylabel('x[n]');
title('Sinal de teste  (N = 8)');
xlim([-0.5 N-0.5]);

% Painel 2: comparacao das magnitudes
subplot(2, 2, 2);
stem(0:N-1, abs(X_dft), 'filled', 'Color', '#d62728', ...
     'LineWidth', 2.0, 'MarkerSize', 8);
hold on;
stem(0:N-1, abs(X_fft), 'o', 'Color', '#2ca02c', ...
     'LineWidth', 1.5, 'MarkerSize', 12);
hold off;
grid on;
xlabel('k');
ylabel('|X[k]|');
title('|X[k]|  -  DFT direta (vermelho) vs FFT (verde)');
legend('DFT direta', 'FFT (fft)', 'Location', 'best');
xlim([-0.5 N-0.5]);

% Painel 3: erro absoluto (escala log)
subplot(2, 2, 3);
err_v = abs(X_dft - X_fft);
err_v(err_v < 1e-16) = 1e-16;
stem(0:N-1, err_v, 'filled', 'Color', '#9467bd', ...
     'LineWidth', 1.2, 'MarkerSize', 5);
set(gca, 'YScale', 'log');
grid on;
xlabel('k');
ylabel('|X_{dft}[k] - X_{fft}[k]|');
title('Erro absoluto entre DFT direta e FFT (escala log)');
xlim([-0.5 N-0.5]);
ylim([1e-17 1e-13]);

% Painel 4: escalabilidade
subplot(2, 2, 4);
loglog(Ns_test, t_dft_v*1000, 'o-', 'Color', '#d62728', ...
       'LineWidth', 1.8, 'MarkerSize', 8);
hold on;
loglog(Ns_test, t_fft_v*1000, 's-', 'Color', '#2ca02c', ...
       'LineWidth', 1.8, 'MarkerSize', 8);
hold off;
grid on;
xlabel('N');
ylabel('Tempo (ms)');
title('Custo computacional: DFT direta O(N^2) vs FFT O(N log N)');
legend('DFT direta', 'FFT', 'Location', 'best');

sgtitle('Atividade 6 - Equivalencia numerica e custo computacional: DFT direta vs FFT', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim6_atividade6_dft_vs_fft.png');

disp('Figura salva em: Resultados/sim6_atividade6_dft_vs_fft.png');
