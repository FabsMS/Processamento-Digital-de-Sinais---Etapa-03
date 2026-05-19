# Atividade 4 – Janelamento e Vazamento Espectral

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Gere um sinal discreto finito e calcule sua FFT sem aplicação de janela. Em seguida, aplique uma janela de Hamming ou Hann ao mesmo sinal e recalcule o espectro. Compare os resultados e discuta o efeito do janelamento sobre o vazamento espectral.

---

## 1. Cenário Modelado

Foi gerada uma senoide cuja frequência **não cai exatamente sobre um *bin* da DFT**, justamente para evidenciar o vazamento espectral:

$$x[n] = \cos(2\pi f_0\, n), \quad f_0 = 0{,}1234, \quad N = 256$$

A escolha de $f_0 = 0{,}1234$ é deliberada: como $f_0 \cdot N = 31{,}59$ **não é inteiro**, o pico espectral não se concentra em um único índice $k$ — ele se espalha pelos *bins* vizinhos, produzindo o vazamento característico.

Para comparação, três janelas serão aplicadas:

| Janela | Expressão | Característica |
|---|---|---|
| Retangular | $w_R[n] = 1$ | Sem suavização — pior vazamento |
| Hann | $w_H[n] = 0{,}5[1 - \cos(2\pi n/(N-1))]$ | Compromisso clássico |
| Hamming | $w_{Hm}[n] = 0{,}54 - 0{,}46\cos(2\pi n/(N-1))$ | Lóbulos laterais ainda menores |

---

## 2. Implementação

O script [`atividade_4.m`](../Simulacoes/Octave/atividade_4.m) calcula a FFT do sinal com cada uma das três janelas:

```matlab
N  = 256;
f0 = 0.1234;
n  = 0:N-1;
x  = cos(2*pi*f0*n);

% Janelas
w_rect = ones(1, N);
w_hann = 0.5  * (1 - cos(2*pi*n/(N-1)));
w_hamm = 0.54 - 0.46 * cos(2*pi*n/(N-1));

% Espectros
X_rect = abs(fft(x .* w_rect)) / N;
X_hann = abs(fft(x .* w_hann)) / N;
X_hamm = abs(fft(x .* w_hamm)) / N;
```

A magnitude é exibida em **decibéis** ($20 \log_{10}|X|$) — escala logarítmica que evidencia os lóbulos laterais, frequentemente $40$–$60$ dB abaixo do pico principal.

---

## 3. Resultados

### 3.1 Comparação Visual

![Comparação de janelas — efeito no vazamento espectral](../Resultados/sim4_atividade4_janelamento.png)

A figura apresenta:

1. **Painel superior** — sinal $x[n]$ multiplicado por cada janela, no tempo. A janela retangular preserva a amplitude original em todo o intervalo; Hann e Hamming "afunilam" as bordas suavemente até (quase) zero.
2. **Painel inferior** — espectros em escala dB para as três janelas, sobrepostos. Diferenças marcantes:

| Aspecto | Retangular | Hann | Hamming |
|---|:---:|:---:|:---:|
| Largura do lóbulo principal | Estreito | Médio (2× retangular) | Médio (2× retangular) |
| Pico do 1º lóbulo lateral | $\sim -13$ dB | $\sim -32$ dB | $\sim -43$ dB |
| Decaimento dos lóbulos laterais | $\sim 6$ dB/oitava | $\sim 18$ dB/oitava | $\sim 6$ dB/oitava |
| Visibilidade do pico em $f_0$ | Vazamento expressivo | Limpo | Limpo, fundo mais baixo |

### 3.2 Interpretação dos Resultados

**Janela retangular** produz o pico **mais estreito** (melhor resolução) mas o **fundo mais alto** — os lóbulos laterais formam uma cauda visível em toda a vizinhança do pico. Em sinais com componentes de magnitudes muito diferentes, isso pode mascarar picos secundários, que ficam abaixo do nível dos lóbulos laterais da componente dominante.

**Janela de Hann** suprime os lóbulos laterais para cerca de $-32$ dB e oferece o melhor decaimento entre as três (lóbulos distantes caem rapidamente). É a escolha mais usada em análise espectral genérica.

**Janela de Hamming** atinge o **melhor primeiro lóbulo lateral** ($-43$ dB) — útil quando há componentes próximas em frequência de magnitudes muito diferentes. Em compensação, os lóbulos distantes decaem mais lentamente que na Hann.

---

## 4. Análise do Vazamento Espectral

### 4.1 Origem Matemática

O truncamento de um sinal infinito para uma janela de $N$ amostras equivale, no domínio do tempo, à multiplicação por uma janela:

$$x_N[n] = x[n] \cdot w[n]$$

Pela propriedade da **multiplicação no tempo ↔ convolução na frequência** (Resumo Teórico, Seção 2.3):

$$X_N(e^{j\omega}) = \frac{1}{2\pi}\, X(e^{j\omega}) \circledast W(e^{j\omega})$$

ou seja, o espectro do sinal truncado é a **convolução do espectro original com o espectro da janela**. Para um sinal infinito monocromático, $X(e^{j\omega})$ é um impulso $\delta(\omega - \omega_0)$, e o espectro do sinal truncado se torna simplesmente uma cópia de $W(e^{j\omega})$ centrada em $\omega_0$:

$$X_N(e^{j\omega}) \propto W(e^{j(\omega - \omega_0)})$$

**Portanto, o espectro da janela aparece "estampado" sobre o pico do sinal** — e isso explica perfeitamente o que se observa. A largura do lóbulo principal de $W$ e a altura dos seus lóbulos laterais determinam, respectivamente, a resolução e o vazamento da análise.

### 4.2 Espectro de Cada Janela

| Janela | Largura do lóbulo principal (entre nulos) | Lóbulo lateral mais alto |
|---|:---:|:---:|
| Retangular | $4\pi/N$ | $-13$ dB |
| Hann | $8\pi/N$ | $-32$ dB |
| Hamming | $8\pi/N$ | $-43$ dB |
| Blackman | $12\pi/N$ | $-58$ dB |

A largura do lóbulo principal cresce conforme se suprimem os lóbulos laterais — **o compromisso resolução × vazamento é inerente à teoria**, não um defeito das janelas específicas.

### 4.3 Por Que o Vazamento É Pior Quando $f_0 \cdot N$ Não É Inteiro

Quando $f_0 \cdot N$ **é inteiro**, o pico cai exatamente sobre um *bin* da DFT, e os nulos do lóbulo principal do espectro da janela caem exatamente sobre os outros *bins* — resultado: **dois pontos no espectro são não-nulos** (o próprio pico e seu conjugado), todo o resto é zero. Esse caso especial é chamado **amostragem coerente** e ocorre quando o sinal contém um número inteiro de períodos na janela de análise.

Quando $f_0 \cdot N$ **não é inteiro** (como o $31{,}59$ deste experimento), os nulos do lóbulo principal não coincidem com a grade DFT — os lóbulos laterais aparecem em diversos *bins*, e o vazamento é visível.

Em situações práticas, **nunca se conhece exatamente a frequência do sinal a priori**, então a amostragem coerente é apenas uma idealização. O janelamento é, portanto, **a regra geral em análise espectral prática**, não a exceção.

---

## 5. Correção de Ganho

Janelas não-retangulares **reduzem a energia total** do sinal (suprimem as bordas), o que produz **picos espectrais com magnitude reduzida** quando comparados com a janela retangular. Para comparações quantitativas, deve-se aplicar um **fator de correção de ganho coerente**:

$$X_{\text{corrigido}}[k] = \frac{X[k]}{\overline{w}}, \qquad \overline{w} = \frac{1}{N}\sum_{n=0}^{N-1} w[n]$$

| Janela | $\overline{w}$ (ganho coerente) |
|---|:---:|
| Retangular | $1{,}00$ |
| Hann | $0{,}50$ |
| Hamming | $0{,}54$ |
| Blackman | $0{,}42$ |

Em medições absolutas (e.g. níveis em dBV ou dBSPL), essa correção é essencial. Em análises comparativas ou na simples identificação de picos, frequentemente é omitida.

---

## Síntese

| Aspecto | Resultado |
|---|---|
| Sinal | Senoide com $f_0 = 0{,}1234$, $N = 256$ |
| Sem janela (retangular) | Pico estreito, vazamento alto ($-13$ dB) |
| Com janela Hann | Pico mais largo, vazamento bem menor ($-32$ dB) |
| Com janela Hamming | Pico semelhante a Hann, 1º lóbulo lateral em $-43$ dB |
| Compromisso fundamental | Resolução estreita ⟷ vazamento alto |
| Recomendação geral | Hann ou Hamming para análise espectral padrão |

O janelamento é uma técnica **obrigatória** sempre que se analisa um sinal finito cuja frequência não cai exatamente sobre a grade DFT — o que, na prática, é quase sempre o caso. A escolha da janela é um problema de engenharia: deve refletir o que se está procurando no espectro (resolução fina vs. supressão de fundo) e a relação de magnitude esperada entre as componentes.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LYONS (2011)*
