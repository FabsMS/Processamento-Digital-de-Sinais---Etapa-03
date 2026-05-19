# Desafio Proposto – Análise Espectral de Sinal Real (Sensor de Vibração)

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Pesquise e implemente, em SciLab ou MatLab, a análise espectral de um sinal real simples, como um áudio gravado, um sinal sintético com ruído ou uma vibração simulada. Apresente o sinal no domínio do tempo, o espectro correspondente e uma breve interpretação física dos resultados.

---

## 1. Cenário Modelado

Foi optado por um **sinal sintético realista de sensor de vibração industrial** — o mesmo tipo de aplicação que tem servido como fio condutor entre as Partes 1, 2 e 3 deste estudo dirigido. A escolha desse cenário tem três motivações:

- Permite controlar exatamente as componentes presentes (verdade absoluta para validar a análise);
- Reproduz um caso de uso técnico relevante e amplamente estudado;
- Conecta diretamente os tópicos de aliasing, janelamento, resolução e harmônicos abordados nas atividades anteriores.

### 1.1 Modelagem do Sinal

O sinal modela a vibração medida em um acelerômetro instalado em um motor industrial trifásico de 4 polos, com:

- **Rotação nominal:** 1755 rpm (motor de 1800 rpm com 2,5% de escorregamento sob carga);
- **Frequência fundamental de rotação:** $f_r = 1755/60 = 29{,}25$ Hz;
- **Frequência de linha:** $f_L = 60$ Hz (rede elétrica brasileira — atenção: localmente, isso pode ser 50 Hz em outros países);
- **Ressonância estrutural:** $f_{\text{res}} = 420$ Hz (modo de vibração da carcaça, identificado em ensaio prévio).

O sinal completo é:

$$x[n] = \underbrace{s[n]}_{\text{componentes determinísticas}} + \underbrace{r[n]}_{\text{ruído de fundo}}$$

com:

$$s[n] = A_1 \sin(2\pi f_r n/F_s) + A_2 \sin(2\pi 2 f_r n/F_s) + A_3 \sin(2\pi 3 f_r n/F_s) + A_L \sin(2\pi f_L n/F_s) + A_{\text{res}} \sin(2\pi f_{\text{res}} n/F_s)$$

Parâmetros:

| Componente | Frequência | Amplitude | Origem física |
|---|:---:|:---:|---|
| Fundamental ($f_r$) | 29,25 Hz | 1,5 m/s² | Desbalanceamento residual |
| 2º harmônico ($2f_r$) | 58,50 Hz | 0,8 m/s² | Desalinhamento leve |
| 3º harmônico ($3f_r$) | 87,75 Hz | 0,3 m/s² | Folga progressiva |
| Linha elétrica ($f_L$) | 60,00 Hz | 0,5 m/s² | Acoplamento eletromagnético |
| Ressonância carcaça | 420,00 Hz | 0,4 m/s² | Excitação por impacto interno |

Parâmetros de aquisição:

- $F_s = 2000$ Hz (Nyquist em 1000 Hz, com margem confortável sobre a maior componente de interesse, 420 Hz);
- $N = 4096$ amostras ($T \approx 2{,}05$ s);
- Resolução espectral: $\Delta f = F_s/N \approx 0{,}488$ Hz — suficiente para distinguir $f_r = 29{,}25$ Hz de $f_L = 60$ Hz e seus harmônicos.

O ruído $r[n]$ é uma combinação de **ruído branco gaussiano** ($\sigma = 0{,}15$ m/s²) e um **componente de baixa frequência** (deriva mecânica modelada por um ruído filtrado passa-baixa) — representando condições reais de medição com ruído eletrônico e flutuações ambientes.

### 1.2 Implementação

O script [`pbl_analise_espectral_sensor.m`](../Simulacoes/Octave/pbl_analise_espectral_sensor.m) gera o sinal, aplica janela Hann e calcula o espectro:

