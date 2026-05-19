# Resumo Teórico – Parte 3
## Análise no Domínio da Frequência

**Disciplina:** Processamento Digital de Sinais  

---

## 1. Introdução: Por Que Analisar Sinais no Domínio da Frequência?

A análise de sinais no **domínio do tempo** descreve como a amplitude de uma sequência $x[n]$ evolui amostra a amostra. Essa representação é natural e intuitiva, mas frequentemente **oculta a estrutura interna** do sinal: oscilações periódicas, harmônicos, ruído de banda larga e componentes espectrais sobrepostas aparecem todas misturadas em uma única curva temporal.

A **análise no domínio da frequência** complementa essa visão ao decompor o sinal em suas **componentes oscilatórias elementares** — senoides e exponenciais complexas — revelando explicitamente quais frequências estão presentes e com que intensidade contribuem para o sinal observado. Essa dualidade tempo-frequência é, ao lado da convolução (Parte 2), um dos pilares conceituais do PDS.

Em termos práticos, é a análise espectral que permite responder a perguntas como: *qual é a frequência dominante de uma vibração mecânica?*; *há harmônicos indicando desbalanceamento?*; *que frequências de ruído precisam ser filtradas?*; *o sinal foi amostrado com taxa adequada?*. Todas essas perguntas, abordadas no Problema Norteador desta etapa, exigem ferramentas matemáticas específicas — DTFT, DFT, FFT e Transformada-Z — apresentadas a seguir.

---

## 2. Transformada de Fourier em Tempo Discreto (DTFT)

### 2.1 Definição

A **Transformada de Fourier em Tempo Discreto** (DTFT) de uma sequência $x[n]$ é definida por:

$$X(e^{j\omega}) = \sum_{n=-\infty}^{+\infty} x[n]\, e^{-j\omega n}$$

onde $\omega$ é a **frequência digital** medida em rad/amostra, com $\omega \in [-\pi, \pi]$ (ou equivalentemente $[0, 2\pi]$).

A transformada inversa recupera $x[n]$ a partir de $X(e^{j\omega})$:

$$x[n] = \frac{1}{2\pi} \int_{-\pi}^{\pi} X(e^{j\omega})\, e^{j\omega n}\, d\omega$$

### 2.2 Interpretação Física

$X(e^{j\omega})$ é uma **função contínua e periódica de período $2\pi$** que descreve a distribuição da energia (ou da informação) do sinal $x[n]$ ao longo das frequências digitais. Em palavras:

- $|X(e^{j\omega})|$ é o **espectro de magnitude** — indica o "peso" de cada frequência no sinal;
- $\arg X(e^{j\omega})$ é o **espectro de fase** — indica o deslocamento temporal relativo de cada componente.

A relação entre frequência digital $\omega$ e frequência analógica $f$ (em Hz) depende da taxa de amostragem $F_s$:

$$\omega = 2\pi \frac{f}{F_s}, \qquad f = \omega \cdot \frac{F_s}{2\pi}$$

Assim, $\omega = \pi$ rad/amostra corresponde à frequência de Nyquist $F_s/2$.

### 2.3 Propriedades Fundamentais

| Propriedade | Domínio do tempo | Domínio da frequência |
|---|---|---|
| Linearidade | $\alpha x_1[n] + \beta x_2[n]$ | $\alpha X_1(e^{j\omega}) + \beta X_2(e^{j\omega})$ |
| Deslocamento temporal | $x[n - n_0]$ | $X(e^{j\omega})\, e^{-j\omega n_0}$ |
| Modulação | $x[n]\, e^{j\omega_0 n}$ | $X(e^{j(\omega - \omega_0)})$ |
| Convolução | $x[n] * h[n]$ | $X(e^{j\omega}) \cdot H(e^{j\omega})$ |
| Multiplicação | $x[n] \cdot w[n]$ | $\frac{1}{2\pi} X(e^{j\omega}) \circledast W(e^{j\omega})$ |
| Conjugado simétrico | $x[n]$ real | $X(e^{-j\omega}) = X^*(e^{j\omega})$ |

A propriedade da **convolução no tempo ↔ multiplicação na frequência** é especialmente importante: ela conecta diretamente o estudo de sistemas LTI (Parte 2) com a análise espectral.

### 2.4 Limitação Prática

