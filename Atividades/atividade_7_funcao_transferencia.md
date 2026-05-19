# Atividade 7 – Função de Transferência $H(z)$ e Resposta ao Impulso

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Considere a função de transferência discreta:

$$H(z) = \frac{1}{1 - 0{,}8\, z^{-1}}$$

Determine numericamente sua resposta ao impulso e represente-a graficamente. A partir do comportamento da sequência, discuta se o sistema é estável.

---

## 1. Análise Teórica

### 1.1 Equação de Diferenças Correspondente

A função de transferência fornecida é a razão entre os polinômios do numerador e do denominador na variável $z^{-1}$:

$$H(z) = \frac{Y(z)}{X(z)} = \frac{1}{1 - 0{,}8\, z^{-1}}$$

Multiplicando em cruz:

$$Y(z)\, (1 - 0{,}8\, z^{-1}) = X(z)$$

$$Y(z) - 0{,}8\, z^{-1} Y(z) = X(z)$$

Aplicando a transformada-Z inversa termo a termo (lembrando que $z^{-1} Y(z) \leftrightarrow y[n-1]$):

$$y[n] - 0{,}8\, y[n-1] = x[n]$$

$$\boxed{\;y[n] = 0{,}8\, y[n-1] + x[n]\;}$$

Este é **exatamente o sistema estudado na Atividade 3 da Parte 2**, agora visto sob a perspectiva da Transformada-Z.

### 1.2 Pólos, Zeros e Região de Convergência

A função de transferência reescrita explicitamente:

$$H(z) = \frac{1}{1 - 0{,}8\, z^{-1}} = \frac{z}{z - 0{,}8}$$

apresenta:

- **Um zero** em $z = 0$ (origem do plano-$z$);
- **Um pólo** em $z = 0{,}8$ (sobre o eixo real positivo, **dentro do círculo unitário**).

Para que o sistema seja **causal**, a região de convergência (ROC) deve ser o **exterior** do círculo passando pelo pólo:

$$\text{ROC: } |z| > 0{,}8$$

Como $|0{,}8| < 1$, a ROC inclui o círculo unitário ($|z| = 1$) — portanto, **o sistema é simultaneamente causal e BIBO-estável** (Resumo Teórico, Seção 5.5).

### 1.3 Resposta ao Impulso (forma fechada)

Aplicando $x[n] = \delta[n]$ na equação de diferenças com condições iniciais nulas, obtém-se por iteração:

$$h[n] = (0{,}8)^n\, u[n]$$

Este resultado é facilmente verificável: a Transformada-Z de $a^n u[n]$ é $\frac{z}{z - a} = \frac{1}{1 - az^{-1}}$, fechando o ciclo.

---

## 2. Implementação Numérica

A resposta ao impulso pode ser obtida computacionalmente de **três formas equivalentes**, todas implementadas no script [`atividade_7.m`](../Simulacoes/Octave/atividade_7.m):

### 2.1 Iteração direta da equação de diferenças

```matlab
N = 30;
h = zeros(1, N);
h(1) = 1;                       % h[0]
for n = 2:N
    h(n) = 0.8 * h(n-1);        % h[n] = 0.8 * h[n-1]
end
```

### 2.2 Função `impz` (Octave/MATLAB)

```matlab
b = 1;                          % numerador
a = [1 -0.8];                   % denominador  (1 - 0.8 z^-1)
h = impz(b, a, N);              % resposta ao impulso de N amostras
```

### 2.3 Filtragem da função `filter` com $x = \delta[n]$

```matlab
b = 1;
a = [1 -0.8];
delta = [1 zeros(1, N-1)];
h = filter(b, a, delta);
```

As três abordagens **devem produzir resultados idênticos** (a menos de erros de arredondamento), e isso é verificado no script. Essa equivalência confirma a consistência entre teoria (equação de diferenças), implementação numérica e a notação compacta via $H(z)$.

---

## 3. Resultados

### 3.1 Valores Numéricos