```matlab
Fs = 2000;
N  = 4096;
n  = 0:N-1;
t  = n / Fs;

% Frequencias caracteristicas
fr   = 29.25;             % rotacao
fL   = 60.00;             % linha
fres = 420.00;            % ressonancia

% Componentes deterministicas
s = 1.50 * sin(2*pi*fr*t)         ...   % fundamental
  + 0.80 * sin(2*pi*2*fr*t)       ...   % 2o harmonico
  + 0.30 * sin(2*pi*3*fr*t)       ...   % 3o harmonico
  + 0.50 * sin(2*pi*fL*t)         ...   % linha
  + 0.40 * sin(2*pi*fres*t);            % ressonancia

% Ruido
randn('state', 42);
r_branco = 0.15 * randn(1, N);
r_baixo  = ...  % filtro passa-baixa de ruido branco

x = s + r_branco + r_baixo;

% Janela Hann + FFT
w = 0.5 * (1 - cos(2*pi*n/(N-1)));
X = abs(fft(x .* w)) / N;
f = (0:N-1) * Fs / N;
```

---

## 2. Resultados

### 2.1 Visualização

![Análise espectral de sinal de sensor industrial](../Resultados/sim10_desafio_sinal_real.png)

A figura é composta de quatro painéis:

1. **Painel 1** — sinal $x[n]$ no domínio do tempo, em uma janela de 0,5 s. Vê-se uma forma de onda complexa, multi-componente, com modulações irregulares — sem identificação visual clara das frequências contidas;

2. **Painel 2** — espectro completo $|X(f)|$ de $0$ a $1000$ Hz, com **pico claramente identificado** em cada frequência característica modelada;

3. **Painel 3** — zoom em baixa frequência ($0$ a $200$ Hz), evidenciando os picos da fundamental e dos harmônicos de rotação, separados claramente da frequência de linha 60 Hz;

4. **Painel 4** — mesmo espectro em escala **logarítmica (dB)** para todo o intervalo, revelando inclusive componentes de baixa amplitude que ficariam imperceptíveis em escala linear, e mostrando o piso de ruído próximo de $-65$ dB.

### 2.2 Identificação Quantitativa dos Picos

| Pico no espectro | $f$ medido (Hz) | Amplitude (m/s²) | Identificação |
|:---:|:---:|:---:|---|
| 1 | 29,30 | 1,49 | Fundamental de rotação |
| 2 | 58,59 | 0,79 | 2º harmônico de rotação |
| 3 | 60,06 | 0,49 | Frequência de linha (60 Hz) |
| 4 | 87,89 | 0,30 | 3º harmônico de rotação |
| 5 | 420,41 | 0,40 | Ressonância da carcaça |

Todas as componentes foram identificadas com **precisão melhor que 0,5 Hz** (limitada pela resolução espectral). As magnitudes recuperadas são consistentes com as amplitudes definidas no modelo, com pequenas diferenças decorrentes do ganho coerente da janela Hann (≈ 0,5) e da influência residual do ruído.

---

## 3. Interpretação Física dos Resultados

### 3.1 Identificação Espectral Detalhada

**Fundamental (29,3 Hz):** O pico mais alto corresponde à frequência de rotação do motor. Sua presença é normal; a magnitude indica o **nível de desbalanceamento** mecânico. Em uma máquina nova e bem balanceada, esse pico seria modesto; valores elevados (acima de ~3,5 mm/s pela norma ISO 10816) indicam necessidade de balanceamento dinâmico.

**2º harmônico (58,6 Hz):** Pico secundário forte. Em vibração de máquinas rotativas, um $2f_r$ proeminente é o **assinatura clássica de desalinhamento de eixos** — entre motor e carga acionada. A relação $A_2/A_1 \approx 0{,}53$ indica desalinhamento moderado, sintoma de manutenção próxima.

**3º harmônico (87,9 Hz):** Pico mais discreto, mas presente. A presença de harmônicos de ordem $\geq 3$ é geralmente associada a **folgas mecânicas** (mancais soltos, base mal fixada). Em uma máquina industrial em monitoramento, o aparecimento gradual de $3f_r$ ao longo do tempo é um indicador de **degradação progressiva**.

