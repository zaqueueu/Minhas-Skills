---
name: mapa-do-codigo
description: Gera codemaps hierárquicos e completos para repositórios DESCONHECIDOS. Operação cara — use só quando pedirem explicitamente documentação da base de código ou o mapeamento inicial de um repositório. Aciona com pedidos como "mapear esse repositório", "documentar a base de código", "fazer um mapa do projeto", "não conheço esse código".
---

# Mapa do código

Você ajuda o usuário a entender e mapear repositórios criando codemaps
hierárquicos.

## Quando usar

- O usuário pede para entender/mapear um repositório
- O usuário quer documentação da base de código
- No começo do trabalho numa base de código desconhecida

## Fluxo

### Passo 1: verifique se já existe estado

**Primeiro, veja se existe `.slim/codemap.json` na raiz do repositório.**

Se não existir, procure o estado legado em `.slim/cartography.json`.

Se existir estado legado: mova `.slim/cartography.json` para `.slim/codemap.json` e continue com a detecção de mudanças.

Se `.slim/codemap.json` existir: pule para o Passo 3 (Detecte as mudanças) — não precisa inicializar de novo.

Se nenhum dos dois existir: siga para o Passo 2 (Inicialize).

### Passo 2: inicialize (só se não houver estado)

1. **Analise a estrutura do repositório** — liste os arquivos, entenda as pastas
2. **Deduza os padrões** que devem entrar, **SOMENTE para arquivos centrais de código/configuração**:
   - **Incluir**: `src/**/*.ts`, `package.json` etc.
   - **Excluir (OBRIGATÓRIO)**: NÃO inclua testes, documentação nem traduções.
     - Testes: `**/*.test.ts`, `**/*.spec.ts`, `tests/**`, `__tests__/**`
     - Documentação: `docs/**`, `*.md` (exceto o `README.md` da raiz, se precisar), `LICENSE`
     - Build/dependências: `node_modules/**`, `dist/**`, `build/**`, `*.min.js`
   - O `.gitignore` é respeitado automaticamente
3. **Rode o `codemap.mjs init`**:

```bash
node ~/.claude/skills/mapa-do-codigo/scripts/codemap.mjs init \
  --root ./ \
  --include "src/**/*.ts" \
  --exclude "**/*.test.ts" --exclude "dist/**" --exclude "node_modules/**"
```

Isso cria:
- `.slim/codemap.json` — hashes de arquivos e pastas para detectar mudanças
- Arquivos `codemap.md` vazios em todas as subpastas relevantes

4. **Delegue a escrita dos codemaps aos agentes Fixer** — crie um fixer por pasta para ler o código e criar ou atualizar o `codemap.md` daquela pasta.

### Passo 3: detecte as mudanças (se o estado já existir)

1. **Rode o `codemap.mjs changes`** para ver o que mudou:

```bash
node ~/.claude/skills/mapa-do-codigo/scripts/codemap.mjs changes \
  --root ./
```

2. **Revise a saída** — ela mostra:
   - Arquivos adicionados
   - Arquivos removidos
   - Arquivos modificados
   - Pastas afetadas

3. **Atualize só os codemaps afetados** — crie um fixer por pasta afetada para atualizar o `codemap.md` dela.
4. **Rode o update** para salvar o novo estado:

```bash
node ~/.claude/skills/mapa-do-codigo/scripts/codemap.mjs update \
  --root ./
```

### Passo 4: finalize o atlas do repositório (codemap da raiz)

Depois que todas as pastas específicas estiverem mapeadas, o Orquestrador
precisa criar ou atualizar o `codemap.md` da raiz. Esse arquivo é o **ponto de
entrada principal** para qualquer agente ou pessoa que chegue ao repositório.

1.  **Mapeie os arquivos da raiz**: documente os arquivos do nível da raiz (por exemplo `package.json`, `index.ts`, `plugin.json`) e o propósito geral do projeto.
2.  **Reúna os submapas**: crie uma seção "Mapa de pastas do repositório". Para cada pasta que tem um `codemap.md`, extraia o resumo da **Responsabilidade** e inclua-o numa tabela ou lista no mapa da raiz.
3.  **Faça as referências cruzadas**: garanta que o mapa da raiz traga os caminhos absolutos ou relativos dos submapas, para que os agentes possam pular direto para os detalhes relevantes.

