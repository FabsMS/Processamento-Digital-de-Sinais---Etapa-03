% =========================================================================
% Calcula a resposta ao impulso de H(z) = 1 / (1 - 0.8 z^-1) por tres
% metodos equivalentes (iteracao, impz, filter), verifica equivalencia
% numerica, plota em escala linear e logaritmica, e exibe o diagrama
% polo-zero.
% =========================================================================

clc;
clear;
close all;

% -------------------------------------------------------------------------
% Parametros do sistema
% -------------------------------------------------------------------------
a = 0.8;                                    % coef. do termo y[n-1]
N = 30;                                     % numero de amostras de h[n]
n = 0:N-1;

b_coef = 1;                                 % numerador
a_coef = [1 -a];                            % denominador (1 - 0.8 z^-1)

% -------------------------------------------------------------------------
% Metodo 1 -- Iteracao direta da equacao de diferencas
% y[n] = 0.8 y[n-1] + x[n]
% -------------------------------------------------------------------------
h_iter = zeros(1, N);
h_iter(1) = 1;                              % h[0] = 1
for k = 2:N
    h_iter(k) = a * h_iter(k-1);            % h[k] = 0.8 * h[k-1]
end

% -------------------------------------------------------------------------
% Metodo 2 -- Funcao impz
% -------------------------------------------------------------------------
h_impz = impz(b_coef, a_coef, N);
h_impz = h_impz(:)';                         % linha

% -------------------------------------------------------------------------
% Metodo 3 -- filter com x = delta[n]
% -------------------------------------------------------------------------
delta = [1 zeros(1, N-1)];
h_filt = filter(b_coef, a_coef, delta);

% -------------------------------------------------------------------------
% Verificacao da equivalencia
% -------------------------------------------------------------------------
erro_max = max([max(abs(h_iter - h_impz)), max(abs(h_iter - h_filt))]);

% -------------------------------------------------------------------------
% Forma fechada teorica: h[n] = 0.8^n * u[n]
% -------------------------------------------------------------------------
h_teor = a .^ n;
erro_teor = max(abs(h_iter - h_teor));

% -------------------------------------------------------------------------
% Soma absoluta para criterio BIBO
% -------------------------------------------------------------------------
S_finita = sum(abs(h_iter));
S_teor   = 1 / (1 - a);                      % serie geometrica fechada

% -------------------------------------------------------------------------
% Relatorio
% -------------------------------------------------------------------------
disp('=========================================================');
disp('Atividade 7 - Resposta ao impulso de H(z) = 1/(1 - 0.8 z^-1)');
disp('=========================================================');
disp(['Sistema:  y[n] = 0.8 y[n-1] + x[n]']);
disp(['Polo:     z = 0.8   (|z| = 0.8 < 1  => DENTRO do circulo unitario)']);
disp(['Zero:     z = 0     (origem)']);
disp(' ');
disp('Verificacao das tres implementacoes (devem coincidir):');
disp(['  Erro max entre iteracao, impz, filter: ' ...
      num2str(erro_max, '%.2e')]);
disp(['  Erro vs forma fechada h[n] = 0.8^n:    ' ...
      num2str(erro_teor, '%.2e')]);
disp(' ');
disp('Criterio BIBO de estabilidade:');
disp(['  Sum |h[n]| (numerico, ' num2str(N) ' amostras) = ' ...
      num2str(S_finita, '%.4f')]);
disp(['  Sum |h[n]| (teorico, infinito) = 1/(1-0.8) = ' ...
      num2str(S_teor, '%.4f')]);
disp(['  Soma finita => Sistema BIBO-ESTAVEL']);
disp(' ');
disp('Primeiras amostras de h[n]:');
disp('  n   h[n]');
for k = 1:min(N, 11)
    printf('  %2d   %.6f\n', k-1, h_iter(k));
end
disp('=========================================================');

% -------------------------------------------------------------------------
% Plotagem
% -------------------------------------------------------------------------
figure('Position', [100 100 1200 900], 'Color', 'white');

% Painel 1: h[n] em escala linear
subplot(3, 1, 1);
stem(n, h_iter, 'filled', 'Color', '#1f77b4', ...
     'LineWidth', 1.2, 'MarkerSize', 5);
grid on;
xlabel('n');
ylabel('h[n]');
title('Resposta ao impulso  h[n] = 0.8^n u[n]  (escala linear)');
xlim([-0.5 N-0.5]);

% Painel 2: h[n] em escala logaritmica -- decaimento linear
subplot(3, 1, 2);
semilogy(n, h_iter, 'o-', 'Color', '#ff7f0e', ...
         'LineWidth', 1.5, 'MarkerSize', 5);
grid on;
xlabel('n');
ylabel('h[n]  (escala log)');
title('Mesma sequencia em escala semilog -- decaimento exponencial (linha reta)');
xlim([-0.5 N-0.5]);
ylim([1e-3 2]);

% Painel 3: diagrama polo-zero
subplot(3, 1, 3);
theta = linspace(0, 2*pi, 200);
plot(cos(theta), sin(theta), '--', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.0);
hold on;
plot(0, 0, '+', 'Color', [0.5 0.5 0.5], 'LineWidth', 1.0, 'MarkerSize', 6);
% polo em z = 0.8
plot(0.8, 0, 'x', 'Color', '#d62728', 'LineWidth', 3, 'MarkerSize', 14);
% zero em z = 0
plot(0, 0, 'o', 'Color', '#2ca02c', 'LineWidth', 2, 'MarkerSize', 12);
text(0.85, 0.08, 'polo  z = 0.8', 'Color', '#d62728', ...
     'FontSize', 10, 'FontWeight', 'bold');
text(-0.30, 0.15, 'zero  z = 0', 'Color', '#2ca02c', ...
     'FontSize', 10, 'FontWeight', 'bold');
hold off;
grid on;
axis equal;
xlabel('Re\{z\}');
ylabel('Im\{z\}');
title('Diagrama polo-zero -- polo dentro do circulo unitario => sistema estavel');
xlim([-1.3 1.3]);
ylim([-1.3 1.3]);

sgtitle('Atividade 7 - H(z) = 1 / (1 - 0.8 z^{-1}): resposta ao impulso e estabilidade', ...
        'FontWeight', 'bold', 'FontSize', 13);

print('-dpng', '-r150', '../../Resultados/sim7_atividade7_resposta_impulso.png');

disp('Figura salva em: Resultados/sim7_atividade7_resposta_impulso.png');
