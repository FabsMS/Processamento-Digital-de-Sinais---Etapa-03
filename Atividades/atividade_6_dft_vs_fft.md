# Atividade 6 – DFT Direta vs. FFT: Equivalência Numérica e Custo Computacional

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Implemente a DFT de forma direta, utilizando a definição matemática, para um sinal curto com poucas amostras. Em seguida, compare o resultado obtido com a função `fft`. Discuta a equivalência entre os resultados e a diferença no custo computacional.

---

## 1. Definição Matemática da DFT

Pela definição apresentada no Resumo Teórico (Seção 3.1), a Transformada Discreta de Fourier de uma sequência $x[n]$ de comprimento $N$ é:

$$X[k] = \sum_{n=0}^{N-1} x[n]\, e^{-j 2\pi k n / N}, \qquad k = 0, 1, \ldots, N-1$$

A implementação direta segue **literalmente essa definição**: dois laços aninhados, um sobre $k$ (frequências) e outro sobre $n$ (amostras), com acumulação complexa do produto $x[n] \cdot W_N^{kn}$, onde $W_N = e^{-j 2\pi/N}$ é o **fator de rotação**.

---

## 2. Implementação

### 2.1 Sinal de Teste

Foi escolhido um sinal curto, com $N = 8$ amostras, contendo duas senoides:

$$x[n] = \cos(2\pi \cdot \tfrac{1}{8}\, n) + 0{,}5\cos(2\pi \cdot \tfrac{2}{8}\, n)$$

A escolha de $N = 8$ tem duas razões:

- É pequeno o suficiente para que o laço duplo da DFT direta seja imediato;
- As frequências $f_1 = 1/8$ e $f_2 = 2/8$ caem **exatamente sobre os *bins* da DFT** ($k = 1$ e $k = 2$), produzindo espectros "limpos" sem vazamento — facilitando a verificação visual da equivalência.

### 2.2 DFT Direta em Octave

```matlab
function X = dft_direta(x)
    N = length(x);
    X = zeros(1, N);
    for k = 0:N-1
        soma = 0;
        for n = 0:N-1
            soma = soma + x(n+1) * exp(-1j * 2*pi * k * n / N);
        end
        X(k+1) = soma;
    end
end
```

A implementação é **transcrição literal** da definição matemática. Nada de otimização: apenas dois laços, com produto complexo e soma acumulada.

### 2.3 Comparação com `fft`

O script [`atividade_6.m`](../Simulacoes/Octave/atividade_6.m) executa ambas as transformadas e compara componente a componente:

```matlab
X_dft = dft_direta(x);
X_fft = fft(x);
erro  = max(abs(X_dft - X_fft));
```

---

## 3. Resultados

### 3.1 Equivalência Numérica

Os dois cálculos produzem **resultados praticamente idênticos**:

| $k$ | DFT direta (módulo) | FFT (módulo) | Diferença |
|:---:|:---:|:---:|:---:|
| 0 | 0,000 | 0,000 | $< 10^{-15}$ |
| 1 | 4,000 | 4,000 | $< 10^{-15}$ |
| 2 | 2,000 | 2,000 | $< 10^{-15}$ |
| 3 | 0,000 | 0,000 | $< 10^{-15}$ |
| 4 | 0,000 | 0,000 | $< 10^{-15}$ |
| 5 | 0,000 | 0,000 | $< 10^{-15}$ |
| 6 | 2,000 | 2,000 | $< 10^{-15}$ |
| 7 | 4,000 | 4,000 | $< 10^{-15}$ |

O erro máximo entre as duas implementações é da ordem de $10^{-15}$ — limitado apenas pela **precisão de máquina** do ponto flutuante de 64 bits (`double`). Isso confirma o ponto teórico central:

> **DFT direta e FFT calculam exatamente a mesma coisa — apenas usam caminhos computacionais diferentes.**

A FFT não é uma transformada "diferente" da DFT; é um algoritmo astutamente reorganizado para chegar ao mesmo resultado com muito menos operações.

### 3.2 Visualização

![Comparação DFT direta × FFT](../Resultados/sim6_atividade6_dft_vs_fft.png)

A figura confirma visualmente: os dois espectros são **graficamente indistinguíveis**. Os picos aparecem em $k = 1$ ($f = 1/8$) com magnitude 4, e em $k = 2$ ($f = 2/8$) com magnitude 2 — exatamente os valores esperados pela teoria (amplitude $A_i \cdot N/2$ para cada componente).

---

## 4. Análise Comparativa de Custo Computacional

### 4.1 Complexidade Assintótica

| Método | Operações (multiplicações complexas) |
|---|:---:|
| DFT direta | $N^2$ |
| FFT (radix-2) | $\tfrac{N}{2} \log_2 N$ |
| **Razão (ganho da FFT)** | $\dfrac{2N}{\log_2 N}$ |

### 4.2 Tabela de Operações para Diversos $N$