A DTFT, embora elegante teoricamente, **não pode ser calculada diretamente em computadores** por duas razões: o somatório é infinito e a variável $\omega$ é contínua. Para uso computacional, é necessário recorrer à DFT, que é uma versão **amostrada e finita** da DTFT.

---

## 3. Transformada Discreta de Fourier (DFT)

### 3.1 Definição

Para uma sequência finita $x[n]$ de $N$ amostras (com $n = 0, 1, \ldots, N-1$), a **Transformada Discreta de Fourier** é definida como:

$$X[k] = \sum_{n=0}^{N-1} x[n]\, e^{-j 2\pi k n / N}, \qquad k = 0, 1, \ldots, N-1$$

e sua inversa (IDFT):

$$x[n] = \frac{1}{N} \sum_{k=0}^{N-1} X[k]\, e^{j 2\pi k n / N}$$

### 3.2 Relação com a DTFT

A DFT corresponde à **amostragem uniforme da DTFT** em $N$ pontos do círculo unitário:

$$X[k] = X(e^{j\omega_k}), \qquad \omega_k = \frac{2\pi k}{N}$$

Cada índice $k$ representa, portanto, uma frequência específica:

$$f_k = \frac{k \cdot F_s}{N}, \qquad k = 0, 1, \ldots, N-1$$

### 3.3 Resolução Espectral

A separação entre raias consecutivas do espectro DFT é:

$$\Delta f = \frac{F_s}{N}$$

ou seja, a **resolução espectral é diretamente proporcional ao tempo de observação** $T = N/F_s$. Para distinguir duas frequências muito próximas, é necessário coletar amostras durante um intervalo suficientemente longo — não basta aumentar $F_s$.

### 3.4 Simetria Conjugada para Sinais Reais

Quando $x[n]$ é real, vale:

$$X[N - k] = X^*[k]$$

ou seja, a metade superior do espectro é redundante: basta exibir os índices $k = 0, 1, \ldots, N/2$, correspondentes a frequências de $0$ a $F_s/2$. Esse é o motivo pelo qual as funções `rfft` (Python) e `fft` truncada (Octave) são usadas para visualizar espectros de sinais reais.

### 3.5 Custo Computacional Direto

Avaliada diretamente pela definição, a DFT requer $N$ multiplicações complexas para cada um dos $N$ coeficientes $X[k]$, totalizando $\mathcal{O}(N^2)$ operações. Para $N = 1024$, isso significa mais de **um milhão de multiplicações**, tornando-a inviável em tempo real para sinais longos. Essa limitação motivou o desenvolvimento da FFT.

---

## 4. FFT — Fast Fourier Transform

### 4.1 Conceito

A **FFT** não é uma transformada distinta da DFT — é um **conjunto de algoritmos eficientes** para calculá-la. O algoritmo clássico, devido a Cooley e Tukey (1965), explora a periodicidade e a simetria das exponenciais complexas $W_N^{kn} = e^{-j 2\pi k n / N}$ para fatorizar a soma da DFT.

A complexidade computacional cai de $\mathcal{O}(N^2)$ para:

$$\mathcal{O}(N \log_2 N)$$

quando $N$ é potência de 2 (caso radix-2). Para $N = 1024$, isso reduz de $\sim 10^6$ para $\sim 10^4$ operações — **um ganho de 100×**, e ainda maior para $N$ maiores.

### 4.2 Importância Prática

A FFT é, sem exagero, **um dos algoritmos mais influentes da computação moderna**. Sem ela, não seriam viáveis em tempo real:

- Telecomunicações modernas (OFDM em Wi-Fi, 4G, 5G);
- Codificação de áudio (MP3, AAC) e vídeo (JPEG, MPEG);
- Analisadores de espectro digitais;
- Monitoramento de vibração em manutenção preditiva;
- Sonar, radar e processamento sísmico;
- Reconstrução de imagens médicas (tomografia, ressonância).

### 4.3 Equivalência Numérica DFT vs. FFT

É importante enfatizar: **DFT direta e FFT produzem exatamente os mesmos coeficientes** $X[k]$, a menos de erros de arredondamento de ponto flutuante. A FFT é apenas um caminho computacional mais curto. Essa equivalência será verificada experimentalmente na Atividade 6.

---

## 5. Transformada-Z

### 5.1 Definição

