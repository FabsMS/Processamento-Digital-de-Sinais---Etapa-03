% =========================================================================
% Compara a FFT de tres sinais com a MESMA frequencia fundamental (mesmas
% duas senoides bem proximas, f1=0.10 e f2=0.11) mas durations distintas
% (N = 64, 256, 1024). Demonstra que a resolucao espectral df = 1/N
% determina se as componentes serao resolvidas ou se fundirao.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros
% -------------------------------------------------------------------------
f1 = 0.10;
f2 = 0.11;                                  % separacao |f2-f1| = 0.01
Ns = [64 256 1024];                         % tres duracoes

cores = {'#1f77b4', '#ff7f0e', '#2ca02c'};

% -------------------------------------------------------------------------
% Calcula a FFT de cada caso
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 8 - Resolucao espectral');
disp('=========================================================');
disp(['f1 = ' num2str(f1) '   f2 = ' num2str(f2) ...
      '   |f2-f1| = ' num2str(abs(f2-f1))]);
disp(' ');
disp('  N      df = 1/N      |f2-f1|/df    Resolvido?');
disp('--------------------------------------------------------');

resultados = cell(1, length(Ns));
for k = 1:length(Ns)
    N = Ns(k);
    n = 0:N-1;

    % Sinal: duas senoides
    x = cos(2*pi*f1*n) + cos(2*pi*f2*n);

    % Janela Hann para reduzir vazamento
    w = 0.5 * (1 - cos(2*pi*n/(N-1)));
    X = abs(fft(x .* w)) / N;
    f_norm = (0:N-1) / N;

    resultados{k}.N      = N;
    resultados{k}.df     = 1/N;
    resultados{k}.x      = x;
    resultados{k}.X      = X;
    resultados{k}.f      = f_norm;
    resultados{k}.n      = n;

    razao = abs(f2 - f1) / (1/N);
    if razao < 1
        situa = 'FUNDIDO';
    elseif razao < 2
        situa = 'PARCIAL';
    else
        situa = 'RESOLVIDO';
    end
    printf('  %5d  %10.5f    %8.2f     %s\n', N, 1/N, razao, situa);
end
disp('--------------------------------------------------------');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1200 900], 'Color', 'white');

% Painel 1, 2, 3: zoom no espectro em [0.08, 0.13] para os tres casos
for k = 1:3
    R = resultados{k};
    subplot(3, 1, k);

    metade = 1:floor(R.N/2);
    plot(R.f(metade), R.X(metade), '-', 'Color', cores{k}, 'LineWidth', 1.8);
    hold on;
    xline(f1, '--k', 'LineWidth', 1.0);
    xline(f2, '--k', 'LineWidth', 1.0);
    text(f1-0.001, max(R.X)*1.05, 'f_1', 'FontSize', 10, 'FontWeight', 'bold');
    text(f2+0.001, max(R.X)*1.05, 'f_2', 'FontSize', 10, 'FontWeight', 'bold');
    hold off;
    grid on;
    xlabel('Frequencia normalizada  f');
    ylabel('|X(f)| / N');
    title(['N = ' num2str(R.N) ',  \Deltaf = 1/N = ' ...
           num2str(R.df, '%.5f')]);
    xlim([0.08 0.13]);
end

sgtitle('Atividade 8 - Resolucao espectral: efeito de N sobre a separacao de duas frequencias proximas', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim8_atividade8_resolucao.png');

disp('Figura salva em: Resultados/sim8_atividade8_resolucao.png');
