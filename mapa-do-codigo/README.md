# Skill mapa-do-codigo

Entendimento de repositórios e geração de codemaps hierárquicos.

## Visão geral

O mapa do código ajuda os orquestradores a mapear e entender bases de código:

1. Escolhendo os arquivos de código/configuração relevantes com o julgamento do LLM
2. Criando `.slim/codemap.json` para acompanhar as mudanças
3. Gerando modelos `codemap.md` vazios para os fixers preencherem

O estado legado em `.slim/cartography.json` é migrado automaticamente para `.slim/codemap.json`.

## Comandos

```bash
# Inicializar o mapeamento
node scripts/codemap.mjs init --root /repo --include "src/**/*.ts" --exclude "node_modules/**"

# Ver o que mudou
node scripts/codemap.mjs changes --root /repo

# Atualizar os hashes
node scripts/codemap.mjs update --root /repo
```

## Saídas

### .slim/codemap.json

```json
{
  "metadata": {
    "version": "1.0.0",
    "last_run": "2026-01-25T19:00:00Z",
    "include_patterns": ["src/**/*.ts"],
    "exclude_patterns": ["node_modules/**"]
  },
  "file_hashes": {
    "src/index.ts": "abc123..."
  },
  "folder_hashes": {
    "src": "def456..."
  }
}
```

### codemap.md (por pasta)

Modelos vazios criados em cada pasta para os fixers preencherem com:
- Responsabilidade
- Padrões de design
- Fluxo de dados/controle
- Pontos de integração

## Instalação

Fica no repositório principal de skills e é ligada por link na pasta de skills
de cada ferramenta (Claude Code, opencode). Veja o README do repositório para o
passo a passo.
