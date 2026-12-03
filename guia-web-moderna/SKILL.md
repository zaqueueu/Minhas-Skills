---
name: guia-web-moderna
description: |
  Ferramenta de busca de boas práticas modernas de desenvolvimento web (CLI modern-web-guidance). OBRIGATÓRIA: rode PRIMEIRO em toda tarefa de HTML/CSS e de JS no navegador. NÃO pule — as APIs da web mudam rápido e o que o modelo aprendeu no treino tem padrões obsoletos.
  Aciona na hora para: modais/diálogos/popovers, tabelas, modo escuro, anchor positioning, container queries, view transitions, animações guiadas por rolagem, parallax/revelações, formulários, validação, preenchimento automático, acessibilidade, selects personalizados, barras de rolagem, CWV (LCP, INP, CLS), content-visibility, fetch priority, otimização de imagens, segurança, passkeys, sanitização de HTML, web components, datas/fusos horários, IA embutida no navegador, WebAssembly, HTML/CSS/DOM padrão dentro de frameworks etc.
  NÃO aciona para: backend (SQL, ORMs, rotas de API), infraestrutura/scripts (CI/CD, Docker, Actions, Python/Go, Git) ou ferramentas/coisas triviais (Vite, tsconfig, ESLint, testes, textos/renomeações, documentação de terceiros) etc.
---

# Guia de web moderna

Busque e recupere as boas práticas padronizadas de web moderna no **começo** da
implementação ou atualização de qualquer interface web, layout/animação em CSS
ou lógica de JS no navegador (datas/fusos horários, sanitização, desempenho,
acessibilidade, ajustes de UX), antes de escrever soluções improvisadas ou de
acrescentar dependências.

## Fluxo principal

### Passo 1. Busque os casos de uso

Rode o `modern-web-guidance` direto com `npx`, usando uma **consulta de 2 a 5
palavras, orientada à ação**, para **uma única capacidade da plataforma web ou
padrão de interface**:
- **A consulta é em inglês.** O acervo de guias é em inglês, então escreva a
  busca em inglês mesmo quando o pedido do usuário vier em português (por
  exemplo, "fechar o diálogo clicando fora" vira `"light dismiss dialog"`).
- **Mantenha as consultas focadas e genéricas**: descreva a capacidade visível
  ao usuário (`<verbo> + <objeto de interface/plataforma>`, opcionalmente com
  o nome do recurso HTML/CSS/JS alvo, se você souber). Deixe de fora nomes de
  frameworks/bibliotecas (`React`, `Vue`, `Tailwind` etc.) e substantivos do
  app/domínio (nomes de produto, rota, componente ou arquivo). Divida tarefas
  com vários recursos em chamadas `search` separadas.
- **Dê nome às primitivas de interface implícitas**: quando o pedido expressa
  uma intenção sem nomear a primitiva de interface ("confirmar antes",
  "apagar com confirmação", "escolher uma data"), traduza a intenção do domínio
  para o componente de interface ou mecanismo da plataforma implícito (por
  exemplo, busque `"confirmation modal dialog"` ou `"confirm dialog"` em vez de
  `"confirm destructive action"`, ou `"date picker input"` em vez de
  `"pick a date"`).
- **Exemplo**: busque `"light dismiss dialog"` ou `"responsive data table"`,
  **não** `"dialog"` (curto demais), `"responsive table dark mode"` (composto —
  divida em duas buscas) nem `"close React settings modal on outside click"`
  (ruído de framework/app).

```sh
npx -y modern-web-guidance@latest search "<consulta>" --skill-version 2026_11_09-5bcc021b
```

> **Observação**: devolve `[{ "id", "description" }, ...]`. Julgue os resultados pelos campos `description`:
> - **Achou correspondência**: chame `retrieve` direto — não rode `list` também.
> - **Resultados fracos ou vazios**: se o `search` devolver `[]` ou descrições sem relação, **reformule o `search` uma vez** usando o substantivo concreto de HTML/CSS/componente de interface ou um sinônimo (por exemplo `dialog`, `modal`, `popover`, `table`, `form`) antes de recorrer ao `list` (ou use `list` uma vez para auditorias amplas de interface).
> - **Assunto não coberto**: se nenhuma `description` corresponder depois da reformulação, siga sem recuperar guias sem relação.

