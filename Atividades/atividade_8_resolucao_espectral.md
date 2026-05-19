# Atividade 8 – Resolução Espectral e Influência de $N$

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Considere dois sinais com durações diferentes, mas com a mesma frequência fundamental. Calcule a FFT de ambos e compare a resolução espectral obtida. Explique a influência do número de amostras na análise em frequência.

---

## 1. Cenário Modelado

Foram gerados dois sinais com a **mesma frequência fundamental** mas durações distintas. Para tornar a análise mais ilustrativa, cada sinal contém **duas senoides próximas em frequência** — um cenário em que a resolução espectral é decisiva:

$$x[n] = \cos(2\pi f_1\, n) + \cos(2\pi f_2\, n)$$

com $f_1 = 0{,}1000$ e $f_2 = 0{,}1100$, e três comprimentos distintos:

| Caso | $N$ (amostras) | $\Delta f = 1/N$ | Razão $|f_2 - f_1|/\Delta f$ |
|:---:|:---:|:---:|:---:|
| A | 64 | 0,01563 | 0,64 |
| B | 256 | 0,003906 | 2,56 |
| C | 1024 | 0,000977 | 10,24 |

A diferença entre as duas frequências é $|f_2 - f_1| = 0{,}01$ (em frequência normalizada). A razão entre essa diferença e a resolução espectral $\Delta f$ determina se as duas frequências serão **resolvidas como picos distintos** ou se **se fundirão em um único pico aparente**.

---

## 2. Critério de Rayleigh para Resolução

O critério clássico, herdado da óptica e adaptado ao PDS, estabelece que duas frequências são **resolvíveis** se a separação entre elas é maior que a **largura do lóbulo principal** da janela utilizada.

Para a janela retangular:

$$\Delta f_{\min} = \frac{1}{N}\;\text{(em frequência normalizada)}$$

ou, em frequência analógica (com taxa de amostragem $F_s$):

$$\Delta f_{\min} = \frac{F_s}{N} = \frac{1}{T}$$

onde $T = N / F_s$ é o **tempo de observação** do sinal.

A regra prática é direta: **a resolução é o inverso do tempo de observação**. Esta é uma versão discreta do princípio de **incerteza tempo-frequência** — análogo discreto do princípio de Heisenberg.

---

## 3. Implementação

O script [`atividade_8.m`](../Simulacoes/Octave/atividade_8.m) gera os três sinais e calcula suas FFTs, exibindo o trecho de espectro próximo às duas frequências:

```matlab
f1 = 0.10;
f2 = 0.11;
Ns = [64 256 1024];

for k = 1:length(Ns)
    N = Ns(k);
    n = 0:N-1;
    x = cos(2*pi*f1*n) + cos(2*pi*f2*n);
    X = abs(fft(x)) / N;
    f = (0:N-1) / N;
    % visualizar trecho [0.08, 0.13] para ver os dois picos
end
```

---

## 4. Resultados

### 4.1 Visualização

![Influência de N na resolução espectral](../Resultados/sim8_atividade8_resolucao.png)

A figura mostra os três espectros sobre o mesmo intervalo de frequência $[0{,}08;\, 0{,}13]$:

| Caso | $N$ | $\Delta f$ | Observação no espectro |
|:---:|:---:|:---:|---|
| A | 64 | 0,0156 | **Picos fundidos** — só se vê um pico largo |
| B | 256 | 0,0039 | **Picos parcialmente separáveis** — vê-se um "ombro" |
| C | 1024 | 0,00098 | **Dois picos bem distinguíveis** em $f_1$ e $f_2$ |

### 4.2 Análise dos Casos

**Caso A ($N = 64$):** A resolução espectral é $\Delta f = 0{,}0156$, **maior** que a separação real entre as frequências ($0{,}01$). Os dois lóbulos principais se sobrepõem completamente e formam um único pico, cuja posição é uma média ponderada das duas frequências. **Não há informação espectral suficiente para detectar que existem duas componentes.**

**Caso B ($N = 256$):** A resolução melhora para $\Delta f = 0{,}0039$, **menor** que a separação. Os dois picos começam a aparecer separadamente, mas com sobreposição parcial entre seus lóbulos principais. O espectro mostra uma estrutura com um pico assimétrico ou um "ombro" — o observador atento percebe a presença de duas componentes, mas a quantificação exata ainda é difícil.

**Caso C ($N = 1024$):** Com $\Delta f = 0{,}001$, dez vezes menor que a separação, os dois picos aparecem **completamente resolvidos**, com vazamento residual entre eles próximo do piso espectral. **Esta é a configuração para análise quantitativa precisa.**

---

## 5. Análise: Por Que a Duração Define a Resolução

### 5.1 Argumento Matemático

A DFT amostra a DTFT em $N$ pontos uniformemente espaçados do círculo unitário. Se a janela de análise contém apenas $N$ amostras, o sinal observado dura $T = N/F_s$ segundos. A largura efetiva do lóbulo principal de uma senoide truncada por janela retangular é:

