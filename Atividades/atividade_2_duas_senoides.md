# Atividade 2 – Soma de Duas Senoides e Separação Espectral

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Gere duas senoides de frequências distintas e some os sinais obtidos. Em seguida, calcule a FFT do sinal resultante e verifique se o espectro permite distinguir corretamente as duas componentes em frequência. Discuta a relação entre o domínio do tempo e o domínio da frequência.

---

## 1. Definição do Sinal Composto

Foram escolhidas duas frequências normalizadas suficientemente afastadas para que a separação espectral seja inequívoca:

$$x[n] = \cos(2\pi f_1\, n) + \cos(2\pi f_2\, n)$$

com $f_1 = 0{,}05$, $f_2 = 0{,}20$ e $N = 256$ amostras. As amplitudes foram mantidas unitárias para facilitar a comparação direta entre os picos espectrais.

Em termos de frequência digital:

$$\omega_1 = 2\pi \cdot 0{,}05 = 0{,}1\pi \;\text{rad/amostra}, \qquad \omega_2 = 2\pi \cdot 0{,}20 = 0{,}4\pi \;\text{rad/amostra}$$

---

## 2. Implementação

O script [`atividade_2.m`](../Simulacoes/Octave/atividade_2.m) executa o experimento. Estrutura essencial:

```matlab
N  = 256;
f1 = 0.05;
f2 = 0.20;
n  = 0:N-1;

x  = cos(2*pi*f1*n) + cos(2*pi*f2*n);

X      = fft(x);
mag    = abs(X) / N;
f_norm = (0:N-1) / N;
```

---

## 3. Resultados

### 3.1 Domínio do Tempo

O sinal composto $x[n]$ apresenta um padrão **quasi-periódico** complexo, resultado da soma de duas senoides de frequências distintas. A olho nu, é praticamente **impossível distinguir** as duas componentes — vê-se apenas uma onda modulada cuja "envoltória" varia ao longo do tempo. Esse é precisamente o tipo de situação em que a análise no domínio do tempo é insuficiente.

### 3.2 Domínio da Frequência

O espectro de magnitude exibe **quatro picos**, simetricamente dispostos:

| Pico | Frequência normalizada | Magnitude esperada | Interpretação |
|:---:|:---:|:---:|---|
| 1 | $f = 0{,}05$ | $0{,}5$ | Componente 1 (positiva) |
| 2 | $f = 0{,}20$ | $0{,}5$ | Componente 2 (positiva) |
| 3 | $f = 0{,}80$ | $0{,}5$ | Componente 2 (refletida, $1 - f_2$) |
| 4 | $f = 0{,}95$ | $0{,}5$ | Componente 1 (refletida, $1 - f_1$) |

Apenas os dois primeiros picos contêm informação independente (sinal real ⇒ simetria conjugada).

### 3.3 Visualização

![Soma de duas senoides — tempo e espectro](../Resultados/sim2_atividade2_duas_senoides.png)

A figura mostra três painéis:

1. **Painel superior** — sinal no tempo, com a aparência complexa típica da soma de duas senoides;
2. **Painel central** — espectro completo $0 \leq f < 1$ com os quatro picos da simetria conjugada;
3. **Painel inferior** — espectro $0 \leq f \leq 0{,}5$ (apenas a metade informativa), com os dois picos físicos claramente identificados em $f_1 = 0{,}05$ e $f_2 = 0{,}20$.

---

## 4. Análise: Relação Tempo–Frequência

A comparação entre os dois domínios é o ponto-chave desta atividade. Cada representação tem vantagens complementares.

### 4.1 No domínio do tempo

A soma de senoides aparece como uma **única forma de onda complexa**. O comportamento amostra a amostra é claramente periódico (o período do sinal composto é o mínimo múltiplo comum dos períodos individuais, se as frequências forem racionais), mas a estrutura interna — quais frequências o compõem — está **codificada de forma implícita** na sequência. Para sinais com três ou mais componentes, a visualização temporal rapidamente se torna ininteligível.

### 4.2 No domínio da frequência

A FFT **decompõe** o sinal em suas componentes elementares: cada pico corresponde, isolado e identificado, a uma das senoides originais. Esta é a essência do **princípio da decomposição espectral**: qualquer sinal pode ser escrito como soma de exponenciais complexas, e a DTFT/DFT extrai os "ingredientes" dessa receita.

### 4.3 Dualidade matemática

A relação formal entre os dois domínios é a **linearidade da DFT**:

$$\mathcal{F}\{\cos(2\pi f_1 n) + \cos(2\pi f_2 n)\} = \mathcal{F}\{\cos(2\pi f_1 n)\} + \mathcal{F}\{\cos(2\pi f_2 n)\}$$

ou seja, o espectro da soma é a **soma dos espectros**. Como cada $\cos$ contribui com dois picos (em $\pm f_i$), o resultado total tem quatro picos — exatamente o que se observa.

### 4.4 Resolução requerida para separar os picos

Para distinguir $f_1$ e $f_2$ no espectro DFT, é necessário que a **resolução espectral** $\Delta f = 1/N$ (em frequência normalizada) seja menor que a diferença $|f_2 - f_1|$:

$$\Delta f = \frac{1}{N} = \frac{1}{256} \approx 0{,}0039 \ll |f_2 - f_1| = 0{,}15 \;\;\checkmark$$

A resolução é cerca de **38 vezes melhor** que a separação entre as frequências — separação cômoda. Esse aspecto é abordado em profundidade na Atividade 8.

---

## 5. Significado Prático

A capacidade de identificar componentes individuais a partir de um sinal composto é a **base operacional de diversas aplicações**:

- **Análise de vibração:** um espectro com picos em $f_r$, $2f_r$, $3f_r$ revela harmônicos de rotação;
- **Reconhecimento de notas musicais:** acordes (várias notas simultâneas) tornam-se distinguíveis no espectro;
- **Diagnóstico de qualidade da energia:** identificação de harmônicos de 60 Hz (120, 180, 300 Hz...) em correntes elétricas;
- **Telecomunicações:** demodulação multicanal em sistemas OFDM.

Em todos esses casos, **o domínio do tempo seria insuficiente** para extrair a informação relevante — a análise espectral é, mais que um recurso adicional, frequentemente o **único caminho prático** para o diagnóstico.

---

## Síntese

| Aspecto | Resultado |
|---|---|
| Sinais componentes | $\cos(2\pi \cdot 0{,}05\, n)$ e $\cos(2\pi \cdot 0{,}20\, n)$ |
| Comprimento | $N = 256$ |
| Visualização no tempo | Impossível distinguir as duas componentes |
| Visualização na frequência | Dois picos nítidos em $f_1 = 0{,}05$ e $f_2 = 0{,}20$ |
| Resolução espectral | $\Delta f = 1/256 \approx 0{,}0039$ — suficiente |
| Conclusão | A FFT é a ferramenta natural para análise composicional de sinais |

A análise espectral revela a estrutura interna de um sinal que, no domínio do tempo, aparece como uma forma de onda complexa e pouco informativa. Esta é a razão pela qual a análise no domínio da frequência ocupa posição central no PDS.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LYONS (2011)*
