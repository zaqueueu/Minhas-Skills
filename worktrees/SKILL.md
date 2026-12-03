---
name: worktrees
description: Gerencia worktrees do Git como trilhas de código isoladas e seguras do OMO, para trabalhos complexos, arriscados ou em paralelo. Aciona com pedidos como "criar uma worktree", "trabalhar em paralelo em branches isoladas", "fazer isso numa pasta separada sem mexer no repo".
---

# Protocolo de orquestração de worktrees

A skill `worktrees` traz um protocolo de orquestração opinativo e seguro para
gerenciar worktrees do Git como trilhas de código isoladas. O valor dela é dar
ao Orquestrador um fluxo OMO coerente para agentes em paralelo, experimentos
arriscados, revisão de integração e limpeza.

## Contrato principal

Este é um fluxo **exclusivo do orquestrador**. Outros especialistas, como o
`@fixer` ou o `@designer`, podem receber tarefas dentro de uma trilha de
worktree, mas é o Orquestrador quem cuida do planejamento das trilhas, da
escolha de branch e caminho, da posse dos arquivos, da delegação, da validação
do diff, da integração e da limpeza.

Todas as worktrees ficam no caminho padrão:

```text
.slim/worktrees/<slug>/
```

Não crie worktrees como pastas irmãs do repositório principal.

### Controle de estado (`.slim/worktrees.json`)

Use o manifesto local opcional `.slim/worktrees.json` para manter o controle
das trilhas:

```json
{
  "version": "1.0.0",
  "updatedAt": "2026-06-14T00:00:00.000Z",
  "lanes": [
    {
      "slug": "feature-auth-v2",
      "branch": "omos/feature-auth-v2",
      "path": ".slim/worktrees/feature-auth-v2",
      "base": "main",
      "purpose": "refatorar o fluxo de autenticação para usar OAuth2",
      "owner": "orchestrator",
      "status": "active",
      "areas": ["src/auth", "src/config"],
      "createdAt": "2026-06-14T12:00:00.000Z"
    }
  ]
}
```

Se o `.slim/worktrees.json` não existir, crie-o ao iniciar uma trilha e
mantenha-o atualizado conforme as trilhas mudam de estado, são integradas ou
removidas. Por padrão, trate-o como metadado local do fluxo de trabalho;
pergunte antes de transformá-lo numa convenção commitada no projeto.

---

## Regras de segurança

Antes de rodar qualquer comando do Git que altere algo, o Orquestrador precisa
observar as seguintes proteções:

### 1. Checklist antes de começar
- Confirme que a pasta atual está dentro de um repositório Git.
- Verifique a branch atual, a branch base e se há mudanças não commitadas.
- Leia a saída de `git worktree list` para evitar conflito de caminho ou de branch.
- Garanta que o nome da branch (por exemplo `omos/<slug>` ou a convenção do projeto) ainda não existe localmente nem no remoto.
- Garanta que `.slim/worktrees/` está sendo ignorada pelo Git antes de criar worktrees aninhadas.

### 2. Confirmação obrigatória do usuário
Peça confirmação explícita do usuário antes de rodar:
- `git worktree add` ou `git worktree remove`
- Criação, exclusão ou renomeação de branch
- Merge, rebase ou cherry-pick
- `git prune` ou `git worktree prune`
- Comandos destrutivos (por exemplo `git reset --hard`, `git clean`, `git push --force` ou a remoção de uma pasta de worktree com mudanças pendentes).

Nunca rode comandos destrutivos, apague branches, remova worktrees com mudanças
pendentes nem descarte mudanças não commitadas sem confirmação explícita do
usuário para aquela operação exata.

### 3. Configuração dos arquivos de ignore

Antes de criar ou limpar trilhas, leia os arquivos `.gitignore` e `.ignore`
existentes. Atualize o bloco gerenciado no lugar quando ele já existir; caso
contrário, acrescente-o no fim. Adicione só as linhas exatas que estiverem
faltando, sem duplicar entradas nem alterar regras sem relação. Esses blocos
mantêm os artefatos das trilhas fora do Git, enquanto a lista de permissão do
`.ignore` os deixa visíveis para o OpenCode.