A **Transformada-Z** generaliza a DTFT ao representar uma sequência no plano complexo:

$$X(z) = \sum_{n=-\infty}^{+\infty} x[n]\, z^{-n}$$

onde $z \in \mathbb{C}$. Quando $z = e^{j\omega}$ (ou seja, no círculo unitário), a Transformada-Z se reduz à DTFT:

$$X(e^{j\omega}) = X(z)\Big|_{z = e^{j\omega}}$$

### 5.2 Região de Convergência (ROC)

A Transformada-Z só faz sentido nos valores de $z$ para os quais a série converge. Esse conjunto é chamado **Região de Convergência (ROC)**, e tem importância central na análise de sistemas:

| Tipo de sequência | Forma da ROC |
|---|---|
| Causal ($x[n] = 0$ para $n < 0$) | $|z| > r_1$ (exterior de um disco) |
| Anti-causal ($x[n] = 0$ para $n > 0$) | $|z| < r_2$ (interior de um disco) |
| Bilateral | $r_1 < |z| < r_2$ (anel) |

### 5.3 Pólos, Zeros e Função de Transferência

Para sistemas LTI descritos por equações de diferenças, a função de transferência tem forma de razão de polinômios:

$$H(z) = \frac{B(z)}{A(z)} = \frac{\sum_{k=0}^{M} b_k z^{-k}}{1 + \sum_{k=1}^{N} a_k z^{-k}}$$

As raízes de $B(z)$ são os **zeros**; as de $A(z)$ são os **pólos**. A localização dos pólos no plano-$z$ determina propriedades fundamentais:

- **Estabilidade BIBO:** sistema causal é estável $\iff$ todos os pólos estão **dentro do círculo unitário** ($|p_i| < 1$);
- **Comportamento dinâmico:** pólos próximos ao círculo unitário produzem resposta lenta; pólos próximos da origem, resposta rápida;
- **Resposta em frequência:** pólos próximos ao círculo unitário em ângulo $\omega_0$ produzem picos em $H(e^{j\omega_0})$.

### 5.4 Exemplo Canônico

Para o sistema $y[n] = a\, y[n-1] + x[n]$ (Atividade 3 da Parte 2 e Atividade 7 desta parte), a função de transferência é:

$$H(z) = \frac{1}{1 - a z^{-1}} = \frac{z}{z - a}$$

A ROC é $|z| > |a|$, e o único pólo está em $z = a$. Para $|a| < 1$ o pólo está dentro do círculo unitário e o sistema é **causal e estável**. A resposta ao impulso correspondente é $h[n] = a^n u[n]$, confirmando o resultado obtido por iteração na Parte 2.

### 5.5 Relação com a Estabilidade

A Transformada-Z é, portanto, a ferramenta natural para **diagnóstico de estabilidade** de sistemas digitais: ao invés de calcular $\sum |h[n]|$ (Parte 2), basta localizar os pólos no plano complexo. Essa é uma das razões pelas quais a Transformada-Z é tão usada em projeto de filtros e em controle digital.

---

## 6. Aliasing

### 6.1 O Fenômeno

O **aliasing** (ou *rebatimento espectral*) ocorre quando a frequência de amostragem $F_s$ é **insuficiente** para representar adequadamente o conteúdo espectral de um sinal contínuo. Pelo Teorema de Nyquist-Shannon (revisitado da Parte 1), a condição para amostragem sem aliasing é:

$$F_s \geq 2 F_{\max}$$

onde $F_{\max}$ é a maior frequência presente no sinal analógico. Quando essa condição é violada, frequências acima de $F_s/2$ são **rebatidas** para frequências mais baixas — isto é, aparecem no espectro discreto como se fossem componentes de frequências diferentes da real.

### 6.2 Equação do Rebatimento

Uma senoide analógica de frequência $f_0$ amostrada a $F_s$, com $f_0 > F_s/2$, produz uma sequência discreta indistinguível de uma senoide de frequência aparente:

$$f_{\text{ap}} = \big|\, f_0 - k F_s\,\big|, \quad k \in \mathbb{Z}$$

escolhido de modo que $f_{\text{ap}} \in [0, F_s/2]$.

**Exemplo:** Um sinal de 70 Hz amostrado a $F_s = 100$ Hz produz uma sequência idêntica à de uma senoide de $|70 - 100| = 30$ Hz — informação irrecuperável.

