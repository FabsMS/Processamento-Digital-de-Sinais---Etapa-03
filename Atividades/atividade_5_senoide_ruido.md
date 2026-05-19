# Atividade 5 – Identificação Espectral de Senoide em Ruído

**Disciplina:** Processamento Digital de Sinais  
**Parte 3:** Análise no Domínio da Frequência

---

## Enunciado

Considere um sinal composto por uma senoide e ruído aditivo. Gere o sinal, calcule sua FFT e analise a dificuldade de identificar a frequência principal na presença do ruído. Discuta como a análise espectral pode auxiliar na separação entre componente útil e perturbações.

---

## 1. Cenário Modelado

Considere um sinal de sensor cujo componente útil é uma senoide imersa em ruído branco gaussiano:

$$x[n] = A\, \cos(2\pi f_0\, n) + \sigma\, r[n]$$

com $A = 1$, $f_0 = 0{,}07$, $\sigma = 1{,}0$ e $N = 512$ amostras. O ruído $r[n]$ é gerado com distribuição $\mathcal{N}(0, 1)$ e variância unitária.

A **relação sinal-ruído** (SNR) em decibéis é:

$$\text{SNR} = 10 \log_{10} \frac{P_s}{P_r} = 10 \log_{10} \frac{A^2/2}{\sigma^2} = 10 \log_{10} \frac{0{,}5}{1{,}0} = -3{,}0 \;\text{dB}$$

Trata-se, portanto, de um **cenário desfavorável**: a potência do ruído é o **dobro** da potência da senoide. No domínio do tempo, o sinal útil estará praticamente oculto pelo ruído.

---

## 2. Implementação

O script [`atividade_5.m`](../Simulacoes/Octave/atividade_5.m) gera o sinal e calcula seu espectro:

```matlab
N      = 512;
f0     = 0.07;
A      = 1.0;
sigma  = 1.0;
n      = 0:N-1;

randn('state', 42);                       % reprodutibilidade
s = A * cos(2*pi*f0*n);                   % componente util
r = sigma * randn(1, N);                  % ruido branco
x = s + r;                                % sinal medido

% FFT com janela Hann
w  = 0.5 * (1 - cos(2*pi*n/(N-1)));
X  = abs(fft(x .* w)) / N;
```

---

## 3. Resultados

### 3.1 Visualização

![Senoide em ruído — tempo e espectro](../Resultados/sim5_atividade5_senoide_ruido.png)

A figura apresenta três painéis:

1. **Painel superior** — sinal medido $x[n]$ no tempo. **A senoide útil é praticamente irreconhecível** entre as flutuações aleatórias do ruído. A olho nu, é difícil afirmar com certeza que existe uma componente periódica subjacente — quanto mais identificar sua frequência.

2. **Painel central** — espectro de magnitude. **Um pico claramente destacado aparece em $f \approx 0{,}07$**, exatamente a frequência da senoide útil. As demais frequências apresentam magnitude flutuante mas comparativamente muito menor — esse é o **piso de ruído**.

3. **Painel inferior** — espectro em decibéis. Confirma quantitativamente: o pico está cerca de **15–20 dB acima do piso de ruído**, configurando uma detecção espectral inequívoca apesar da SNR no tempo ser desfavorável.

### 3.2 Por Que o Pico Sobressai

A diferença de visibilidade entre o domínio do tempo e o domínio da frequência tem explicação quantitativa precisa.

**No tempo**, a senoide tem amplitude $A = 1$ e o ruído amplitude RMS $\sigma = 1$ — magnitudes comparáveis amostra a amostra. A SNR temporal é $-3$ dB.

**Na frequência**, ocorre uma **concentração da energia da senoide em apenas alguns *bins*** (aqueles próximos a $f_0$), enquanto a energia do ruído branco se distribui **uniformemente entre todos os $N/2$ *bins* informativos**. Esse processo gera um **ganho de processamento** aproximadamente igual a:

$$G_p \approx 10 \log_{10}\left(\frac{N}{2}\right) = 10 \log_{10}(256) \approx 24 \;\text{dB}$$

Assim, mesmo com SNR no tempo de $-3$ dB, a SNR efetiva no *bin* do pico é da ordem de $-3 + 24 \approx 21$ dB — confortavelmente detectável.

---

## 4. Análise: Separação Espectral de Componente Útil e Ruído

### 4.1 Por que a análise espectral funciona

O ruído branco tem espectro **estatisticamente plano** — sua energia se espalha uniformemente por toda a banda de Nyquist. Em contraste, a senoide tem espectro **fortemente concentrado** em sua frequência fundamental. Esta diferença estrutural é exatamente o que a FFT explora.

A análise espectral funciona como um **amplificador de sinal/ruído** no sentido de que:

