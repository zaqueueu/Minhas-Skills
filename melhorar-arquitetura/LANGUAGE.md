# Linguagem

Vocabulário compartilhado para toda sugestão que esta skill faz. Use estes
termos exatamente assim — não os troque por "componente", "serviço", "API" ou
"fronteira". Linguagem consistente é justamente o ponto.

## Termos

**Módulo**
Qualquer coisa com uma interface e uma implementação. Deliberadamente
independente de escala — vale igualmente para uma função, uma classe, um
pacote ou uma fatia que atravessa camadas.
_Evite_: unidade, componente, serviço.

**Interface**
Tudo o que quem chama precisa saber para usar o módulo corretamente. Inclui a
assinatura de tipos, mas também invariantes, restrições de ordem, modos de
erro, configuração obrigatória e características de desempenho.
_Evite_: API, assinatura (estreitos demais — se referem só à superfície de tipos).

**Implementação**
O que está dentro de um módulo — o corpo do código. É diferente de
**Adaptador**: algo pode ser um adaptador pequeno com uma implementação grande
(um repositório Postgres) ou um adaptador grande com uma implementação pequena
(um fake em memória). Fale em "adaptador" quando o assunto for a costura; em
"implementação" nos outros casos.

**Profundidade**
Alavancagem na interface — a quantidade de comportamento que quem chama (ou um
teste) consegue exercitar por unidade de interface que precisa aprender. Um
módulo é **profundo** quando muito comportamento fica atrás de uma interface
pequena. Um módulo é **raso** quando a interface é quase tão complexa quanto a
implementação.

**Costura** _(de Michael Feathers, "seam")_
Um lugar em que você consegue alterar o comportamento sem editar ali mesmo. O
_local_ onde fica a interface de um módulo. Escolher onde colocar a costura é
uma decisão de design própria, diferente do que vai atrás dela.
_Evite_: fronteira (sobrecarregado com o contexto delimitado do DDD).

**Adaptador**
Algo concreto que satisfaz uma interface numa costura. Descreve o _papel_ (que
lugar ocupa), não a substância (o que tem dentro).

**Alavancagem**
O que quem chama ganha com a profundidade. Mais capacidade por unidade de
interface que precisa aprender. Uma implementação se paga em N pontos de
chamada e M testes.

**Localidade**
O que quem mantém ganha com a profundidade. Mudanças, bugs, conhecimento e
verificação se concentram num lugar só, em vez de se espalharem pelos
chamadores. Corrigiu uma vez, corrigiu em todo lugar.

## Princípios

- **Profundidade é uma propriedade da interface, não da implementação.** Um módulo profundo pode ser composto por dentro de partes pequenas, substituíveis e fáceis de simular — elas só não fazem parte da interface. Um módulo pode ter **costuras internas** (privadas à implementação, usadas pelos próprios testes) além da **costura externa** na sua interface.
- **O teste da exclusão.** Imagine apagar o módulo. Se a complexidade some, o módulo não escondia nada (só repassava). Se a complexidade reaparece em N chamadores, o módulo se pagava.
- **A interface é a superfície de teste.** Chamadores e testes atravessam a mesma costura. Se você quer testar _além_ da interface, provavelmente o módulo está com a forma errada.
- **Um adaptador significa uma costura hipotética. Dois adaptadores significam uma real.** Não introduza uma costura a menos que algo realmente varie através dela.

## Relações

- Um **Módulo** tem exatamente uma **Interface** (a superfície que apresenta a chamadores e testes).
- **Profundidade** é uma propriedade de um **Módulo**, medida em relação à sua **Interface**.
- Uma **Costura** é onde fica a **Interface** de um **Módulo**.
- Um **Adaptador** fica numa **Costura** e satisfaz a **Interface**.
- A **Profundidade** produz **Alavancagem** para quem chama e **Localidade** para quem mantém.

## Enquadramentos rejeitados

- **Profundidade como razão entre linhas de implementação e linhas de interface** (Ousterhout): premia inchar a implementação. Usamos profundidade como alavancagem.
- **"Interface" como a palavra-chave `interface` do TypeScript ou os métodos públicos de uma classe**: estreito demais — interface aqui inclui todo fato que quem chama precisa saber.
- **"Fronteira"**: sobrecarregado com o contexto delimitado do DDD. Diga **costura** ou **interface**.