### 6.3 Interpretação Física

O aliasing é um fenômeno **irreversível**: uma vez que duas frequências se sobrepuseram na amostragem, nenhum processamento digital pode separá-las. Isso é claramente diferente do ruído, que pode ser atenuado por filtragem. A consequência prática é que **todo sistema de aquisição deve incluir um filtro anti-aliasing analógico** (passa-baixa com corte em $F_s/2$) antes do conversor A/D.

### 6.4 Exemplo Visual Clássico

O efeito "estroboscópico" das rodas de carros em filmes — em que as rodas parecem girar lentamente ou no sentido contrário — é exatamente aliasing temporal: a taxa de quadros do filme é insuficiente para representar a frequência real de rotação da roda.

---

## 7. Janelamento

### 7.1 O Problema do Truncamento

Sinais reais são, em princípio, de duração infinita. Para calcular sua DFT, é necessário **truncá-los** para uma janela finita de $N$ amostras. Esse truncamento equivale a multiplicar o sinal original por uma **janela retangular**:

$$x_N[n] = x[n] \cdot w_R[n], \qquad w_R[n] = \begin{cases} 1, & 0 \leq n \leq N-1 \\ 0, & \text{caso contrário} \end{cases}$$

Pela propriedade da multiplicação no tempo $\leftrightarrow$ convolução na frequência (Seção 2.3), o espectro do sinal truncado é a convolução do espectro original com a DTFT da janela. A janela retangular tem espectro do tipo $\sin(N\omega/2)/\sin(\omega/2)$ — uma função `sinc` com lóbulos laterais expressivos. Esses lóbulos causam **vazamento espectral** (*spectral leakage*): a energia de uma frequência real "vaza" para frequências vizinhas, contaminando o espectro.

### 7.2 Janelas de Suavização

Para reduzir esse vazamento, multiplica-se o sinal por uma **janela suave** $w[n]$ — uma função que decai gradualmente nas bordas. As mais usadas em PDS prático são:

| Janela | Expressão (para $0 \leq n \leq N-1$) | Característica principal |
|---|---|---|
| Retangular | $w[n] = 1$ | Lóbulo principal estreito, lóbulos laterais altos |
| Hann | $w[n] = 0{,}5\big[1 - \cos(2\pi n/(N-1))\big]$ | Bom compromisso geral |
| Hamming | $w[n] = 0{,}54 - 0{,}46\cos(2\pi n/(N-1))$ | Lóbulos laterais ainda menores que Hann |
| Blackman | combinação de três cossenos | Excelente atenuação, lóbulo principal largo |
| Kaiser | função de Bessel parametrizada por $\beta$ | Compromisso ajustável |

### 7.3 Compromisso Resolução vs. Vazamento

Toda janela impõe um compromisso fundamental:

- **Lóbulo principal mais estreito** → melhor resolução em frequência (distinguir picos próximos);
- **Lóbulos laterais mais baixos** → menor vazamento espectral (picos limpos, fundo escuro).

Essas duas exigências são **antagônicas**: a janela retangular tem o lóbulo principal mais estreito (resolução máxima), mas os lóbulos laterais mais altos (vazamento máximo). Hamming/Hann sacrificam um pouco da resolução para suprimir o vazamento. A escolha da janela é, portanto, um problema de **engenharia de compromissos** — análogo ao trade-off comprimento × distorção do filtro de média móvel (Parte 2).

### 7.4 Quando Usar Cada Janela

- **Retangular:** sinais transientes curtos onde toda a sequência é informativa;
- **Hann/Hamming:** análise espectral genérica de sinais estacionários — escolha padrão em vibração e áudio;
- **Blackman:** quando o vazamento deve ser minimizado mesmo às custas da resolução;
- **Kaiser:** projeto de filtros FIR com especificações precisas (Parte 4).

---

## 8. Aplicações Tecnológicas

A análise espectral é a base de inúmeras aplicações em engenharia. Algumas das mais relevantes para o contexto industrial e embarcado:

### 8.1 Análise de Vibração em Máquinas Rotativas

O espectro de um acelerômetro montado em um motor revela diretamente seu estado mecânico:

