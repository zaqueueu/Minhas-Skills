# src/skills/codemap/

## Responsabilidade

- Fornecer um pacote de skill no estilo de comando que padroniza os fluxos de mapeamento de repositório para bases de código desconhecidas.
- Definir o contrato de tarefa usado pelos agentes Orquestrador/fixer via `SKILL.md`, e a orientação de operação via `README.md`.
- Gerar e evoluir os artefatos de estado do codemap, sensíveis a mudanças (`.slim/codemap.json`), e os modelos de marcação (`codemap.md`).

## Design

- Camada de contrato: `SKILL.md` (contrato de prompt para a máquina) + `README.md` (notas de operação para pessoas).
- Camada de execução: `scripts/codemap.mjs` exporta funções auxiliares determinísticas:
  - `parseArgs(argv)`
  - `cmdInit`, `cmdChanges`, `cmdUpdate`
  - `selectFiles`, `computeFileHash`, `computeFolderHash`, `createEmptyCodemap`
  - `loadState`, `saveState`, `migrateLegacyState`
- Modelo de persistência: estado em JSON em `.slim/codemap.json`, com `metadata`, `file_hashes` e `folder_hashes`.
- Camada de testes: `scripts/codemap.test.ts` valida a correspondência de padrões, o determinismo dos hashes e o comportamento da migração.
- O script evita de propósito qualquer acesso à rede e só altera estado local no sistema de arquivos e os modelos de codemap.

## Fluxo

- O ponto de entrada `main(argv)` interpreta o comando e os argumentos (`init|changes|update`, `--root`, `--include`, `--exclude`, `--exception`) e despacha por ramos estritos.
- `cmdInit()` calcula os conjuntos candidatos de inclusão/exclusão com `selectFiles()` e grava:
  1) `.slim/codemap.json` via `saveState()`
  2) um `codemap.md` por pasta encontrada via `createEmptyCodemap()`.
- `cmdChanges()` recarrega o estado (`loadState()` + `migrateLegacyState()`), recalcula os hashes atuais, mostra os diffs de adicionados/removidos/modificados e a lista de pastas afetadas, e sai com código diferente de zero se não houver estado.
- `cmdUpdate()` recalcula o estado completo a partir dos metadados existentes e o persiste; é usado depois que os fixers direcionados terminam as atualizações.
- O caminho de invocação da skill no fluxo do SKILL é explícito: o Passo 1 verifica `.slim/codemap.json` ou `.slim/cartography.json`, e então os Passos 2/3 escolhem o caminho de inicialização ou o incremental.

## Integração

- Instalada no OpenCode por `src/cli/custom-skills.ts` como `name: 'codemap'`, `sourcePath: 'src/skills/codemap'`.
- `src/cli/install.ts` copia esta pasta para a pasta de skills do usuário; o OpenCode executa `scripts/codemap.mjs` a partir desse contexto.
- `src/hooks/filter-available-skills/index.ts` aplica o controle de skills por agente usando os nomes de `getSkillPermissionsForAgent()`.
- `scripts/verify-release-artifact.ts` inclui os metadados e as verificações de execução da skill codemap como arquivos obrigatórios do pacote.