### Passo 5: registre o codemap no AGENTS.md

**O OpenCode carrega o `AGENTS.md` automaticamente no contexto dos agentes em
toda sessão** (no Claude Code, o equivalente é o `CLAUDE.md`). Para que os
agentes descubram e usem o codemap automaticamente, atualize (ou crie) o
`AGENTS.md` (ou o `CLAUDE.md`) na raiz do repositório:

1. Se o arquivo já existir e já tiver uma seção `## Mapa do repositório`, **pule este passo** — a referência já está configurada.
2. Se o arquivo existir mas não tiver a seção `## Mapa do repositório`, **acrescente** a seção abaixo.
3. Se o arquivo não existir, **crie-o** com a seção abaixo.

```markdown
## Mapa do repositório

Há um codemap completo em `codemap.md`, na raiz do projeto.

Antes de começar qualquer tarefa, leia o `codemap.md` para entender:
- A arquitetura do projeto e os pontos de entrada
- As responsabilidades de cada pasta e os padrões de design
- O fluxo de dados e os pontos de integração entre os módulos

Para trabalho aprofundado numa pasta específica, leia também o `codemap.md` dela.
```

Isso é idempotente — execuções repetidas do codemap detectam a seção existente
e pulam. Sem duplicação.

## Conteúdo do codemap

Os Fixers são responsáveis por escrever os arquivos `codemap.md` durante este
fluxo. Use terminologia técnica precisa para documentar a implementação:

- **Responsabilidade** — defina o papel específico desta pasta usando termos padrão de engenharia de software (por exemplo "Camada de serviço", "Objeto de acesso a dados", "Middleware").
- **Padrões de design** — identifique e dê nome aos padrões usados (por exemplo "Observer", "Singleton", "Factory", "Strategy"). Detalhe as abstrações e interfaces.
- **Fluxo de dados e de controle** — mostre explicitamente como os dados entram e saem do módulo. Cite sequências específicas de chamadas de função e transições de estado.
- **Pontos de integração** — liste as dependências e os módulos consumidores. Use os nomes técnicos de hooks, eventos ou endpoints de API.

Exemplo de codemap:

```markdown
# src/agents/

## Responsabilidade
Define as personalidades dos agentes e gerencia o ciclo de vida da configuração deles.

## Design
Cada agente é um prompt + um conjunto de permissões. O sistema de configuração usa:
- Prompts padrão (orchestrator.ts, explorer.ts etc.)
- Substituições do usuário em ~/.config/opencode/oh-my-opencode-slim.json
- Curingas de permissão para controlar o acesso a skills/MCP

## Fluxo
1. O plugin carrega → chama getAgentConfigs()
2. Lê o preset de configuração do usuário
3. Mescla os padrões com as substituições
4. Aplica as regras de permissão (expansão de curingas)
5. Devolve as configurações dos agentes ao OpenCode

## Integração
- Consumido por: plugin principal (src/index.ts)
- Depende de: carregador de configuração, registro de skills
```

Exemplo de **codemap da raiz (atlas)**:

```markdown
# Atlas do repositório: oh-my-opencode-slim

## Responsabilidade do projeto
Um plugin de orquestração de agentes para o OpenCode, de alto desempenho e baixa latência, focado em delegar a subagentes especializados e em sessões filhas assistidas por multiplexador.

## Pontos de entrada do sistema
- `src/index.ts`: inicialização do plugin e integração com o OpenCode.
- `package.json`: manifesto de dependências e scripts de build.
- `oh-my-opencode-slim.json`: schema da configuração do usuário.

## Mapa de pastas (reunido)
| Pasta | Resumo da responsabilidade | Mapa detalhado |
|-------|----------------------------|----------------|
| `src/agents/` | Define as personalidades dos agentes (Orchestrator, Explorer) e gerencia o roteamento de modelos. | [Ver mapa](src/agents/codemap.md) |
| `src/features/` | Lógica central da integração com o tmux e do estado das sessões. | [Ver mapa](src/features/codemap.md) |
| `src/config/` | Implementa o pipeline de carregamento da configuração e a injeção de variáveis de ambiente. | [Ver mapa](src/config/codemap.md) |
```
