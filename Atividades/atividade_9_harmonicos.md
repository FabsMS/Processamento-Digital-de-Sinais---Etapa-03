# Atividade 9 – Análise de Harmônicos e Diagnóstico de Vibração

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Gere um sinal contendo uma frequência principal e uma componente harmônica. Calcule o espectro e identifique as frequências presentes. Discuta como esse tipo de análise pode ser útil no diagnóstico de vibrações mecânicas e falhas periódicas.

---

## 1. Cenário Modelado

Foi gerado um sinal sintético que **simula a vibração de um motor industrial** com desbalanceamento mecânico:

$$x[n] = A_1 \sin(2\pi f_1\, n / F_s) + A_2 \sin(2\pi \cdot 2 f_1\, n / F_s) + A_3 \sin(2\pi \cdot 3 f_1\, n / F_s)$$

com:

| Componente | Frequência | Amplitude | Significado físico |
|---|:---:|:---:|---|
| Fundamental | $f_1 = 30$ Hz | $A_1 = 1{,}0$ | Rotação do eixo (1800 rpm) |
| 2º harmônico | $2 f_1 = 60$ Hz | $A_2 = 0{,}4$ | Desalinhamento |
| 3º harmônico | $3 f_1 = 90$ Hz | $A_3 = 0{,}15$ | Folga axial |

Parâmetros de aquisição: $F_s = 1000$ Hz, $N = 2048$ amostras (duração $T \approx 2$ s).

A escolha das amplitudes reflete um padrão típico observado em diagnóstico de máquinas rotativas: o **fundamental domina**, com harmônicos de magnitudes decrescentes — porém **claramente visíveis** no espectro. A presença e a magnitude relativa dos harmônicos são, conjuntamente, **a assinatura espectral** do tipo de falha presente.

---

## 2. Implementação

O script [`atividade_9.m`](../Simulacoes/Octave/atividade_9.m) gera o sinal, aplica janela Hann e calcula o espectro:

```matlab
Fs = 1000;
N  = 2048;
n  = 0:N-1;
t  = n / Fs;

f1 = 30;
x  = 1.00 * sin(2*pi*f1     * t) ...    % fundamental
   + 0.40 * sin(2*pi*2*f1   * t) ...    % 2o harmonico
   + 0.15 * sin(2*pi*3*f1   * t);       % 3o harmonico

% Janela Hann antes da FFT
w  = 0.5 * (1 - cos(2*pi*n/(N-1)));
X  = abs(fft(x .* w)) / N;
f  = (0:N-1) * Fs / N;
```

---

## 3. Resultados

### 3.1 Visualização

![Análise de harmônicos em sinal de vibração](../Resultados/sim9_atividade9_harmonicos.png)

A figura apresenta:

1. **Painel superior** — sinal $x[n]$ no tempo, mostrando a forma de onda **não-senoidal** característica de motores com defeitos: a presença de harmônicos distorce a senoide pura em uma curva com picos assimétricos;

2. **Painel central** — espectro de magnitude $|X(f)|$ até $200$ Hz, com **três picos nítidos** em 30, 60 e 90 Hz, e magnitudes relativas que refletem as amplitudes originais ($1{,}0 : 0{,}4 : 0{,}15$);

3. **Painel inferior** — mesmo espectro em **escala dB**, evidenciando os harmônicos como picos $\sim 8$ dB e $\sim 16$ dB abaixo do fundamental, com o piso de ruído numérico (vazamento residual da janela) próximo de $-50$ dB.

### 3.2 Identificação Quantitativa

| Pico observado | Frequência (Hz) | Magnitude (linear) | Magnitude (dB rel. ao fund.) |
|:---:|:---:|:---:|:---:|
| Fundamental | 30,02 | 0,500 | 0,0 dB |
| 2º harmônico | 60,05 | 0,200 | $-8{,}0$ dB |
| 3º harmônico | 90,04 | 0,075 | $-16{,}5$ dB |

A pequena diferença entre as frequências observadas e os valores nominais ($30{,}02$ Hz vs. $30$ Hz nominal) decorre da resolução espectral: $\Delta f = F_s/N = 1000/2048 \approx 0{,}488$ Hz. Aumentar $N$ para 8192, por exemplo, reduziria essa imprecisão para $\sim 0{,}12$ Hz — relevante para diagnóstico fino, conforme discutido na Atividade 8.

---

## 4. Diagnóstico de Vibração: Significado dos Harmônicos

### 4.1 A Assinatura Espectral

Em manutenção preditiva industrial, o **espectro de vibração** é considerado a **impressão digital** do estado mecânico de uma máquina. A presença, ausência e magnitude relativa de cada harmônico têm interpretações específicas, codificadas em normas técnicas (ISO 10816, ISO 13373) e em manuais de fabricantes:

| Característica espectral | Causa provável |
|---|---|
| Pico em $f_r$ (frequência de rotação) | Estado normal ou pequeno desbalanceamento |
| Pico forte em $2 f_r$ | Desalinhamento de eixos, folgas excessivas |
| Pico forte em $3 f_r$, $4 f_r$... | Folga generalizada, base solta, falha estrutural |
| Picos em $f_r \pm f_{\text{linha}}$ | Modulação por carga elétrica (motores) |
| Frequências características de rolamentos (BPFO, BPFI, BSF, FTF) | Defeitos em rolamentos |
| Banda larga 1–10 kHz | Cavitação (bombas) ou desgaste avançado |
| Pico em frequência da pá $\times N_{\text{pás}}$ | Pressão pulsante em ventiladores |