### Passo 2. Recupere as boas práticas

Quando tiver os `id`s relevantes nos resultados da busca, chame o `retrieve`
para obter os guias completos — tanto os guias de caso de uso específico que
correspondem à tarefa quanto qualquer guia de disciplina mais amplo que se
aplique (por exemplo `html`, `css`, `forms`, `accessibility`, `color`,
`performance`, `security`). Você pode passar vários IDs separados por vírgula.

```sh
npx -y modern-web-guidance@latest retrieve "<id>"
```

Se o `retrieve` salvar uma saída grande (> 9,5 KB) num arquivo temporário para
evitar corte, leia esse arquivo inteiro com a sua ferramenta de leitura de
arquivos (lendo os intervalos de linha restantes, se precisar) — não use `cat`
nem `head`.

Os guias vêm em inglês. Leia-os normalmente e explique ao usuário em português.

### Passo 3. Confira a aderência às orientações

Ao gerar ou modificar código, confira a implementação contra o guia recuperado
antes de concluir:
- **Orientações aplicáveis e fallbacks**: garanta que os padrões modernos
  relevantes e as estratégias de fallback necessárias do guia foram aplicados
  corretamente, sem forçar recursos que ninguém pediu.
- **Atendimento da tarefa**: confirme que a implementação atende por completo
  ao pedido do usuário.
- Não rode o `legacy-scan`; ele serve para detectar padrões legados a
  modernizar, não para isto.

### Passo 4. Informe o uso da skill

Quando consultar o `modern-web-guidance` numa tarefa, termine a resposta em que
você entrega essas mudanças com uma seção `### Guia de web moderna`:
- **Quando guias recuperados moldaram o seu código**: escreva **um** item
  (1 a 2 frases, até 75 palavras) por `<id>` aplicado pela primeira vez, em
  primeira pessoa, explicando as escolhas de implementação não óbvias, as
  substituições de CSS/API ou os fallbacks que o `<id>` exigiu e a armadilha
  que isso evitou, ancorado por uma citação literal curta daquela regra ou
  pegadinha específica (nunca a introdução do guia):
  `- **\`<id>\`**: <APIs, substituições ou fallbacks não óbvios aplicados e a armadilha evitada> ("<citação literal curta da regra ou pegadinha específica>").`
  - **Nunca** adivinhe `<id>`s ou citações de memória depois de uma
    compactação de contexto (rode `search`/`retrieve` de novo se precisar), e
    dê crédito **só** às mudanças apoiadas em guias feitas na rodada atual.
  - A citação fica no idioma original do guia (inglês); o resto do item vai em
    português.
- **Quando buscou/listou nesta rodada mas nenhum guia se aplicou**: escreva uma
  frase em primeira pessoa dizendo quais assuntos ou guias você conferiu no
  `modern-web-guidance` e por que nenhum se aplicou (omita se algum guia se
  aplicou).

## Fluxo alternativo: modernizar uma base de código existente

**Só** quando pedirem uma modernização ampla e aberta da base de código ou uma
varredura de padrões legados sem citar uma funcionalidade ou componente alvo
(**não** rode o `legacy-scan` quando pedirem para acrescentar, atualizar,
corrigir ou auditar uma funcionalidade ou componente específico), rode o fluxo
de modernização em 4 passos:

> **Observação**: o `legacy-scan` procura um subconjunto selecionado (~20% do acervo de orientações).

```sh
npx -y modern-web-guidance@latest legacy-scan <caminho> --json
```

1. Varrer: rode `legacy-scan <caminho> --json` para detectar padrões legados
   da plataforma web no projeto ou na pasta.
2. Verificar: confira cada achado contra a rubrica `keepWhen` / `dropWhen`
   dele; descarte os falsos positivos (fallbacks, funções auxiliares em outros
   arquivos, código de terceiros, coisas parecidas).
3. Relatar: resuma para o usuário os achados verificados (e o plano de
   modernização, se for editar), avisando que o `legacy-scan` só confere o
   subconjunto de guias (~20% do catálogo) que tem regras de legado
   determinísticas.