| $n$ | $h[n]$ (iteração) | $h[n] = (0{,}8)^n$ (teoria) |
|:---:|:---:|:---:|
| 0 | 1,00000 | 1,00000 |
| 1 | 0,80000 | 0,80000 |
| 2 | 0,64000 | 0,64000 |
| 3 | 0,51200 | 0,51200 |
| 4 | 0,40960 | 0,40960 |
| 5 | 0,32768 | 0,32768 |
| 10 | 0,10737 | 0,10737 |
| 15 | 0,03518 | 0,03518 |
| 20 | 0,01153 | 0,01153 |
| 25 | 0,00378 | 0,00378 |
| 29 | 0,00155 | 0,00155 |

A coincidência é exata em todos os pontos (limitada apenas pela precisão de máquina).

### 3.2 Visualização

![Resposta ao impulso de H(z) = 1/(1 − 0,8 z⁻¹)](../Resultados/sim7_atividade7_resposta_impulso.png)

A figura apresenta três painéis:

1. **Painel superior** — $h[n]$ em escala linear (gráfico `stem`), mostrando o decaimento exponencial monotônico característico;
2. **Painel central** — $h[n]$ em escala **logarítmica** (`semilogy`); o decaimento se torna uma **linha reta**, evidenciando o caráter exponencial puro: $\log h[n] = n \log(0{,}8)$;
3. **Painel inferior** — diagrama de pólos e zeros no plano-$z$, com o pólo em $z = 0{,}8$ marcado com "×" e o zero em $z = 0$ marcado com "○", junto ao círculo unitário de referência.

---

## 4. Análise de Estabilidade

### 4.1 Pela Soma Absoluta (Critério Temporal)

Aplicando o critério clássico BIBO da Parte 2:

$$\sum_{n=-\infty}^{+\infty} |h[n]| = \sum_{n=0}^{+\infty} (0{,}8)^n$$

Trata-se de uma **série geométrica** de razão $r = 0{,}8$. Como $|r| < 1$, ela converge para:

$$\sum_{n=0}^{+\infty} (0{,}8)^n = \frac{1}{1 - 0{,}8} = 5$$

$$\therefore\;\; \sum |h[n]| = 5 < \infty \;\;\Rightarrow\;\; \boxed{\text{Sistema BIBO-estavel}\;\;\checkmark}$$

### 4.2 Pela Localização do Pólo (Critério da Transformada-Z)

O critério equivalente em termos da Transformada-Z é mais elegante e geral:

> Para um **sistema LTI causal**, o sistema é BIBO-estável **se e somente se todos os pólos de $H(z)$ estão dentro do círculo unitário** ($|p_i| < 1$).

No caso analisado, o único pólo está em $z = 0{,}8$. Como $|0{,}8| < 1$, o pólo está estritamente dentro do círculo unitário, e o sistema é **estável**.

Este critério é **muito mais prático em sistemas de ordem superior**: ao invés de calcular a série infinita $\sum |h[n]|$, basta encontrar os pólos (raízes do denominador) e verificar se todos têm módulo menor que 1.

### 4.3 Comportamento Visual e Conclusão

O painel superior do gráfico evidencia o decaimento **monotônico e rápido** de $h[n]$ — após cerca de 25 amostras, o sinal já é praticamente desprezível ($< 0{,}01$). Em qualquer realização prática, a saída do sistema para uma entrada limitada permanecerá limitada, exatamente o que define estabilidade BIBO.

A **constante de tempo discreta** do sistema é:

$$\tau = -\frac{1}{\ln 0{,}8} \approx 4{,}48 \;\text{amostras}$$

ou seja, o transitório se extingue (95% de decaimento) em aproximadamente $3\tau \approx 13$ amostras.

---

## 5. Interpretação Física

O sistema $H(z) = \frac{1}{1 - 0{,}8\, z^{-1}}$ é um **filtro IIR passa-baixa de primeira ordem** — um dos mais simples e mais usados em PDS embarcado. Suas características são:

| Propriedade | Valor / Observação |
|---|---|
| Tipo | IIR (recursivo) de 1ª ordem |
| Pólo | $z = 0{,}8$ (real positivo) |
| Zero | $z = 0$ (origem) |
| Causal | ✓ |
| BIBO-estável | ✓ |
| Ganho DC | $H(z = 1) = \dfrac{1}{1 - 0{,}8} = 5$ |
| Constante de tempo | $\tau \approx 4{,}5$ amostras |
| Custo computacional | 1 multiplicação + 1 soma + 1 memória por amostra |

### 5.1 Aplicações Práticas

Este tipo de filtro tem inúmeras aplicações em PDS:

- **Suavização exponencial** — em sensores de temperatura, pressão, vibração de baixa frequência;
- **Estimadores de média móvel ponderada** — em telemetria onde se deseja resposta rápida combinada com baixa variância;
- **Filtros DC-blocker** — uma variante simples para remover componente DC (basta inverter o sinal do pólo);
- **Pre-processamento em microcontroladores** — antes de etapas mais sofisticadas de processamento.

A simplicidade extrema (uma multiplicação e uma soma por amostra, mais uma única posição de memória) o torna **a primeira escolha em qualquer sistema embarcado com recursos limitados**. Filtros mais sofisticados (Butterworth, Chebyshev, FIR projetados) só são justificáveis quando os requisitos espectrais excedem o que esse filtro consegue oferecer.

### 5.2 Resposta em Frequência

Embora a atividade não solicite explicitamente, vale notar que a resposta em frequência $H(e^{j\omega}) = H(z)\big|_{z = e^{j\omega}}$ tem magnitude:

$$|H(e^{j\omega})| = \frac{1}{\sqrt{1 - 1{,}6\cos\omega + 0{,}64}}$$

com valor máximo $|H(1)| = 5$ em $\omega = 0$ (DC) e mínimo $|H(-1)| = 1/1{,}8 \approx 0{,}56$ em $\omega = \pi$ (Nyquist). A relação max/min indica uma atenuação de cerca de **19 dB** na metade da banda — consistente com um filtro passa-baixa suave de 1ª ordem.

---

## 6. Conexão Tempo-Frequência

Esta atividade encerra com uma observação importante: **a Transformada-Z unifica os conceitos das Partes 2 e 3** desta forma:

- **Parte 2 (tempo):** estabilidade verificada por $\sum |h[n]| < \infty$, iteração de equação de diferenças;
- **Parte 3 (frequência/Z):** estabilidade verificada pela localização dos pólos no plano-$z$;
- **Parte 4 (futura):** projeto de filtros por colocação estratégica de pólos e zeros, leitura direta da resposta em frequência.

A Transformada-Z é, neste sentido, a **linguagem natural do projeto de filtros digitais** — um tópico que será desenvolvido sistematicamente na próxima etapa do estudo dirigido.

---

## Síntese

| Aspecto | Resultado |
|---|---|
| Sistema | $H(z) = 1 / (1 - 0{,}8 z^{-1})$ |
| Equação de diferenças | $y[n] = 0{,}8\, y[n-1] + x[n]$ |
| Resposta ao impulso | $h[n] = (0{,}8)^n\, u[n]$ |
| Pólo | $z = 0{,}8$ (dentro do círculo unitário) |
| Zero | $z = 0$ |
| Causal | ✓ |
| BIBO-estável | ✓ ($\sum\|h\| = 5$; $|p| < 1$) |
| Verificação computacional | Iteração, `impz`, `filter` — todos coincidem |

A análise via Transformada-Z confirma os resultados obtidos por critérios temporais na Parte 2, mas oferece uma **vantagem conceitual e computacional decisiva**: para sistemas de ordem qualquer, a estabilidade pode ser verificada **simplesmente examinando os pólos**, sem necessidade de calcular a série infinita $\sum |h[n]|$. Esta é uma das razões pelas quais a Transformada-Z é a ferramenta padrão em análise e projeto de sistemas digitais.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LATHI (1998); LYONS (2011)*