`.gitignore`:

```gitignore
# BEGIN oh-my-opencode-slim worktrees
.slim/worktrees/
.slim/worktrees.json
# END oh-my-opencode-slim worktrees
```

`.ignore`:

```ignore
# BEGIN oh-my-opencode-slim worktrees
!.slim/
!.slim/worktrees.json
!.slim/worktrees/
!.slim/worktrees/**
# END oh-my-opencode-slim worktrees
```

(Mantenha os marcadores `BEGIN`/`END` exatamente como estão: é por eles que o
bloco gerenciado é encontrado.)

---

## Guia do fluxo

### Fase 1: planejamento e preparação
1. Identifique o escopo da tarefa e defina um `<slug>` curto para a worktree.
2. Escolha o nome da branch. O padrão é `omos/<slug>`, a menos que as convenções do projeto ou do usuário digam outra coisa.
3. Confirme que o repositório está seguro. Peça ao usuário confirmação para iniciar a trilha.
4. Antes de criar a trilha, garanta que os blocos de ignore gerenciados estão
   presentes, seguindo as regras de configuração dos arquivos de ignore acima.
5. Rode:
   ```bash
   git worktree add -b <nome-da-branch> .slim/worktrees/<slug> <commit-ou-branch-base>
   ```
6. Registre os metadados em `.slim/worktrees.json`.

### Fase 2: execução e delegação
1. Rode todos os subagentes com a pasta de trabalho definida estritamente no
   caminho da worktree, como `.slim/worktrees/<slug>`.
2. Não altere o checkout principal para trabalho da trilha. Mantenha build,
   testes e edições isolados dentro da trilha.
3. Controle a posse de arquivos ou pastas por trilha, para evitar conflitos de
   merge entre agentes em paralelo.
4. Commite o progresso dentro da worktree só quando o usuário pedir commits ou
   aprovar commits locais de checkpoint.

### Fase 3: integração e validação
Antes de mergear ou integrar a branch da worktree:
1. Aplique um plano de verificação do estado final, proporcional ao
   comportamento alterado e às fronteiras importantes. Rode as verificações
   exigidas pelas instruções do repositório ou da release.
2. Gere e mostre um diff claro comparando a branch da worktree com a branch
   base de integração.
3. Peça ao usuário confirmação para integrar.
4. Faça a integração aprovada, como merge ou cherry-pick, a partir do checkout
   principal ou do checkout de integração aprovado pelo usuário.

### Fase 4: limpeza e remoção
1. Antes de limpar a trilha, garanta que os blocos de ignore gerenciados seguem
   as regras de configuração dos arquivos de ignore acima.
2. Garanta que todas as mudanças foram mergeadas ou arquivadas com segurança.
3. Confirme que a worktree não tem mudanças não commitadas.
4. Peça aprovação do usuário para remover a worktree.
5. Remova a worktree com segurança usando:
   ```bash
   git worktree remove .slim/worktrees/<slug>
   ```
6. Atualize o `.slim/worktrees.json` marcando a trilha como `archived` ou removendo-a.

---

## Quando usar e quando não usar

### Use quando:
- For fazer uma refatoração arriscada ou destrutiva que pode quebrar o ambiente de trabalho atual.
- Trabalhar em tarefas ou correções em paralelo que exigem trocar de contexto sem commitar trabalho pela metade.
- Rodar agentes independentes em segundo plano, em branches separadas.
- Fazer protótipos ou investigações exploratórias que podem ser descartados.
- Isolar pacotes de terceiros ou atualizações complexas.
- Pedirem explicitamente para usar worktrees numa tarefa.

### NÃO use quando:
- For fazer mudanças simples num arquivo só, atualizar documentação ou corrigir bugs pequenos.
- O repositório Git não estiver totalmente inicializado ou tiver submódulos complexos que as worktrees não suportam bem.