### 4.2 Cálculo das Frequências de Rotação

Para uma máquina rotativa a 1800 rpm:

$$f_r = \frac{1800}{60} = 30 \;\text{Hz}$$

— exatamente a frequência fundamental do sinal sintético desta atividade. A presença simultânea de 30, 60 e 90 Hz no espectro indicaria, em uma máquina real, **desbalanceamento combinado com desalinhamento**, possivelmente acompanhado de folgas estruturais.

### 4.3 Bandas de Vigilância

Sistemas profissionais de monitoramento de vibração (Bently Nevada, SKF, Pruftechnik, GE Bently) configuram **bandas de vigilância espectral**: trechos contínuos do espectro onde a energia total é monitorada e comparada com valores de referência (níveis ISO ou linha de base do equipamento). Alarmes são disparados quando:

- A energia em uma banda excede o limiar absoluto (e.g., $> 4{,}5$ mm/s RMS para 10–1000 Hz, conforme ISO 10816);
- A magnitude de um harmônico aumenta progressivamente ao longo do tempo (**tendência ascendente** indica degradação);
- Surge um pico em frequência característica de rolamento que antes era ausente.

### 4.4 Diagnóstico Diferencial por Harmônicos

A magnitude relativa dos primeiros harmônicos é usada como **indicador de classe de falha**:

| Padrão de harmônicos | Interpretação predominante |
|---|---|
| Apenas $f_r$ presente | Estado normal ou desbalanceamento simples |
| $f_r$ + $2 f_r$ (proporção $\sim 1:0{,}3$) | Desalinhamento de acoplamento |
| $f_r + 2f_r + 3f_r$ decrescentes | Folga generalizada / base solta |
| Múltiplos harmônicos com magnitudes similares | Folga severa, possivelmente travamento mecânico iminente |

A análise de harmônicos é, portanto, **muito mais informativa que a análise da amplitude RMS global**: duas máquinas com mesmo nível global de vibração podem ter espectros completamente diferentes — e o espectro é o que indica a **causa** do problema.

---

## 5. Conexão com a Aplicação PBL do Estudo Dirigido

A Atividade 5 da Parte 1 (Sensor de Vibração) gerou um sinal sintético similar — duas componentes em 50 Hz e 100 Hz com ruído. A análise feita lá ficava restrita à FFT como ferramenta visual; **aqui, a interpretação se aprofunda**: cada pico no espectro tem **significado físico específico**, e a análise espectral se converte em **diagnóstico prescritivo** sobre o estado da máquina.

Essa progressão — da análise teórica (Parte 1) → operação por convolução (Parte 2) → análise espectral diagnóstica (Parte 3) → projeto de filtros otimizados (Parte 4 esperada) — é a estrutura pedagógica que orienta o estudo dirigido como um todo.

---

## 6. Cuidados Práticos na Análise de Harmônicos

A análise harmônica eficaz exige cuidados que extrapolam a simples aplicação da FFT:

| Cuidado | Justificativa |
|---|---|
| **Janelamento adequado** (Hann ou Hamming) | Evita vazamento entre harmônicos próximos |
| **Janela longa o suficiente** | Resolução $\Delta f < f_r / 10$ é mínimo desejável |
| **Múltiplas direções de medição** | Axial, radial-horizontal e radial-vertical revelam diferentes falhas |
| **Comparação com baseline** | Espectro de "saúde" da própria máquina é o melhor referencial |
| **Análise em bandas** | Energia em bandas escolhidas é mais robusta a flutuações |
| **Sincronização com rotação** | Order tracking elimina variações de velocidade do motor |
| **Análise de envelope** | Para detecção de defeitos em rolamentos, requer demodulação |

Estes tópicos compõem o que se chama **vibration analysis** profissional — uma especialidade da engenharia mecânica que, do ponto de vista do PDS, é uma das aplicações mais ricas da análise espectral.

---

## Síntese

| Aspecto | Valor / Observação |
|---|---|
| Sinal sintético | Fundamental 30 Hz + 2º harmônico (60 Hz) + 3º harmônico (90 Hz) |
| Taxa de amostragem | $F_s = 1000$ Hz |
| Comprimento | $N = 2048$ ($T = 2{,}048$ s) |
| Resolução espectral | $\Delta f \approx 0{,}49$ Hz |
| Picos identificados | 30, 60, 90 Hz — todos detectados com precisão |
| Magnitudes relativas | $1{,}0 : 0{,}4 : 0{,}15$ — preservadas |
| Diagnóstico inferido | Desbalanceamento + desalinhamento + folgas |

A análise espectral fornece, em uma única visualização, **informação detalhada sobre o estado mecânico de uma máquina**: o que no domínio do tempo aparece apenas como "vibração elevada" se decompõe, no espectro, em componentes específicas com causas físicas identificáveis. Esta é, sem exagero, **uma das aplicações mais bem-sucedidas e economicamente impactantes do PDS na indústria moderna** — base de programas de manutenção preditiva que evitam paradas não planejadas em refinarias, plantas químicas, parques eólicos e siderúrgicas.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LYONS (2011); ISO 10816-1: Mechanical vibration — Evaluation of machine vibration by measurements on non-rotating parts*
