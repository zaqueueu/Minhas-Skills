#!/usr/bin/env bash
# git-doctor.sh — diagnóstico SOMENTE LEITURA de um repositório Git.
# Não altera nada. Uso: ./scripts/git-doctor.sh [repo]
set -uo pipefail

cd "${1:-.}" 2>/dev/null || { echo "ERRO: diretório inexistente: ${1:-.}" >&2; exit 1; }

if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  echo "ERRO: '$(pwd)' não é um repositório Git." >&2
  exit 1
fi

section() { printf '\n== %s\n' "$1"; }
kv() { printf '  %-24s %s\n' "$1" "$2"; }
count() { wc -l | tr -d ' '; }

ROOT=$(git rev-parse --show-toplevel)
BRANCH=$(git branch --show-current 2>/dev/null || echo "(detached)")
printf 'Repositório: %s\nBranch: %s\n' "$ROOT" "${BRANCH:-$BRANCH}"

section "Tamanho e idade"
COMMITS=$(git rev-list --count HEAD 2>/dev/null || echo 0)
AUTHORS=$(git log --all --format='%ae' 2>/dev/null | sort -u | count)
FIRST=$(git log --reverse --format='%cs' 2>/dev/null | head -1)
LAST=$(git log -1 --format='%cs' 2>/dev/null || echo "-")
SIZE=$(git count-objects -vH 2>/dev/null | awk -F': ' '/^size-pack/ {print $2}')
[ -z "$SIZE" ] || [ "$SIZE" = "0 bytes" ] && SIZE=$(git count-objects -vH 2>/dev/null | awk -F': ' '/^size:/ {print $2}')
kv "commits (HEAD)" "$COMMITS"
kv "contribuidores" "$AUTHORS"
kv "primeiro commit" "${FIRST:--}"
kv "último commit" "$LAST"
kv "tamanho .git" "${SIZE:--}"

section "Modelo atual"
kv "branches locais" "$(git branch --format='%(refname:short)' | count)"
kv "branches remotas" "$(git branch -r --format='%(refname:short)' | count)"
kv "tags" "$(git tag | count)"
kv "última tag" "$(git describe --tags --abbrev=0 2>/dev/null || echo '-')"
MERGE_COMMITS=$(git log --merges --oneline 2>/dev/null | count)
kv "merge commits" "$MERGE_COMMITS"

section "Vínculo remoto"
ORIGIN=$(git remote get-url origin 2>/dev/null || echo "-")
kv "origin" "$ORIGIN"
if [ "$ORIGIN" = "-" ]; then
  kv "modo" "LOCAL (sem backup remoto)"
else
  kv "modo" "remoto configurado"
fi
if command -v gh >/dev/null 2>&1; then
  ACC=$(gh auth status 2>&1 | sed -n 's/.*account \([^ ]*\).*/\1/p' | head -1)
  kv "gh" "${ACC:+autenticado como $ACC}"
  [ -n "$ACC" ] || kv "gh" "instalado, sem login"
else
  kv "gh" "não instalado"
fi
kv "upstream" "$(git rev-parse --abbrev-ref --symbolic-full-name '@{u}' 2>/dev/null || echo '-')"

section "Qualidade do histórico"
WIP=$(git log --all --oneline -i --grep='^wip\|^fix$\|^update\|^changes$\|^\.$' 2>/dev/null | count)
LONGS=$(git log --all --format='%s' 2>/dev/null | awk 'length > 72' | count)
kv "commits genéricos" "$WIP"
kv "assuntos > 72 chars" "$LONGS"
MERGED=$(git branch --merged "${BRANCH:-main}" 2>/dev/null | grep -v '\*' | grep -Ev '^\s*(main|master|develop)$' | count)
kv "branches já mergeadas" "$MERGED"

section "Pipeline e release"
CI="-"
for f in .github/workflows .gitlab-ci.yml Jenkinsfile .circleci .azure-pipelines.yml .buildkite; do
  [ -e "$f" ] && CI="$f" && break
done
kv "CI" "$CI"
kv "release automatizada" "$( [ -f .releaserc ] || [ -f release-please-config.json ] || [ -f .goreleaser.yml ] && echo sim || echo 'não detectada')"

section "Sinais de risco"
IGNORED_TRACKED=$(git ls-files -ci --exclude-standard 2>/dev/null | count)
kv "ignorados mas rastreados" "$IGNORED_TRACKED"

SECRETS=$(git ls-files 2>/dev/null | grep -Ei '(^|/)(\.env(\..*)?|id_rsa|id_ed25519|.*\.(pem|p12|pfx|key))$|secret|credential' | grep -v -E '\.(example|sample|md|txt)$' | count)
kv "arquivos com cara de credencial" "$SECRETS"

kv ".gitignore" "$( [ -f .gitignore ] && echo sim || echo 'AUSENTE')"
kv ".gitattributes" "$( [ -f .gitattributes ] && echo sim || echo 'AUSENTE')"
kv "LFS" "$( [ -f .gitattributes ] && grep -q 'filter=lfs' .gitattributes && echo sim || echo 'não')"

section "Maiores blobs do histórico (top 5)"
git rev-list --objects --all 2>/dev/null \
  | git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' 2>/dev/null \
  | awk '/^blob/ && $3 > 1048576 {printf "  %6.1f MB  %s\n", $3/1048576, $4}' \
  | sort -rn | head -5
echo "  (apenas blobs acima de 1 MB)"

section "Ações recomendadas"
ACTION=0
maybe() { ACTION=$((ACTION+1)); printf '  %d. %s\n' "$ACTION" "$1"; }

[ "$ORIGIN" = "-" ] && maybe "Definir o modo: vincular ao GitHub (backup + PR) ou confirmar trabalho só local."
[ "$SECRETS" -gt 0 ] && maybe "Revisar credenciais rastreadas AGORA (rotacionar se confirmado) e limpar com filter-repo."
[ "$IGNORED_TRACKED" -gt 0 ] && maybe "Remover do índice o que o .gitignore já cobre: git rm -r --cached <path>."
[ ! -f .gitattributes ] && maybe "Criar .gitattributes com '* text=auto eol=lf' e marcação de binários."
[ "$CI" = "-" ] && maybe "Adicionar CI mínima (build + testes) rodando em PR."
[ "$WIP" -gt 3 ] && maybe "Padronizar mensagem de commit (scripts/check-commit-msg.sh) e limpar o histórico local."
[ "$MERGED" -gt 5 ] && maybe "Podar branches mergeadas: git branch -d ... e git fetch --prune."
[ "$AUTHORS" -gt 20 ] && maybe "Adotar merge queue e CODEOWNERS: o repo já tem escala de organização."
[ "$ACTION" -eq 0 ] && echo "  Nenhum problema estrutural grave encontrado."

section "Modelo sugerido"
if [ "$AUTHORS" -le 2 ] && [ "$(git tag | count)" -eq 0 ]; then
  echo "  Trunk-based simples: main + branch curta opcional, squash merge, tag no deploy."
elif [ "$AUTHORS" -le 10 ]; then
  echo "  Trunk-based com PR: main protegida, branch por tarefa, squash merge, 1 aprovação + CI."
elif [ "$COMMITS" -gt 0 ] && [ "$(git tag | count)" -gt 0 ]; then
  echo "  Trunk + release branch: main para desenvolvimento, release/x.y para linha em produção, hotfix a partir da tag."
else
  echo "  Trunk em escala: merge queue, CODEOWNERS por path, checks por path, release train."
fi
echo
echo "Diagnóstico somente leitura — nada foi alterado."
