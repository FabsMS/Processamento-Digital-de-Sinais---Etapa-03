# Atividade 3 – Aliasing por Subamostragem

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Considere um sinal senoidal com frequência elevada e reduza a taxa de amostragem utilizada em sua geração. Compare os espectros obtidos antes e depois da redução da taxa de amostragem. Explique o fenômeno de aliasing observado.

---

## 1. Cenário Modelado

Considere uma senoide analógica de frequência $f_0 = 70$ Hz, amostrada de duas formas distintas:

| Caso | $F_s$ (Hz) | $F_s/2$ (Nyquist) | Atende Nyquist? |
|:---:|:---:|:---:|:---:|
| Caso A | $400$ Hz | $200$ Hz | $70 < 200$ ✓ |
| Caso B | $100$ Hz | $50$ Hz | $70 > 50$ ✗ |

O **Caso A** representa uma amostragem adequada — a frequência de amostragem é mais de 5× maior que a frequência do sinal, com margem confortável.

O **Caso B** viola a condição de Nyquist-Shannon: $F_s < 2 f_0$, ou seja, $100 < 140$. Esperamos observar **aliasing** — o sinal de 70 Hz será rebatido para uma frequência aparente em $[0, F_s/2] = [0, 50]$ Hz.

---

## 2. Cálculo Teórico da Frequência Aparente

Pela equação de rebatimento (Resumo Teórico, Seção 6.2):

$$f_{\text{ap}} = \big|\, f_0 - k F_s\,\big|, \quad \text{escolhendo } k \in \mathbb{Z} \text{ para que } f_{\text{ap}} \in [0,\, F_s/2]$$

No **Caso B** ($f_0 = 70$ Hz, $F_s = 100$ Hz):

$$f_{\text{ap}} = |70 - 1 \cdot 100| = 30 \;\text{Hz}$$

Ou seja, a senoide de **70 Hz amostrada a 100 Hz é matematicamente indistinguível** de uma senoide de 30 Hz amostrada à mesma taxa — ambas produzem exatamente a mesma sequência discreta. Esse é o aliasing.

---

## 3. Implementação

O script [`atividade_3.m`](../Simulacoes/Octave/atividade_3.m) gera os dois sinais a partir da senoide analógica subjacente:

```matlab
f0 = 70;                        % frequencia do sinal (Hz)

% Caso A - amostragem adequada
Fs_A = 400;
t_A  = 0 : 1/Fs_A : 0.5;
x_A  = cos(2*pi*f0*t_A);

% Caso B - subamostragem (aliasing)
Fs_B = 100;
t_B  = 0 : 1/Fs_B : 0.5;
x_B  = cos(2*pi*f0*t_B);
```

Para cada caso, a FFT é calculada e o eixo espectral é construído como $f_k = k F_s / N$, em Hz.

---

## 4. Resultados

### 4.1 Caso A — Amostragem Adequada

- **No tempo:** a senoide é claramente reconhecível, com $1/f_0 \approx 14{,}3$ ms entre máximos consecutivos;
- **Na frequência:** pico único e bem localizado em $f = 70$ Hz, dentro do intervalo $[0, F_s/2] = [0, 200]$ Hz, exatamente como o sinal original.

### 4.2 Caso B — Subamostragem

- **No tempo:** a sequência amostrada **parece** uma senoide de período mais longo — a olho nu, sugere uma frequência mais baixa;
- **Na frequência:** o pico aparece em $f = 30$ Hz, **não em 70 Hz**, confirmando o rebatimento previsto pela teoria.

### 4.3 Visualização

![Aliasing por subamostragem](../Resultados/sim3_atividade3_aliasing.png)

O painel comparativo evidencia o fenômeno: o mesmo sinal analógico, amostrado com duas taxas distintas, produz **espectros completamente diferentes**. No Caso B, o pico em 30 Hz é uma "mentira numérica" — não há energia física do sinal nessa frequência; é a frequência verdadeira (70 Hz) que aparece **disfarçada** em 30 Hz.

---

## 5. Análise: Por Que o Aliasing É Irreversível

