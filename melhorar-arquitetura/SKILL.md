---
name: melhorar-arquitetura
description: Encontra oportunidades de aprofundamento numa base de código, guiado pela linguagem de domínio do CONTEXT.md e pelas decisões em docs/adr/. Use quando o usuário quiser melhorar a arquitetura, achar oportunidades de refatoração, consolidar módulos muito acoplados ou deixar a base de código mais testável e mais fácil de navegar por IA. Aciona com pedidos como "melhorar a arquitetura", "achar oportunidade de refactor", "desacoplar esses módulos", "deixar o código mais testável".
---

# Melhorar a arquitetura da base de código

Traga à tona os atritos de arquitetura e proponha **oportunidades de
aprofundamento** — refatorações que transformam módulos rasos em módulos
profundos. O objetivo é testabilidade e facilidade de navegação por IA.

## Glossário

Use estes termos exatamente assim em toda sugestão. Linguagem consistente é o
ponto — não escorregue para "componente", "serviço", "API" ou "fronteira". As
definições completas estão em [LANGUAGE.md](LANGUAGE.md).

- **Módulo** — qualquer coisa com uma interface e uma implementação (função, classe, pacote, fatia).
- **Interface** — tudo o que quem chama precisa saber para usar o módulo: tipos, invariantes, modos de erro, ordem, configuração. Não só a assinatura de tipos.
- **Implementação** — o código de dentro.
- **Profundidade** — alavancagem na interface: muito comportamento atrás de uma interface pequena. **Profundo** = alta alavancagem. **Raso** = interface quase tão complexa quanto a implementação.
- **Costura** — onde uma interface fica; um lugar em que o comportamento pode ser alterado sem editar ali mesmo. (Use este termo, não "fronteira".)
- **Adaptador** — algo concreto que satisfaz uma interface numa costura.
- **Alavancagem** — o que quem chama ganha com a profundidade.
- **Localidade** — o que quem mantém ganha com a profundidade: mudanças, bugs e conhecimento concentrados num lugar só.

Princípios-chave (veja a lista completa em [LANGUAGE.md](LANGUAGE.md)):

- **Teste da exclusão**: imagine apagar o módulo. Se a complexidade some, ele só repassava. Se a complexidade reaparece em N chamadores, ele se pagava.
- **A interface é a superfície de teste.**
- **Um adaptador = costura hipotética. Dois adaptadores = costura real.**

Esta skill é _guiada_ pelo modelo de domínio do projeto. A linguagem de domínio
dá nome às boas costuras; os ADRs registram decisões que a skill não deve
rediscutir.

## Processo

### 1. Explore

Leia primeiro o glossário de domínio do projeto e os ADRs da área em que você
vai mexer.

Depois use a ferramenta Agent com `subagent_type=Explore` para percorrer a
base de código. Não siga heurísticas rígidas — explore de forma orgânica e
anote onde você sente atrito:

- Onde entender um conceito exige pular entre muitos módulos pequenos?
- Onde os módulos são **rasos** — interface quase tão complexa quanto a implementação?
- Onde funções puras foram extraídas só para testar, mas os bugs reais se escondem na forma como elas são chamadas (sem **localidade**)?
- Onde módulos muito acoplados vazam através das suas costuras?
- Que partes da base de código não têm testes, ou são difíceis de testar pela interface atual?

Aplique o **teste da exclusão** a tudo o que você suspeitar que é raso: apagar
concentraria a complexidade ou só a mudaria de lugar? Um "sim, concentra" é o
sinal que você procura.

### 2. Apresente os candidatos

Apresente uma lista numerada de oportunidades de aprofundamento. Para cada candidato:

- **Arquivos** — quais arquivos/módulos estão envolvidos
- **Problema** — por que a arquitetura atual está causando atrito
- **Solução** — descrição em linguagem simples do que mudaria
- **Benefícios** — explicados em termos de localidade e alavancagem, e também de como os testes melhorariam

**Use o vocabulário do CONTEXT.md para o domínio e o vocabulário do
[LANGUAGE.md](LANGUAGE.md) para a arquitetura.** Se o `CONTEXT.md` define
"Pedido", fale em "o módulo de entrada de Pedidos" — não em "o
FooBarHandler", nem em "o serviço de Pedidos".

**Conflitos com ADRs**: se um candidato contradiz um ADR existente, só o traga
à tona quando o atrito for real o bastante para justificar rever o ADR.
Marque com clareza (por exemplo _"contradiz o ADR-0007 — mas vale reabrir
porque…"_). Não liste cada refatoração teórica que um ADR proíbe.

NÃO proponha interfaces ainda. Pergunte ao usuário: "Qual destes você quer
explorar?"

### 3. Ciclo de questionamento

Quando o usuário escolher um candidato, entre numa conversa de questionamento
intenso. Percorra com ele a árvore de design — restrições, dependências, a
forma do módulo aprofundado, o que fica atrás da costura, que testes
sobrevivem.

Os efeitos colaterais acontecem na hora, à medida que as decisões se firmam:

- **Vai dar a um módulo aprofundado o nome de um conceito que não está no `CONTEXT.md`?** Acrescente o termo ao `CONTEXT.md` — a mesma disciplina do `/grill-with-docs` (veja [CONTEXT-FORMAT.md](../grill-with-docs/CONTEXT-FORMAT.md)). Crie o arquivo só quando precisar, se ele não existir.
- **Deixou mais preciso um termo vago durante a conversa?** Atualize o `CONTEXT.md` ali mesmo.
- **O usuário rejeitou o candidato por um motivo que sustenta a decisão?** Ofereça um ADR, assim: _"Quer que eu registre isso como ADR, para que futuras revisões de arquitetura não sugiram de novo?"_ Só ofereça quando o motivo for de fato necessário para que um explorador futuro não sugira a mesma coisa — pule motivos passageiros ("não vale a pena agora") e os óbvios. Veja [ADR-FORMAT.md](../grill-with-docs/ADR-FORMAT.md).
- **Quer explorar interfaces alternativas para o módulo aprofundado?** Veja [INTERFACE-DESIGN.md](INTERFACE-DESIGN.md).