$$\Delta\omega = \frac{2\pi}{N}, \qquad \Delta f = \frac{1}{N} \;\text{(normalizada)}$$

Essa largura é **um propriedade intrínseca da janela temporal**, não da grade DFT. Mesmo que se aumente artificialmente o número de *bins* da DFT (por exemplo, via *zero-padding*, vide Seção 6), a largura do lóbulo principal **não diminui** — só passa a ser **amostrada mais densamente**.

### 5.2 Argumento Físico

Para distinguir duas oscilações de frequências $f_1$ e $f_2$, é necessário observar pelo menos **um período de batimento** entre elas:

$$T_{\text{batimento}} = \frac{1}{|f_2 - f_1|}$$

Se o tempo de observação $T$ é menor que esse período, as duas senoides "parecem" um único sinal com pequena modulação de amplitude — sem oscilação completa do batimento, é impossível desambiguá-las. **A resolução espectral é uma manifestação direta dessa restrição física.**

### 5.3 Como Melhorar a Resolução

A única forma genuína de melhorar a resolução é **aumentar o tempo de observação** $T$ — seja aumentando $N$ a $F_s$ fixo, seja diminuindo $F_s$ a $N$ fixo (com a precaução de Nyquist).

**Não funciona** para melhorar a resolução:
- **Aumentar $F_s$ sem aumentar $N$:** reduz $T = N/F_s$, **piora** a resolução em frequência normalizada;
- **Zero-padding:** apenas **interpola** o espectro entre os *bins* já existentes — útil para visualização, mas não acrescenta informação real;
- **Mudança de janela:** janelas suaves (Hann, Hamming) **pioram** a resolução em troca de menor vazamento.

---

## 6. Nota sobre Zero-Padding

Uma técnica frequentemente confundida com aumento de resolução é o **zero-padding**: estender o sinal com zeros até uma duração maior $N' > N$ antes de calcular a FFT. O efeito é:

$$X_{\text{padded}}[k'] = X_{\text{original}}(e^{j 2\pi k'/N'})$$

ou seja, a DFT amostra a **mesma DTFT** em $N'$ pontos mais finos, em vez de $N$. Visualmente, o espectro fica **mais suave** (mais pontos por unidade de frequência), mas:

- Os picos não se tornam mais estreitos;
- Componentes próximas que se fundiam continuam se fundindo;
- A **resolução real** não muda — está fixada pela duração efetiva do sinal não-nulo.

Zero-padding é útil para:

1. **Visualização** — espectros com aparência mais "suave" e profissional;
2. **Localização precisa de picos** — interpolar para encontrar o máximo entre dois *bins* originais;
3. **Adequação a algoritmos de FFT que exigem $N = 2^k$**.

Mas **não substitui a coleta de mais amostras** quando a resolução é insuficiente.

---

## 7. Implicação Prática: O Compromisso $T$ vs. Estacionariedade

Aumentar $T$ para melhorar a resolução tem um **limite físico**: o sinal precisa ser **estacionário** durante toda a janela de observação. Em sinais reais — vibrações de máquinas, sons musicais, sinais biomédicos — a estacionariedade rigorosa raramente vale por muito tempo.

A consequência é um **compromisso fundamental**:

- **$T$ pequeno** → boa adaptação a sinais não-estacionários, mas resolução pobre;
- **$T$ grande** → boa resolução, mas o sinal pode ter mudado durante a observação.

Esse compromisso motiva técnicas mais sofisticadas como **STFT** (*Short-Time Fourier Transform*) e **transformada wavelet**, que produzem representações conjuntas tempo-frequência. Esses tópicos extrapolam o escopo desta etapa, mas é importante notar que **a "resolução espectral" perfeita é, na prática, uma idealização** — em sinais reais, sempre se navega entre as restrições temporais e espectrais.

---

## Síntese

| Aspecto | Caso A | Caso B | Caso C |
|---|:---:|:---:|:---:|
| $N$ | 64 | 256 | 1024 |
| $\Delta f = 1/N$ | 0,0156 | 0,0039 | 0,00098 |
| Separação $|f_2 - f_1|$ | 0,01 | 0,01 | 0,01 |
| Razão $|f_2-f_1|/\Delta f$ | 0,64 | 2,56 | 10,24 |
| Picos resolvidos? | ✗ Fundidos | ⚠ Parciais | ✓ Distintos |

A resolução espectral é uma **propriedade do tempo de observação** ($T = N/F_s$), e não uma característica que se pode "melhorar com mais processamento". Para distinguir duas frequências próximas, deve-se **coletar amostras durante um intervalo maior** — fato que constitui o **princípio da incerteza** discreto entre tempo e frequência.

A consequência prática é direta: **o projeto de qualquer sistema de análise espectral começa pela escolha cuidadosa de $N$**, com base em uma estimativa da menor separação de frequências que se deseja detectar. Essa decisão precede todas as outras (escolha da janela, normalização, *zero-padding*).

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LYONS (2011)*