| $N$ | DFT direta ($N^2$) | FFT ($\tfrac{N}{2}\log_2 N$) | Razão DFT/FFT |
|:---:|:---:|:---:|:---:|
| 8 | 64 | 12 | 5,3× |
| 64 | 4 096 | 192 | 21× |
| 256 | 65 536 | 1 024 | 64× |
| 1 024 | 1 048 576 | 5 120 | 205× |
| 4 096 | 16 777 216 | 24 576 | 683× |
| 16 384 | 268 435 456 | 114 688 | 2 341× |
| 65 536 | $\sim 4{,}3 \times 10^9$ | 524 288 | 8 192× |

Para $N = 1024$, a FFT é **mais de 200× mais rápida** que a DFT direta. Para $N$ maiores, o ganho cresce ainda mais — chegando a fatores de milhares em sinais de áudio ou vibração com janelas longas.

### 4.3 Medida Experimental

O script [`atividade_6.m`](../Simulacoes/Octave/atividade_6.m) também realiza, para fins de demonstração, a medida do tempo de execução da DFT direta versus a FFT para diferentes valores de $N$, usando `tic`/`toc`. Os resultados, embora variem com o hardware, tipicamente confirmam o crescimento quadrático da DFT direta versus o crescimento $N \log N$ da FFT — divergência que se torna espetacular a partir de $N \approx 2^{10}$.

---

## 5. Por Que a FFT É Tão Mais Rápida

O algoritmo Cooley-Tukey, na sua versão clássica radix-2, baseia-se em **dividir o problema** em duas DFTs menores e combinar os resultados. A ideia central é a **propriedade de simetria** das exponenciais complexas:

$$W_N^{k(2m)} = W_{N/2}^{km}, \qquad W_N^{k(2m+1)} = W_N^k \cdot W_{N/2}^{km}$$

Separando $x[n]$ em amostras de índice par $x[2m]$ e ímpar $x[2m+1]$:

$$X[k] = \underbrace{\sum_{m=0}^{N/2-1} x[2m]\, W_{N/2}^{km}}_{\text{DFT dos pares: } G[k]} \;+\; W_N^k \cdot \underbrace{\sum_{m=0}^{N/2-1} x[2m+1]\, W_{N/2}^{km}}_{\text{DFT dos impares: } H[k]}$$

ou seja:

$$X[k] = G[k] + W_N^k\, H[k]$$

Esta decomposição reduz um problema de tamanho $N$ a **dois problemas de tamanho $N/2$**, mais $N$ multiplicações e somas. Aplicando recursivamente até subproblemas de tamanho 1, chega-se a $\log_2 N$ "níveis", cada um custando $\mathcal{O}(N)$ — daí o total $\mathcal{O}(N \log N)$.

Visualmente, o algoritmo é representado pelo famoso **diagrama "borboleta" da FFT**, em que pares de amostras se combinam em cada nível de recursão de forma extremamente regular — propícia, inclusive, à implementação em hardware (FPGAs e DSPs dedicados executam FFTs com pipelining e paralelismo agressivos).

---

## 6. Quando Usar Cada Implementação

| Situação | Implementação recomendada |
|---|---|
| $N$ pequeno (≤ 16), código didático | DFT direta — transparente e fácil de auditar |
| Análise espectral comum, $N$ potência de 2 | FFT padrão (`fft` do Octave/MATLAB/NumPy) |
| $N$ qualquer não-potência de 2 | FFT mista-radix (já implementada nas bibliotecas) |
| Tempo real em microcontrolador | FFT otimizada (CMSIS-DSP, KissFFT) |
| FFT muito longa em GPU | Bibliotecas dedicadas (cuFFT, ArrayFire) |

**Na prática profissional, ninguém implementa DFT direta** exceto em contextos didáticos ou para verificação. Toda biblioteca científica moderna fornece FFTs altamente otimizadas — frequentemente com aceleração por SIMD, *multithreading* e suporte a hardware específico.

---

## Síntese

| Aspecto | DFT direta | FFT |
|---|:---:|:---:|
| Resultado numérico | Idêntico (até precisão de máquina) | Idêntico (até precisão de máquina) |
| Operações | $\mathcal{O}(N^2)$ | $\mathcal{O}(N \log N)$ |
| Implementação | 2 laços `for`, 5 linhas | Algoritmo Cooley-Tukey |
| Uso prático | Apenas didático | Padrão em toda biblioteca de PDS |
| Ganho para $N = 1024$ | — | $\sim 200\times$ mais rápido |
| Ganho para $N = 65\,536$ | — | $\sim 8000\times$ mais rápido |

Esta atividade ilustra um ponto epistemológico importante: **algoritmos diferentes podem computar exatamente a mesma função matemática com custos radicalmente diferentes**. A FFT é, sem exagero, **um dos algoritmos mais influentes do século XX**, viabilizando aplicações que seriam impensáveis com a DFT direta — desde radar e sonar nos anos 1960 até OFDM em redes 5G nos dias atuais. A equivalência numérica verificada experimentalmente confirma que a otimização não vem ao custo de exatidão: a FFT chega ao mesmo destino que a DFT direta, mas por um caminho muito mais curto.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); COOLEY, J. W.; TUKEY, J. W. An algorithm for the machine calculation of complex Fourier series, Math. Comp., 1965; LYONS (2011)*
