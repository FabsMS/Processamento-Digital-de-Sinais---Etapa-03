# Atividade 1 – Senoide Discreta e Identificação de Frequência via FFT

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Gere uma senoide discreta de frequência normalizada $f_0 = 0{,}1$ e comprimento $N = 128$. Represente o sinal no domínio do tempo e calcule seu espectro utilizando a FFT. Identifique, no gráfico, a frequência dominante observada.

---

## 1. Definição do Sinal

A **frequência normalizada** $f_0 = 0{,}1$ corresponde à fração da taxa de amostragem ocupada pela senoide. Em termos de frequência digital:

$$\omega_0 = 2\pi f_0 = 2\pi \cdot 0{,}1 = 0{,}2\pi \;\text{rad/amostra}$$

O sinal gerado é:

$$x[n] = \cos(2\pi f_0\, n) = \cos(0{,}2\pi\, n), \qquad n = 0, 1, \ldots, 127$$

Não foi especificada uma taxa de amostragem $F_s$ — a análise pode ser feita inteiramente em termos de **frequência normalizada**, com o eixo espectral no intervalo $[0; 0{,}5]$ (de DC a Nyquist).

---

## 2. Implementação Computacional

O script [`atividade_1.m`](../Simulacoes/Octave/atividade_1.m) implementa exatamente o experimento. Trechos principais:

```matlab
N  = 128;
f0 = 0.1;
n  = 0:N-1;
x  = cos(2*pi*f0*n);

X      = fft(x);
mag    = abs(X) / N;          % normalizacao
f_norm = (0:N-1) / N;         % frequencias normalizadas
```

Para sinais reais, basta exibir a metade $0 \leq k < N/2$ (frequências $0$ a $0{,}5$), conforme a propriedade da simetria conjugada $X[N-k] = X^*[k]$ discutida na Seção 3.4 do Resumo Teórico.

---

## 3. Resultados

### 3.1 Domínio do Tempo

O gráfico do painel superior mostra uma senoide perfeitamente periódica, com $1/f_0 = 10$ amostras por período. Em $N = 128$ amostras, são contabilizadas $N \cdot f_0 = 12{,}8$ oscilações completas.

### 3.2 Domínio da Frequência

O espectro de magnitude $|X[k]|/N$ apresenta:

- **Dois picos simétricos** próximos de $f = 0{,}1$ e $f = 0{,}9$ (componentes positiva e negativa da DTFT, refletidas pela simetria conjugada);
- **Amplitudes próximas de $0{,}5$** em cada pico (a soma dos dois picos reconstrói a amplitude unitária da senoide original, pela fórmula de Euler $\cos(\omega_0 n) = \tfrac{1}{2}(e^{j\omega_0 n} + e^{-j\omega_0 n})$);
- **Fundo praticamente nulo** nas demais frequências, pois o sinal é monocromático.

### 3.3 Visualização

![Senoide discreta e seu espectro](../Resultados/sim1_atividade1_senoide_fft.png)

A frequência dominante identificada no espectro é exatamente $f_{\text{dom}} = 0{,}1$ — confirmando computacionalmente o conteúdo conhecido do sinal.

---

## 4. Análise Detalhada

### 4.1 Por que dois picos?

Pela fórmula de Euler:

$$\cos(2\pi f_0 n) = \frac{1}{2}\left(e^{j 2\pi f_0 n} + e^{-j 2\pi f_0 n}\right)$$

A FFT decompõe o sinal nesses dois exponenciais complexos, gerando dois picos: um em $f_0$ e outro em $-f_0$, que (por periodicidade do espectro DFT, com período $1$) aparece como $1 - f_0 = 0{,}9$. Em sinais reais, apenas a primeira metade ($0$ a $0{,}5$) carrega informação independente.

### 4.2 Coincidência com o "bin" exato

Como $f_0 = 0{,}1$ e $N = 128$, o índice DFT correspondente seria $k = f_0 \cdot N = 12{,}8$ — **não inteiro**. Por isso o pico não cai exatamente sobre um único $k$, mas se distribui entre $k = 12$ e $k = 13$, com vazamento espectral residual nas frequências vizinhas. Esse efeito é o **vazamento por janela retangular**, abordado em detalhe na Atividade 4.

Para um sinal cuja frequência cai exatamente em um *bin* da DFT ($f_0 \cdot N$ inteiro), o espectro teria apenas duas amostras não-nulas. Como esse não é o caso aqui, observa-se um pico "estendido" — efeito que poderia ser minimizado escolhendo, por exemplo, $f_0 = 12/128 = 0{,}09375$ (alinhamento exato com $k = 12$).

### 4.3 Pico de magnitude próximo de 0,5

A normalização $|X|/N$ produz amplitude $\approx 0{,}5$ em cada pico, consistente com $A/2$ para $A = 1$. A energia total do sinal pela identidade de Parseval é:

$$\sum_{n=0}^{N-1} |x[n]|^2 = \frac{1}{N}\sum_{k=0}^{N-1} |X[k]|^2$$

Numericamente, isso fornece $\sum |x[n]|^2 \approx N/2 = 64$ para uma senoide de amplitude unitária — verificável computacionalmente no script.

---

## Síntese

| Aspecto | Valor / Observação |
|---|---|
| Frequência normalizada do sinal | $f_0 = 0{,}1$ |
| Comprimento | $N = 128$ amostras |
| Períodos contidos | $N \cdot f_0 = 12{,}8$ |
| Posição do pico no DFT | $k \approx 12{,}8$ (não inteiro) |
| Magnitude do pico | $\approx 0{,}5$ ($A/2$ para $A = 1$) |
| Vazamento espectral | Pequeno, espalhado em $k = 12$ e $k = 13$ |
| Frequência dominante identificada | $f_{\text{dom}} = 0{,}1$ ✓ |

A simulação confirma o resultado teórico esperado: uma senoide monocromática produz, na DFT, um pico bem localizado na sua frequência de oscilação, com magnitude proporcional à amplitude do sinal e com vazamento mínimo quando a frequência se aproxima de um *bin* da grade DFT.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LYONS (2011)*