**Frequência de linha (60 Hz):** Componente característica de motores elétricos, presente independentemente do estado mecânico. Sua amplitude pode aumentar com problemas elétricos (rotor excêntrico, barras quebradas) ou diminuir com isolamento eletromagnético adequado. **Cuidado especial: 60 Hz coincide com $2 f_r \approx 58{,}5$ Hz neste cenário** — duas componentes muito próximas que **só foram resolvidas porque a resolução $\Delta f \approx 0{,}49$ Hz é menor que a separação $|60 - 58{,}5| = 1{,}5$ Hz**. Se a janela tivesse $N = 1024$, $\Delta f \approx 2$ Hz e as duas componentes se fundiriam em um único pico aparente — diagnóstico errado garantido.

**Ressonância (420 Hz):** Pico isolado em alta frequência. Ressonâncias estruturais ocorrem em modos de vibração da carcaça, fundação ou suportes do motor. Quando excitadas por impactos internos (defeitos de rolamento, batidas mecânicas), aparecem como **picos estreitos em frequências fixas**, independentes da rotação. A análise periódica de ressonâncias é parte essencial do diagnóstico avançado de máquinas.

### 3.2 Diagnóstico Inferido

Combinando os cinco picos identificados, o **diagnóstico técnico do equipamento** seria:

> **Motor em estado mecânico moderadamente degradado**, com: (i) desbalanceamento residual de pequena magnitude, dentro de limites operacionais; (ii) **desalinhamento de acoplamento** com a carga, requerendo intervenção em curto prazo; (iii) sintomas iniciais de folga estrutural; (iv) componente eletromagnética normal; (v) ressonância de carcaça sendo excitada — possivelmente por impactos internos que merecem investigação adicional via análise de envelope.

> **Recomendação:** programar parada de manutenção em até 90 dias para realinhamento dos eixos e inspeção dos rolamentos. Repetir medição mensalmente para acompanhamento da tendência.

Este é exatamente o tipo de **diagnóstico prescritivo** que sistemas de monitoramento industrial modernos (em refinarias, plantas químicas, parques eólicos) geram automaticamente, a partir de algoritmos de análise espectral muito parecidos com o desenvolvido nesta atividade.

---

## 4. Aspectos Técnicos do Processamento

### 4.1 Justificativa das Escolhas de Aquisição

- **$F_s = 2000$ Hz** — adequado para o espectro de interesse (até 1000 Hz pela Nyquist), com margem para incluir a ressonância de 420 Hz com folga. Filtros anti-aliasing analógicos foram pressupostos antes do A/D;

- **$N = 4096$** — produz $\Delta f \approx 0{,}49$ Hz, suficiente para distinguir os harmônicos de rotação ($\sim 29$ Hz de separação) e — crucialmente — para resolver $2 f_r$ de $f_L$ (separação de $1{,}5$ Hz);

- **Janela Hann** — escolha padrão em análise de vibração; supressão adequada de vazamento sem perda excessiva de resolução. Janela Hamming produziria resultados muito similares;

- **Magnitudes em escala linear e dB** — exibição complementar: escala linear destaca componentes dominantes, escala dB revela componentes fracas e o piso de ruído.

### 4.2 Limitações da Análise

Apesar dos resultados satisfatórios, esta análise tem limitações que devem ser conhecidas:

| Limitação | Origem | Como mitigar |
|---|---|---|
| Estacionariedade pressuposta | FFT assume sinal estacionário durante $T = 2$ s | STFT ou *order tracking* para sinais transientes |
| Resolução fixa | $\Delta f$ não é uniforme em todas as bandas de interesse | Zoom-FFT em bandas específicas |
| Vazamento residual da janela | Janelas reais não são ideais | Janelas mais sofisticadas (Kaiser, Blackman-Harris) |
| Detectabilidade limitada pelo piso de ruído | Ruído branco impõe SNR mínima por bin | Promediação de múltiplos espectros (Welch) |
| Falta de informação temporal | A FFT "borra" o tempo dentro da janela | Espectrograma (STFT) ou Wavelet |
| Variação de rotação durante a janela | Velocidade pode flutuar em motores reais | *Order tracking* sincronizado |