$$\frac{\text{Energia da senoide no bin } k_0}{\text{Energia média do ruído por bin}} \;\gg\; \frac{P_s}{P_r}$$

Esta é a base teórica de toda a **detecção radar**, **espectroscopia astronômica**, **sondagem sísmica** e **análise de vibração**: sinais imersos em ruído denso podem ser detectados por análise espectral mesmo quando são imperceptíveis no domínio do tempo.

### 4.2 Limite teórico

Há um limite, naturalmente. A teoria da detecção mostra que o pico se torna **estatisticamente indistinguível do ruído** quando a SNR temporal cai abaixo de aproximadamente:

$$\text{SNR}_{\text{lim}} \approx -10 \log_{10}\left(\frac{N}{2}\right) \;\text{dB}$$

Para $N = 512$, isso significa $\text{SNR}_{\text{lim}} \approx -24$ dB. Abaixo desse limite, técnicas mais sofisticadas (média de espectros, *matched filter*, processamento coerente, *lock-in amplifier*) são necessárias — todas, em última instância, baseadas em concentrar energia em frequências conhecidas e diluir o ruído.

### 4.3 Aplicações práticas dessa propriedade

Esta capacidade da análise espectral é a base de inúmeras aplicações:

- **Detecção de vibração de baixa amplitude** em motores com alto ruído ambiente — defeitos incipientes em rolamentos podem ser identificados em estágio inicial pela análise espectral;
- **Recepção de sinais de rádio fracos** — receptores SDR (*Software-Defined Radio*) usam FFTs longas para extrair canais de comunicação de baixíssima potência;
- **Análise de tom em áudio** — afinadores digitais identificam a frequência fundamental de notas musicais mesmo em ambientes ruidosos;
- **Monitoramento de qualidade de energia** — harmônicos de baixa amplitude (3ª, 5ª, 7ª) são detectáveis no espectro mesmo quando a forma de onda no tempo parece "limpa".

### 4.4 O papel do janelamento

Para esta atividade, foi aplicada uma **janela de Hann** antes da FFT (vide Atividade 4). Isso é importante porque:

- O sinal não tem frequência alinhada com a grade DFT (vazamento existiria);
- Sem janela, lóbulos laterais da senoide poderiam ser confundidos com picos de ruído ou ocultar componentes reais próximas;
- A janela reduz o vazamento, permitindo que o piso de ruído fique mais "limpo" — facilita a distinção entre energia da senoide e do ruído.

Em aplicações práticas de análise espectral em sinais ruidosos, **o janelamento é tão essencial quanto a própria FFT**.

---

## 5. Estratégias Adicionais para Melhorar a Detecção

Quando o piso de ruído ainda atrapalha, técnicas complementares podem ser aplicadas:

| Técnica | Princípio | Ganho típico |
|---|---|:---:|
| Aumentar $N$ | Mais *bins*, ruído mais diluído por *bin* | $\sim 3$ dB por dobramento |
| Média de espectros (Welch, Bartlett) | Promediação reduz variância do ruído | $\sim 3$ dB por dobramento de segmentos |
| *Zero-padding* | Interpola o espectro, não melhora SNR mas facilita visualização | — |
| Filtragem passa-banda prévia | Remove ruído fora da banda do sinal | Variável |
| *Matched filter* | Maximiza SNR para sinal conhecido | Próximo do limite teórico |

Estas técnicas serão abordadas em maior profundidade nas próximas etapas do estudo, particularmente em conexão com projeto de filtros (Parte 4).

---

## Síntese

| Aspecto | Valor / Observação |
|---|---|
| Sinal útil | Senoide $\cos(2\pi \cdot 0{,}07\, n)$, amplitude $A = 1$ |
| Ruído | Branco gaussiano, $\sigma = 1$ |
| SNR no tempo | $-3{,}0$ dB (ruído domina) |
| Visibilidade da senoide no tempo | Praticamente nula |
| Visibilidade da senoide na FFT | Pico nítido em $f_0 = 0{,}07$, $\sim 15$–$20$ dB acima do piso |
| Ganho de processamento espectral | $\sim 24$ dB ($N = 512$) |
| Conclusão | A análise espectral viabiliza detecções impossíveis no tempo |

A análise espectral é, antes de tudo, uma ferramenta de **organização da informação contida no sinal**: ela separa o que ocupa frequências definidas (componentes determinísticas) do que se espalha de forma estatisticamente uniforme (ruído branco). Mesmo em situações em que a inspeção visual no tempo seria infrutífera, a FFT permite detecção, identificação e quantificação de componentes presentes — sendo este, na prática, **um dos motivos centrais pelos quais a análise espectral é a base operacional do PDS em instrumentação e diagnóstico**.

---

*Referências: OPPENHEIM & SCHAFER (2010); PROAKIS & MANOLAKIS (2007); LYONS (2011)*