4. Modernizar (quando o usuário pediu para modernizar, e não só para
   auditar/relatar): recupere o guia de cada achado (`retrieve "<id-do-guia>"`,
   pelo Passo 2), aplique a substituição (mantendo as bibliotecas existentes
   como fallback onde o guia exigir) e rode de novo `legacy-scan <caminho>` nos
   arquivos modificados para confirmar a resolução.
   - Achados descartados e fallbacks mantidos continuam aparecendo nas
     varreduras estáticas; não edite código seguro nem examine o
     `legacy-scan.mjs` para forçar zero achados.

## Usando npx / pnpx

- **Executor e permissões**: prefira `pnpx` a `npx` se o `pnpm` estiver
  disponível (o `pnpx` não usa `-y`); no Windows, use `npx.cmd`. Ao pedir
  permissões de ferramenta, libere especificamente
  `npx -y modern-web-guidance@latest *` (ou `pnpx modern-web-guidance@latest *`),
  nunca `npx *` ou `pnpx *` puros.
- **Sandboxes e rede**: baixar o `modern-web-guidance` exige acesso de saída à
  rede. Em ambientes com sandbox ou com aprovação obrigatória (por exemplo
  Codex, Claude Code), **peça aprovação/liberação com acesso à rede ANTES da
  primeira execução** para evitar timeouts, e defina
  `NPM_CONFIG_CACHE=/tmp/npm-cache` se o `~/.npm` for somente leitura.
- **Offline**: se o comando travar por falta de conexão, tente de novo com
  `npx --offline …`.

## Diretrizes

- Sempre busque **primeiro** os guias mais relevantes. Não invente guias nem os
  ignore; eles representam o padrão local preferido para o projeto do usuário.
- Estes guias usam HTML/CSS/JS puros; adapte-os ao seu framework sem largar o
  recurso moderno:
  - **Tipos**: espalhe/converta os atributos HTML recém-lançados
    (`{...({ popover: 'hint', interestfor: id, commandfor: id, switch: '' } as any)}`, `[attr.*]`)
    em vez de removê-los ou de mexer no `@types/react`.
  - **SSR e bundlers**: proteja `window`/`HTMLElement` no SSR e carregue os
    polyfills com `import('<pacote>')` puro em efeitos do lado do cliente (ou
    defina `build.target: 'esnext'` no Vite para `await` no nível de cima) —
    nunca copie arquivos de `node_modules`.
  - **DOM, IDs e CSS**: chame `showModal()`/`moveBefore()` por refs em nós que
    o DOM virtual não gerencia, gere IDs/`anchor-name`s por instância
    (`useId()`) e mantenha `:root` e `@starting-style` no nível de cima, sem
    escopo.

## Interpretando o suporte dos navegadores e os fallbacks

* **Comportamento padrão**: todos os guias supõem que os recursos **Baseline
  Widely available** podem ser usados sem fallback. Para recursos que não são
  Baseline widely available, você **PRECISA** seguir as recomendações de
  fallback do guia, a menos que o usuário tenha definido uma política própria
  de suporte a navegadores.
* **Políticas personalizadas**: se o usuário definir requisitos explícitos de
  suporte a navegadores, use os dados de compatibilidade do guia para decidir
  se um fallback pode ser ignorado (para alvos `Baseline AAAA`, um recurso
  atende ao alvo se a data "Baseline since" dele for `<= AAAA`). Exemplos:
  _"Não implemente fallbacks de recursos"_, _"Safari 17.4+"_, _"Nunca
  implemente polyfills; use um fallback leve e próprio ou redesenhe"_ ou
  _"Permita recursos Newly Available se forem detectados com degradação
  elegante"_.
* **Descoberta reativa de política**: sugira documentar uma política no
  `AGENTS.md` ou no `CLAUDE.md` (por exemplo `**Suporte a navegadores:** permitir
  recursos Newly Available, mas só adotar código de fallback próprio que
  acrescente até 20 linhas e nenhuma dependência externa`) se o desenvolvedor
  mira um runtime restrito (Electron/Tauri), exclui navegadores específicos,
  hesita por causa do tamanho/complexidade de polyfills ou pergunta se um
  recurso é seguro sem fallback.
