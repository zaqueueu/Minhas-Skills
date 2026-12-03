# src/skills/simplify/

## Responsabilidade

- Fornecer um contrato de skill de refatoração que preserva o comportamento e limita a limpeza de código a
  mudanças de baixo risco, focadas em clareza.
- Definir portões de qualidade explícitos (entender antes de editar, paridade de comportamento, simplificação
  incremental, diffs fáceis de reverter) para qualquer tarefa de simplificação.
- Entregar só metadados; esta pasta não guarda nenhuma máquina de estados local em tempo de execução.

## Design

- Camada de contrato: o `SKILL.md` é a especificação de prompt executável, com fases explícitas:
  - entendimento antes da mudança
  - escolha dos candidatos à simplificação
  - transformação e verificação incrementais
  - checklist final de revisão.
- Camada de documentação: o `README.md` explica a intenção, a origem e o comportamento de instalação do plugin.
- O modelo de política é declarativo (`description`, uso permitido, checklist) e é consumido pelo executor de
  skills do OpenCode, sem scripts auxiliares nem dependência de código de plugin.

## Fluxo

- A descoberta de agentes resolve `src/skills/simplify` como ponto de entrada de uma skill personalizada e lê o
  `SKILL.md` em tempo de execução.
- O comportamento em tempo de execução é controlado por `src/cli/custom-skills.ts` (`allowedAgents: ['oracle']`)
  e pelas permissões de skill calculadas em `getSkillPermissionsForAgent()`.
- Na prática o fluxo é somente leitura e guiado por contexto: as instruções exigem entender quem chama o código,
  os casos de borda e os testes antes de qualquer alteração, e depois aplicam refatorações locais e restritas,
  com validação.
- Os consumidores (tarefas de Fixer/Oracle/Reviewer) usam este contrato como restrição operacional, não como
  TypeScript executável.

## Integração

- Instalada pelo instalador do plugin (`installCustomSkills`) em `src/cli/install.ts`, via `installCustomSkill()`.
- A superfície de permissões é aplicada pela camada de hooks em `src/hooks/filter-available-skills/index.ts`
  (`permissionRules`).
- Integridade da release: `scripts/verify-release-artifact.ts` confere a presença de `src/skills/simplify/SKILL.md`
  nos tarballs do pacote.
- Na operação, anda junto com os fluxos de codemap/fixer orquestrados em `src/index.ts`, para reforçar a
  legibilidade depois de uma funcionalidade nova.
