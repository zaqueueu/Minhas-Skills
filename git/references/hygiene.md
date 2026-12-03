# Higiene do repositório

Referência para a seção **Higiene** da `SKILL.md`.

## Diagnóstico manual

Equivalente ao `scripts/git-doctor.sh`, para rodar à mão quando o script não
estiver disponível. Tudo somente leitura.

```bash
git rev-parse --show-toplevel
git status --porcelain=v2 --branch
git log --oneline -15
git branch -a --sort=-committerdate | head -20
git tag --sort=-creatordate | head -10
git remote -v
git count-objects -vH
git rev-list --count HEAD
git shortlog -sne --all | head -15
```

Sinais a procurar:

```bash
# arquivos rastreados que o .gitignore queria ignorar
git ls-files -ci --exclude-standard

# mensagens de baixa qualidade
git log --all --oneline --grep='WIP\|fixup\|squash\|^fix$\|^update' -i | head

# branches já mergeadas que ninguém apagou
git branch --merged main | grep -v 'main'

# arquivos grandes
./scripts/big-files.sh

# credenciais por nome
git ls-files | grep -Ei '\.env|secret|token|credential|\.pem|\.key|id_rsa'
```

## `.gitignore`

Cobre: build (`dist/`, `build/`, `target/`), dependências (`node_modules/`,
`.venv/`), cache, ambiente local (`.env`, `.env.*`), editor (`.idea/`,
`.vscode/` com exceções), sistema operacional, artefatos de teste e cobertura.

```gitignore
# ambiente
.env
.env.*
!.env.example

# dependências
node_modules/
.venv/

# build
dist/
build/

# testes
coverage/
*.log
```

Se um arquivo já rastreado precisa sair:

```bash
git rm -r --cached node_modules
git commit -m "chore: parar de rastrear node_modules"
```

`--cached` preserva o arquivo no disco. Nunca use `git rm -r` sem `--cached`
para isso.

## `.gitattributes`

Normaliza o que o time não deveria discutir.

```gitattributes
* text=auto eol=lf

*.bat text eol=crlf
*.cmd text eol=crlf

*.png binary
*.jpg binary
*.pdf binary
*.zip binary

*.min.js linguist-generated=true
vendor/** linguist-vendored=true
```

Por que importa: sem `eol=lf`, um desenvolvedor em Windows commita CRLF, e o
diff mostra o arquivo inteiro alterado. Sem `binary`, o Git tenta fazer merge de
imagem e produz lixo.

## Git LFS

Para binários que mudam com frequência: design, áudio, vídeo, modelo, dataset
pequeno.

```bash
git lfs install
git lfs track '*.psd' '*.mp4' '*.fbx'
git add .gitattributes
git lfs ls-files
```

Migrar histórico existente:

```bash
git lfs migrate import --include='*.psd,*.mp4' --everything
git push --force --all && git push --force --tags
```

LFS tem custo de banda e cota. Se o binário não muda, `filter-repo` para remover
do histórico pode ser melhor que carregá-lo para sempre.

## Hooks

Objetivo: pegar erro barato em segundos, não substituir CI.

| Hook | Roda | Custo alvo |
| --- | --- | --- |
| `pre-commit` | lint e formatação dos arquivos staged | < 2 s |
| `commit-msg` | formato da mensagem | < 100 ms |
| `pre-push` | testes rápidos, bloqueio de push em `main`, segredo, blob grande | < 30 s |

```bash
./scripts/install-hooks.sh
```

Ferramentas de time: `husky` + `lint-staged` (JS), `lefthook` (linguagem
agnóstica, rápido), `pre-commit` (Python). Escolha uma; hook duplicado em duas
ferramentas gera comportamento divergente entre máquinas.

Regra: hook que atrapalha é desativado. Se o `--no-verify` virou hábito, o hook
está errado — reduza o escopo ou mova para o CI.

## Submodules, subtree ou pacote

| Necessidade | Escolha |
| --- | --- |
| Dependência versionada e consumida como lib | pacote (npm, pip, go module) |
| Código compartilhado que precisa ser editado junto | monorepo |
| Repositório externo com versão exata e independente | submodule |
| Repositório externo copiado para dentro, histórico achatado | subtree |

Submodule dói em três pontos: clone exige `--recurse-submodules`, atualização
exige comando explícito, e CI esquece. Documente no README e automatize no
`Makefile`.

```bash
git submodule update --init --recursive
git submodule update --remote --merge
```

## Branches mortas

```bash
git fetch --prune origin
git branch -vv                    # gone = upstream sumiu
git branch --merged main | grep -v '\*\|main'
git branch -d <nome>              # seguro: recusa se não mergeada
git push origin --delete <nome>
```

Em time, configure deleção automática de branch no merge do PR — resolve o
problema na origem.

## Manutenção

```bash
git maintenance start          # agenda gc, commit-graph, prefetch
git count-objects -vH          # tamanho real do .git
git gc --prune=now             # pontual, exige confirmação
git fsck --full                # integridade
```

Em repositório grande, `git maintenance` é o ganho mais barato. `gc` manual só
quando o tamanho já incomoda.

## Escala

Antes de dividir um repositório, esgote:

1. **Partial clone** — `--filter=blob:none` corta o download inicial.
2. **Sparse checkout** — só os diretórios do seu time.
3. **`core.fsmonitor`** — status e diff ficam instantâneos.
4. **Commit graph** — `git commit-graph write --reachable`.
5. **Merge queue e checks por path** — o custo real de monorepo é pipeline, não
   disco.

Dividir repo é decisão organizacional: quem revisa, quem publica, como o
versionamento compartilhado funciona. Não é otimização de `git status`.

## Checklist de auditoria

- [ ] Nenhum arquivo rastreado que o `.gitignore` cobre.
- [ ] `.gitattributes` normaliza EOL e marca binários.
- [ ] Binários grandes estão em LFS ou fora do histórico.
- [ ] Hooks instalados e abaixo do orçamento de tempo.
- [ ] Branches mortas removidas local e remotamente.
- [ ] `git fsck --full` limpo.
- [ ] `git maintenance` ativo em repositório grande.
- [ ] Nenhuma credencial em arquivo rastreado.