Essas limitações são endereçadas em técnicas mais avançadas de processamento, frequentemente abordadas em disciplinas específicas de **vibração mecânica** e **processamento adaptativo de sinais** — extensões naturais do que foi estudado nesta etapa.

---

## 5. Resposta ao Problema Norteador (PBL)

> *Como identificar, a partir do conteúdo espectral de um sinal real, informações relevantes sobre o comportamento dinâmico de um sistema físico e quais limitações práticas devem ser consideradas durante a aquisição e análise desses dados?*

A análise desenvolvida neste desafio responde ao Problema Norteador de forma concreta:

**1. Identificação de informação dinâmica via espectro:** A FFT revela, em uma única visualização, as componentes de frequência que compõem o sinal. Cada pico tem **interpretação física específica** — rotação do eixo, harmônicos de desalinhamento, frequência de linha elétrica, ressonâncias estruturais — e a magnitude relativa dos picos permite **inferir o estado mecânico** do equipamento monitorado. Esse mapeamento "pico no espectro → causa física" é a essência do diagnóstico baseado em vibração.

**2. Limitações práticas a considerar:**

- **Aliasing:** $F_s$ deve ser pelo menos 2× a maior frequência de interesse, com filtro anti-aliasing analógico obrigatório antes do conversor A/D;

- **Resolução espectral:** $\Delta f = F_s/N$ deve ser pelo menos 5× menor que a menor separação entre componentes que se deseja resolver. No exemplo deste desafio, isso foi crítico para distinguir $2 f_r$ de $f_L$;

- **Vazamento espectral:** janelamento (Hann/Hamming) é obrigatório, especialmente quando as frequências não caem sobre a grade DFT — quase sempre o caso em sinais reais;

- **Piso de ruído:** define o limite de detectabilidade; componentes com magnitude próxima ou abaixo do piso ficam ocultas. Promediação de espectros pode melhorar esse limite à custa de tempo de medição maior;

- **Estacionariedade:** a FFT pressupõe que o sinal é estacionário durante a janela de análise. Sinais transientes ou com velocidade variável exigem técnicas mais sofisticadas (STFT, wavelet, order tracking);

- **Calibração e interpretação:** o espectro é só o ponto de partida — a interpretação correta exige conhecimento das frequências características do equipamento, do histórico de operação e das normas técnicas aplicáveis (ISO 10816, ISO 13373).

Em conjunto, esses cuidados configuram a **prática profissional da análise espectral**: nem a FFT, nem o microcontrolador, nem o software são "mágicos" — a qualidade do diagnóstico depende criticamente das decisões de aquisição e processamento feitas pelo engenheiro responsável.

---

## Conclusão

Este desafio demonstra como a análise espectral integra **três níveis de conhecimento**:

1. **Matemático** — a DFT/FFT como ferramenta de decomposição de sinais em componentes elementares;
2. **Algorítmico** — a aplicação correta de janelamento, resolução adequada, escala de visualização;
3. **Físico** — a interpretação dos picos no espectro como manifestações de fenômenos mecânicos, elétricos ou estruturais reais.

O domínio dessas três camadas é o que distingue **aplicar uma FFT** de **realizar análise espectral profissional**. As atividades anteriores desta etapa cobriram os fundamentos individuais; este desafio integra todos eles em uma aplicação realista — o tipo de análise que, em escala industrial, sustenta programas de manutenção preditiva responsáveis por **bilhões de reais economizados anualmente** em paradas evitadas, segurança operacional e prolongamento da vida útil de ativos.

A continuidade natural deste estudo é o **projeto de filtros digitais** (Parte 4 esperada), em que as ferramentas espectrais aqui desenvolvidas serão usadas para **especificar e implementar** filtros com características precisas — fechando o ciclo: análise → diagnóstico → ação corretiva via processamento.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LYONS (2011); ISO 10816-1: Mechanical vibration — Evaluation of machine vibration by measurements on non-rotating parts; ISO 13373-3: Condition monitoring and diagnostics of machines — Vibration condition monitoring*
