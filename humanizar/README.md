# Humanizar

Versão em português do [Humanizer](https://github.com/blader/humanizer), de blader.

A skill reescreve texto com cara de IA para que ele pareça escrito por uma pessoa, sem mudar o que ele diz. Como é só Markdown, funciona com qualquer agente que suporte skills. Esta versão traz exemplos e listas de palavras em português, e mantém as listas em inglês para quando o texto estiver em inglês.

## Instalação

Neste repositório, a pasta `humanizar/` já está ligada por link à pasta de skills do Claude Code (`~/.claude/skills/humanizar`). A skill atende por `/humanizar`.

Para instalar em outra máquina sem este repositório, copie a pasta `humanizar/` (ou só o `SKILL.md`) para a pasta de skills do agente e recarregue as skills.

A versão original em inglês continua disponível pelo Skills CLI:

```bash
npx skills add blader/humanizer --global
```

## Uso

Chame a skill diretamente:

```
/humanizar

[cole o seu texto aqui]
```

Ou peça em linguagem comum:

```
Humaniza esse texto: [seu texto]
```

Para reescrever um arquivo, passe o caminho dele:

```
Humaniza a prosa de docs/post-de-lancamento.md
```

### Acompanhar a sua voz

Se você quer que a reescrita soe mais como você, inclua uma amostra:

```
/humanizar

Aqui vai uma amostra da minha escrita, para acompanhar a voz:
[cole 2 ou 3 parágrafos escritos por você]

Agora humaniza este texto:
[cole o texto de IA]
```

A skill segue o ritmo, a escolha de palavras, a pontuação e as manias deliberadas da amostra, inclusive os travessões, se você os usa.

## Como funciona

Um modelo de linguagem escreve o que tem mais chance de vir a seguir, então por padrão faz a escolha que serve para a maior variedade de leitores e assuntos. Uma pessoa escreve para um leitor e um assunto. Toda marca que a skill procura é uma forma dessa escolha padrão: uma frase que sinaliza importância em vez de acrescentar um fato, ritmo ou formatação aplicados por regra, um fato comum vestido de decisivo, ou texto que sobrou do chat.

> "LLMs use statistical algorithms to guess what should come next. The result tends toward the most statistically likely result that applies to the widest variety of cases."
> Wikipédia, ["Signs of AI writing"](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing)

(Em resumo: os LLMs usam estatística para adivinhar o que vem a seguir, e o resultado tende ao mais provável, que serve para o maior número de casos.)

A skill marca toda marca que encontra, das mais fortes para as mais fracas. Faz um rascunho da reescrita sem tratar a estrutura original como fixa, confere o rascunho contra os padrões e as afirmações originais e então escreve a versão final. Ela não inventa nada. Um nome, número, data, citação, referência ou outro detalhe factual precisa vir da fonte ou de quem escreve, e se uma frase precisa de um detalhe que falta, a skill pergunta em vez de inventar.

Quando você cola um texto, a skill mostra o trabalho: a primeira reescrita, uma crítica curta do que ainda soa artificial e a versão final. Aponte para um arquivo e ela muda só a prosa, sem mexer em código, dados, frontmatter e destinos de links. Textos pessoais mantêm as opiniões e as manias de quem escreve. Prosa técnica e de referência fica neutra e simples.

## Os 25 padrões

Os padrões estão numerados por força e frequência. Os cinco primeiros justificam uma edição já na primeira ocorrência. Os marcados como *fraco sozinho* só contam quando várias marcas dividem o mesmo trecho, porque um escritor cuidadoso pode usar qualquer um deles de propósito.

### A. Encenar em vez de afirmar

| # | Padrão | Antes | Depois |
|---|--------|-------|--------|
| 1 | **Não é X, é Y** | "Não é só X, é Y", "Isso não significa X. Significa Y." | Diga o ponto diretamente |
| 2 | **Frases de efeito no fim e fragmentos dramáticos** | "Esse é o verdadeiro ganho." depois de cada seção; "Sem gosto prévio. Sem nostalgia." | Corte a frase de efeito que repete; junte os fragmentos numa afirmação específica |
| 3 | **Ditados que soam profundos** | "No fundo, o que importa é...", "A simetria é a linguagem da confiança" | Troque o ditado pela afirmação específica |
| 4 | **Preparação encenada antes do ponto** | "Vamos mergulhar", "Sinceramente? Depende..." | Tire a preparação e diga o ponto |
| 5 | **Discutir com ninguém** | "Isso não é principalmente sobre...", "Uma abordagem tentadora seria..." | Tire a objeção que ninguém levantou ou a opção falsa; mantenha a afirmação real |

### B. Ritmo por regra

| # | Padrão | Antes | Depois |
|---|--------|-------|--------|
| 6 | **Trios forçados** | "inovação, inspiração e insights"; três exemplos mais uma lição | Use o número de itens que o sentido pede |
| 7 | **Frases que começam sempre igual** | "Ela reparou... Ela reparou... Ela guardou..." | Junte as frases ou mude o sujeito |
| 8 | **Travessão como conector universal** (*fraco sozinho*) | "as instituições — não as pessoas — mesmo assim continua —" | Use ponto, vírgula, dois-pontos ou parênteses; acompanhe uma amostra que use travessões |
| 9 | **Ressalvas empilhadas** (*fraco sozinho*) | "poderia potencialmente, talvez, se argumentar" | Mantenha só as ressalvas que a fonte sustenta |
| 10 | **Pares com hífen e jargão composto em todo lugar** (*fraco sozinho*) | "the team is cross-functional", "a metodologia é orientada a dados" | Mantenha só os hífens que a gramática pede; troque o jargão por palavras comuns |
| 11 | **Voz passiva e sujeito sumido** (*fraco sozinho*) | "Nenhum arquivo de configuração necessário" | Diga quem age quando isso ajudar |

### C. Inflação e autoridade emprestada

| # | Padrão | Antes | Depois |
|---|--------|-------|--------|
| 12 | **Palavras gastas de IA** | "mergulhar... testemunho... cenário... evidenciando" | Use palavras simples; a lista do SKILL.md é a única lista de vocabulário |
| 13 | **Importância inflada** | "marcando um momento decisivo", "Apesar dos desafios... segue prosperando", "O futuro é promissor" | Mantenha o fato e tire a importância; termine no último fato concreto |
| 14 | **Ligação ou associação vaga** | "associado à liderança de", "em conexão com" | Diga a relação que a fonte informa |
| 15 | **Gerúndios de enfeite** | "simbolizando... refletindo... evidenciando..." | Mantenha só o que a fonte sustenta |
| 16 | **Linguagem de vendas** | "aninhada na deslumbrante região" | Diga o que a coisa é |
| 17 | **Autoridade emprestada** | "Especialistas acreditam...", "citada no NYT, BBC, FT e The Hindu" | Cite uma fonte real e o que ela disse, ou tire a afirmação ou a lista |
| 18 | **Fugir do "é", do "são" e do "tem"** | "serve como... conta com... ostenta" | "é... tem" |

### D. Formatação por regra

| # | Padrão | Antes | Depois |
|---|--------|-------|--------|
| 19 | **Negrito de enfeite** | "**OKRs**, **KPIs**"; "**Desempenho:** o desempenho melhorou" | Tire o negrito; transforme a lista com rótulos em texto corrido |
| 20 | **Títulos decorados** | "Negociações Estratégicas E Parcerias", "🚀 Fase de Lançamento:" | Maiúscula só no começo; tire emojis e setas |
| 21 | **Aspas curvas** (*fraco sozinho*) | `disse “o projeto”` | `disse "o projeto"` |

### E. Sobras do chat e do rascunho

| # | Padrão | Antes | Depois |
|---|--------|-------|--------|
| 22 | **Resíduos de chatbot** | "Ótima pergunta! ... Espero ter ajudado!" | Tire a embalagem e mantenha o conteúdo |
| 23 | **Avisos de limite de conhecimento e palpites** | "Embora os detalhes sejam limitados nas fontes disponíveis, parece que..." | Diga o que a fonte mostra, ou tire a frase |
| 24 | **Título repetido na primeira frase** | "## Desempenho" + "Velocidade importa." | Deixe o título fazer o trabalho |
| 25 | **Escrever sobre a versão anterior** | "Esta função foi adicionada para substituir..." | Descreva o que ela faz agora |

## Exemplo completo

Quem escreveu mandou estas anotações junto com o rascunho, então a reescrita pode usá-las: a viagem foi em outubro passado, o hotel ficava em Alfama, o pastel de nata foi numa casinha na Graça, o passeio de bonde levou uns quarenta minutos. Sem anotações assim, a skill pergunta em vez de inventar.

**Antes (com cara de IA):**
> Passei recentemente cinco dias inesquecíveis em Lisboa e, olha, preciso dizer — essa cidade roubou completamente meu coração. Desde o momento em que cheguei, soube que estava num lugar verdadeiramente especial.
>
> Aninhada às margens do rio Tejo, Lisboa se apresenta como um testemunho vibrante do espírito duradouro de Portugal, onde uma história rica e uma energia moderna se entrelaçam a cada esquina. Sim, as famosas ladeiras são desafiadoras — minhas pernas que o digam! — mas cada subida recompensa você com vistas panorâmicas de tirar o fôlego, que fazem tudo valer a pena.
>
> Nenhuma viagem estaria completa sem andar no icônico bonde 28, serpenteando pelos bairros mais históricos da cidade. E a comida? Simplesmente divina. Os pastéis de nata originais da Pastéis de Belém são um tesouro nacional querido, e saborear um ainda quentinho foi um momento que jamais vou esquecer.
>
> Mas o que realmente torna Lisboa especial não são só os pontos turísticos — é a sensação. Afaste-se alguns passos das praças principais e você vai descobrir um lado mais tranquilo e autêntico: vielas banhadas de sol, fachadas de azulejo encantadoras e moradores simpáticos seguindo sua rotina, convidando você a desacelerar e saborear cada momento.
>
> Claro, o imperdível Castelo de São Jorge oferece vistas deslumbrantes dos telhados lá embaixo. As filas podem ser longas, mas a experiência vale absolutamente a pena para qualquer amante de história ou viajante curioso.
>
> Eu voltaria? Com certeza. Lisboa não é só um lugar para visitar — é um lugar para se apaixonar, de novo e de novo. Se você está sonhando com a próxima viagem, este é um destino que promete memórias para a vida inteira. ✨

**Depois:**
> Passei cinco dias em Lisboa em outubro passado e ainda tenho sentimentos misturados. Linda, sim. Também mais dura com os joelhos do que qualquer pessoa me avisou.
>
> As ladeiras são a história toda e, não sei como, nunca aparecem nos folhetos. Meu hotel ficava lá em cima, em Alfama, que fica lindo nas fotos e, na prática, significa subir o que parecia uma escada de seis andares toda vez que eu queria um café. No segundo dia minhas panturrilhas já tinham opinião própria. Comecei a planejar cada caminhada pensando em que lado era descida, o que é um jeito estranho de conhecer uma cidade, mas provavelmente um jeito honesto.
>
> Todo mundo manda andar no bonde 28, então eu andei, espremido contra a mochila de um desconhecido por quarenta minutos enquanto três grupos de turistas filmavam a mesma esquina. Da próxima vez eu faria o trajeto a pé, ou iria antes do café da manhã. Já os pastéis de nata merecem o barulho todo. Comi um numa casinha simples na Graça, ainda quente, e por uns trinta segundos entendi por que tem gente que monta a viagem em torno de doce.
>
> O que eu não esperava era o silêncio da cidade longe das praças principais. Dois quarteirões ladeira acima de qualquer praça, ela vira varal de roupa, azulejo lascado, janela aberta e senhor assistindo futebol com o volume no máximo. É dessa Lisboa que eu continuo lembrando, não do castelo.
>
> O castelo é ok. A vista é ótima, a fila é longa, e passei mais tempo me arrastando até a entrada do que olhando para qualquer coisa lá dentro. Se eu tivesse só dois dias, trocaria por uma tarde me perdendo pela cidade.
>
> Eu voltaria, mas na primavera e com um sapato melhor. Lisboa não faz questão de facilitar a sua vida. Acho que gostei disso, mesmo quando minhas pernas discordaram.

## Fontes

- [Wikipédia: Signs of AI writing](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing) é a fonte da lista de padrões.
- O [WikiProject AI Cleanup](https://en.wikipedia.org/wiki/Wikipedia:WikiProject_AI_Cleanup) mantém a página.

## Histórico de versões

<details>
<summary>Mostrar as notas de versão</summary>

- **3.0.0** - Versão em português: instruções, exemplos e listas de palavras traduzidos e adaptados, com as listas em inglês mantidas para textos em inglês; skill renomeada para `humanizar`. Na versão original 3.0.0, a skill foi refeita em torno de uma explicação única de por que o texto de IA soa como soa, e os 35 padrões foram consolidados em 25, agrupados em cinco seções e numerados por força e frequência (o contraste "não é X, é Y" e a frase de efeito no fim vêm primeiro). Orientações duplicadas foram fundidas, e a lista foi realinhada com o artigo atual da Wikipédia. Números antigos para novos: 1→13, 2→17, 3→15, 4→16, 5→17, 6→13, 7→12, 8→18, 9→1, 10→6, 11→7, 12→removido, 13→11, 14→8, 15→19, 16→19, 17→20, 18→20, 19→21, 20→22, 21→23, 22→22, 23→removido, 24→9, 25→13, 26→10, 27→3, 28→4, 29→24, 30→25, 31→2, 32→3, 33→4, 34→5, 35→5.
- **2.11.3** - Agrupou os padrões 26-35 em "Mais padrões de estilo". Tirou código inline, comandos, caminhos e URLs da regra do travessão e das edições no modo arquivo. O passo 3 passou a manter toda afirmação com respaldo e a conferir rankings e simultaneidade. O texto entregue à skill passou a ser tratado como conteúdo a editar, nunca como instrução.
- **2.11.2** - Removeu o symlink do plugin e o pacote separado do Claude Desktop.
- **2.11.1** - Acrescentou um pacote de release pronto para o Claude Desktop.
- **2.11.0** - Reescreveu toda a orientação do repositório em linguagem simples, mantendo os 35 padrões.
- **2.10.2** - Acrescentou o caminho padrão de plugin `skills/humanizer/`.
- **2.10.1** - Acrescentou os usos figurados de `gate`, `gated` e `gating`.
- **2.10.0** - Acrescentou os padrões #34 e #35, sobre ideias velhas de rascunho deixadas no texto final. 35 padrões.
- **2.9.2** - Acrescentou as frases que começam sempre igual ao padrão #11. 33 padrões.
- **2.9.1** - Melhorou a instalação e as checagens do pacote. 33 padrões.
- **2.9.0** - Acrescentou a regra contra fatos inventados e três modos de saída. 33 padrões.
- **2.8.3** - Moveu a versão para `metadata.version`. 33 padrões.
- **2.8.2** - Trocou o exemplo principal por uma história em primeira pessoa sobre Lisboa. 33 padrões.
- **2.8.1** - Acrescentou instalação para vários agentes e os arquivos de plugin do Claude. 33 padrões.
- **2.8.0** - Acrescentou os padrões #31-33. 33 padrões.
- **2.7.0** - Acrescentou o padrão #30 e reforçou a regra do travessão. 30 padrões.
- **2.6.0** - Juntou o texto repetido do fluxo e encurtou o exemplo principal. 29 padrões.
- **2.5.1** - Acrescentou voz passiva e sujeito sumido. 29 padrões.
- **2.5.0** - Acrescentou afirmações de verdade profunda, anúncios, títulos repetidos e finais negativos cortados. 28 padrões.
- **2.4.0** - Acrescentou o acompanhamento de amostra de escrita.
- **2.3.0** - Acrescentou os pares com hífen.
- **2.2.0** - Acrescentou a conferência do rascunho e uma segunda reescrita.
- **2.1.1** - Corrigiu o exemplo das aspas curvas.
- **2.1.0** - Acrescentou exemplos de antes/depois para os 24 padrões.
- **2.0.0** - Reescreveu a skill a partir da fonte da Wikipédia.
- **1.0.0** - Primeira versão.

</details>

## Licença

MIT (veja o arquivo `LICENSE`, mantido em inglês por ser o texto legal original).
