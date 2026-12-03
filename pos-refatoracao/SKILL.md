---
name: pos-refatoracao
version: 1.0.0
description: |
  Checagem de código limpo depois de refatorações recentes ou de alguns PRs
  mergeados. Use quando o usuário disser "depois do refactor", "pós-refatoração",
  "mergeamos uns PRs", "revisar limpeza de código", "varredura pós-merge",
  "checar o que sobrou do refactor", ou quiser uma varredura focada em
  regressões, vulnerabilidades, abstrações duplicadas, valores mágicos,
  documentação fraca, cobertura faltando ou testes instáveis, sem rodar uma
  auditoria completa de PR/pós-merge.
allowed-tools:
  - Bash
  - Read
  - Grep
  - Glob
  - Agent
  - TaskCreate
  - TaskUpdate
  - TaskList
  - AskUserQuestion
---

# Varredura de código limpo pós-refatoração

Use esta skill depois que uma refatoração, uma série de limpezas ou um punhado
de PRs relacionados entrou. Ela **não** é uma auditoria completa de PR e não
deve reabrir a discussão de trabalho já mergeado. Mantenha a passada focada no
código que mudou recentemente e nos defeitos que refatorações costumam deixar
para trás.

Objetivo principal: responder "Deixamos o código mexido mais limpo, mais seguro
e bem coberto, ou deixamos regressões e dívida de limpeza para trás?"

## Escopo

Escolha o menor intervalo útil:

1. Se o usuário indicar um intervalo, use exatamente esse.
2. Senão, se uma release acabou de sair, examine as mudanças desde a tag
   anterior: `git describe --tags --abbrev=0 HEAD^` → `TAG_ANTERIOR..HEAD`.
3. Senão, examine os últimos 3 a 8 commits ou PRs mergeados relacionados.
4. Se o intervalo cobrir áreas sem relação, agrupe por subsistema e revise cada
   grupo separadamente.

Não se estenda para uma revisão completa de arquitetura, a menos que um achado
mostre um risco real.

## Fluxo

### 1. Levante a superfície alterada

Colete:

- intervalo de commits e shortlog
- arquivos alterados, agrupados por subsistema
- mudanças de dependência, configuração e schema
- testes adicionados ou alterados
- superfícies públicas ou visíveis ao usuário que foram mexidas

Prefira comandos baratos do git e leituras focadas. Não leia o repositório
inteiro.

### 2. Rode o portão de segurança local

Rode as verificações pós-mudança documentadas no projeto. Se não houver nenhuma
documentada, deduza pela stack as verificações normais de formatação,
lint/análise estática, testes e segurança/dependências.

Em repositórios Rust, prefira:

```bash
cargo fmt --check
git diff --check
TAILWIND_SKIP=1 cargo test --workspace
TAILWIND_SKIP=1 cargo clippy --workspace --all-targets -- -D warnings
```

Rode verificações de vulnerabilidade/dependências quando estiverem disponíveis
(`cargo audit`, `cargo deny`, `npm audit`, `bundle audit` etc.). Trate a
disponibilidade da ferramenta separadamente dos achados: "ferramenta não
instalada" é uma lacuna de validação, não uma aprovação.

### 3. Revise o código alterado atrás de efeitos colaterais da refatoração

Nos arquivos de implementação mexidos, verifique:

- regressões por mudança de comportamento, valores padrão, serialização,
  migrations, autenticação, resolução de escopo, fronteiras de IO ou
  tratamento de erro
- novos `unwrap`, `expect`, `panic`, `unreachable`, capturas amplas de erro,
  erros ignorados ou fallbacks que perdem informação em caminhos de execução
- funções auxiliares duplicadas ou lógica repetida que deveria ser consolidada
- abstração exagerada: novos traits, genéricos ou APIs públicas com um único
  chamador real e sem necessidade concreta
- valores mágicos que deveriam virar constantes com nome, configuração ou
  comentário
- comentários/documentação desatualizados que não batem mais com o
  comportamento
- acoplamento escondido entre módulos ou crates introduzido pela refatoração
- perda de dados, operações destrutivas, bypass de autenticação, vazamento de
  segredo ou tratamento inseguro de caminho/escopo

Dê preferência a correções práticas de código limpo. Não exija abstração para
lógica pontual, a menos que a duplicação já esteja causando divergência ou
risco.

### 4. Revise a qualidade dos testes e o risco de instabilidade

Verifique se o comportamento alterado tem testes focados. Procure:

- testes de regressão faltando para correções de bug ou mudanças de
  comportamento
- testes que verificam detalhes de implementação em vez de comportamento
- testes de snapshot/golden amplos demais, que escondem a verificação que
  importa
- sleeps/timeouts, dependência de relógio, dependência de rede, estado global
  compartilhado, escrita no sistema de arquivos fora de pastas temporárias,
  ordem aleatória, dependência do usuário atual ou da pasta home e
  contaminação entre testes
- testes que só passaram porque foram rodados isoladamente

Se um teste pareceu instável durante a sessão, rode de novo exatamente aquele
alvo uma vez antes de classificá-lo. Se passar na segunda vez, relate como
"instabilidade transitória observada", com a evidência, e não como corrigido de
vez.

### 5. Classifique os achados

Use estas severidades:

- **BLOQUEANTE**: provável regressão, vulnerabilidade, perda de dados, bypass
  de autenticação/escopo, portão falhando, instabilidade reproduzível ou
  impedimento de release/deploy.
- **DEVE-CORRIGIR**: lacuna de manutenção ou de teste que tende a crescer ou a
  confundir a próxima mudança; lógica duplicada com risco de divergência; teste
  focado faltando para uma mudança real de comportamento.
- **DETALHE**: problema de limpeza, documentação ou legibilidade que pode ser
  adiado com segurança.
- **OBSERVAÇÃO**: área verificada e saudável, ou ponto de atenção sem mudança
  obrigatória.

Cada achado precisa incluir:

- arquivo/caminho e linha, quando houver
- por que importa
- correção sugerida ou próxima verificação
- se foi verificado por comando, teste ou leitura

### 6. Política de correção

Não edite código automaticamente, a menos que o usuário peça explicitamente
para corrigir os achados. Esta skill é principalmente uma revisão/checagem
focada. Se pedirem correções, mantenha-as pequenas e rode o portão focado
relevante depois de cada lote.

## Roteamento para especialistas

- Use o `@explorer` para mapear de forma ampla a superfície alterada quando o
  intervalo mexer em muitos arquivos.
- Use o `@oracle` para revisão de código, manutenção, segurança ou risco de
  instabilidade da superfície alterada.
- Use o `@fixer` só depois que os achados forem aceitos e o trabalho de
  implementação estiver bem delimitado.
- Use o `@designer` só para regressões de UI/UX visíveis ao usuário.

## Formato da saída

Mantenha o relatório final compacto:

```markdown
## Resultado da pós-refatoração

Intervalo: <intervalo>
Portão: <passou/falhou/parcial>

### Achados
- [SEVERIDADE] <arquivo:linha> — <problema>. <ação recomendada>

### Notas de cobertura / instabilidade
- <resumo>

### Notas de código limpo
- <resumo>

### Próximo passo sugerido
- <uma ação concreta, ou "nenhum">
```

Se não houver mudanças obrigatórias, diga isso diretamente e liste as
verificações que passaram.