O ponto fundamental sobre aliasing — frequentemente subestimado por iniciantes — é que ele é **matematicamente irreversível**.

### 5.1 Indistinguibilidade

Duas senoides distintas no mundo analógico:

$$x_a(t) = \cos(2\pi \cdot 70 \cdot t), \qquad x_b(t) = \cos(2\pi \cdot 30 \cdot t)$$

quando amostradas a $F_s = 100$ Hz, produzem **sequências discretas idênticas**:

$$x_a[n] = \cos(2\pi \cdot 70 \cdot n/100) = \cos(2\pi \cdot 0{,}7 \cdot n)$$
$$x_b[n] = \cos(2\pi \cdot 30 \cdot n/100) = \cos(2\pi \cdot 0{,}3 \cdot n)$$

E pela periodicidade do cosseno e por $0{,}7 = 1 - 0{,}3$:

$$\cos(2\pi \cdot 0{,}7\, n) = \cos(2\pi \cdot 0{,}3\, n - 2\pi n) = \cos(-2\pi \cdot 0{,}3\, n + 2\pi n) = \cos(2\pi \cdot 0{,}3\, n)$$

ou seja, $x_a[n] = x_b[n]$ **literalmente, amostra por amostra**. Não existe processamento posterior que possa "separar" as duas: a informação foi perdida no instante da amostragem.

### 5.2 Diferença em relação ao ruído

Ruído pode ser atenuado por **filtragem** (Parte 2) porque suas componentes ocupam **frequências diferentes** do sinal útil. O aliasing, ao contrário, mistura componentes de frequências distintas em uma **mesma frequência aparente** — não há filtro digital capaz de desfazer isso.

### 5.3 Consequência prática: filtro anti-aliasing analógico

Por causa dessa irreversibilidade, **todo sistema de aquisição digital de qualidade inclui um filtro analógico passa-baixa antes do conversor A/D**, com frequência de corte abaixo de $F_s/2$. Esse filtro elimina, **no mundo analógico**, qualquer componente que ultrapassaria Nyquist na amostragem. Filtros anti-aliasing são tipicamente Butterworth ou Chebyshev de ordem 4–8, projetados especificamente para a $F_s$ do sistema.

Em microcontroladores modernos com ADCs integrados, esse filtro pode ser implementado com um simples circuito RC passivo de primeira ordem para sinais lentos, ou com filtros ativos com amp-ops para aplicações mais críticas.

---

## 6. Análogos Cotidianos do Aliasing

O fenômeno aparece em situações além do PDS:

| Contexto | Manifestação do aliasing |
|---|---|
| Cinema (24 fps) | Rodas de carros "giram para trás" |
| Iluminação fluorescente em câmeras | Padrões de listras que não existem na cena |
| Imagens de tecidos finos | *Moiré* (interferência de padrões periódicos) |
| Áudio digital antigo (8 kHz) | Distorção em sinais de alta frequência |

Todos esses são casos do mesmo fenômeno matemático: amostragem temporal ou espacial insuficiente para representar a estrutura periódica do sinal observado.

---

## Síntese

| Aspecto | Caso A (correto) | Caso B (aliasing) |
|---|:---:|:---:|
| Frequência analógica $f_0$ | 70 Hz | 70 Hz |
| Frequência de amostragem $F_s$ | 400 Hz | 100 Hz |
| Frequência de Nyquist $F_s/2$ | 200 Hz | 50 Hz |
| Critério de Nyquist | ✓ Atendido | ✗ Violado |
| Pico no espectro | 70 Hz (real) | 30 Hz (rebatido) |
| Recuperação possível? | — | Não (irreversível) |

A simulação demonstra computacionalmente que o aliasing **não é um detalhe matemático** — é uma falha grave de aquisição que produz espectros com picos em frequências completamente fictícias. A única defesa é **prevenir** o aliasing antes da amostragem, por meio de filtros anti-aliasing analógicos adequados, escolhidos com base em uma estimativa da banda do sinal de interesse.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LYONS (2011)*