- Pico na **frequência de rotação** $f_r$ → desbalanceamento;
- Picos em $2f_r$, $3f_r$ (harmônicos) → desalinhamento ou folgas;
- Picos em frequências características de rolamentos (BPFO, BPFI, BSF, FTF) → defeitos de pista, esfera ou gaiola;
- Banda larga de alta frequência → cavitação ou desgaste avançado.

Esta é a base da **manutenção preditiva** moderna em indústrias químicas, petrolíferas e siderúrgicas.

### 8.2 Processamento de Áudio

A FFT está no coração de equalizadores, compressores de áudio (MP3/AAC usam DCT — variante de Fourier), reconhecimento de voz, afinadores digitais e síntese sonora. A representação espectral é também a forma natural de visualizar áudio (espectrograma).

### 8.3 Telecomunicações

A modulação OFDM (*Orthogonal Frequency Division Multiplexing*), base do Wi-Fi (802.11a/g/n/ac/ax), do 4G/LTE e do 5G, é literalmente uma DFT/IDFT realizada em hardware a cada símbolo transmitido. A FFT permitiu que essa técnica de altíssima eficiência espectral fosse viabilizada em hardware barato.

### 8.4 Diagnóstico Industrial e Instrumentação

Sensores embarcados em sistemas SCADA modernos enviam não apenas valores instantâneos, mas **assinaturas espectrais** que permitem diagnóstico remoto e em tempo real de motores, bombas, ventiladores e compressores. A combinação aquisição A/D → FFT → análise estatística é o padrão da Indústria 4.0.

---

## 9. Resposta ao Problema Norteador (PBL)

> *Como identificar, a partir do conteúdo espectral de um sinal real, informações relevantes sobre o comportamento dinâmico de um sistema físico e quais limitações práticas devem ser consideradas durante a aquisição e análise desses dados?*

A identificação de informações dinâmicas a partir do espectro de um sinal real segue uma sequência metodológica bem definida:

1. **Modelar a aquisição corretamente** — escolher $F_s \geq 2 F_{\max}$ (Nyquist-Shannon), com filtro anti-aliasing analógico antes do conversor A/D, para evitar contaminação irreversível por rebatimento espectral;

2. **Determinar o tempo de observação $T$** de acordo com a resolução espectral desejada, lembrando que $\Delta f = F_s/N = 1/T$ — distinguir um pico de 60 Hz de outro de 62 Hz exige no mínimo $T = 0{,}5$ s;

3. **Aplicar uma janela suave** (Hann ou Hamming, tipicamente) antes da FFT para reduzir o vazamento espectral que decorre do truncamento — fundamental quando o sinal contém componentes de magnitude muito diferentes;

4. **Calcular o espectro via FFT** (não DFT direta, por questão de eficiência), exibir $|X[k]|$ em função de $f_k = k F_s / N$, no intervalo $[0, F_s/2]$ por simetria conjugada;

5. **Interpretar fisicamente** os picos, harmônicos e o ruído de fundo em termos do sistema observado — rotações, ressonâncias, modos de vibração, interferências eletromagnéticas.

As **limitações práticas** que devem ser consideradas em todo o processo são:

- **Aliasing** — irreversível; só pode ser evitado *antes* da amostragem, jamais corrigido depois;
- **Vazamento espectral** — atenuado por janelamento, mas nunca eliminado;
- **Resolução espectral finita** — limitada pelo tempo de observação $T$;
- **Ruído de fundo** — define o piso de detectabilidade; componentes mais fracas que o ruído ficam ocultas;
- **Estacionariedade** — a FFT assume que o sinal não muda durante a janela de observação; sinais transientes exigem análises tempo-frequência (STFT, *wavelet*) — tópico avançado para etapas futuras.

A integração desses conceitos é exatamente o que é desenvolvido nas dez atividades práticas desta etapa — culminando, no Desafio, na aplicação a um sinal sintético realista de sensor industrial.

---

## Referências

- OPPENHEIM, A. V.; SCHAFER, R. W. *Discrete-Time Signal Processing*. 3. ed. Pearson, 2010.
- PROAKIS, J. G.; MANOLAKIS, D. G. *Digital Signal Processing: Principles, Algorithms and Applications*. 4. ed. Pearson, 2007.
- LATHI, B. P. *Signal Processing and Linear Systems*. Oxford University Press, 1998.
- LYONS, R. G. *Understanding Digital Signal Processing*. 3. ed. Pearson, 2011.
