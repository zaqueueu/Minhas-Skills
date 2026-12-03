#!/usr/bin/env bash
# github-link.sh — vincula o repositório atual ao GitHub, com confirmação.
# Uso: ./scripts/github-link.sh [--private|--public] [--name <nome>] [--yes] [--dry-run]
# Não altera configuração global do Git: apenas cria 'origin' neste repositório.
set -uo pipefail

VIS=""
NAME=""
ASSUME_YES=0
DRY=0

while [ $# -gt 0 ]; do
  case "$1" in
    --private|--public) VIS="${1#--}" ;;
    --name) shift; NAME="${1:-}" ;;
    --yes|-y) ASSUME_YES=1 ;;
    --dry-run) DRY=1 ;;
    -h|--help) sed -n '2,5p' "$0"; exit 0 ;;
    *) echo "opção desconhecida: $1" >&2; exit 2 ;;
  esac
  shift
done

die() { echo "ERRO: $1" >&2; exit 1; }
step() { printf '\n== %s\n' "$1"; }

ROOT=$(git rev-parse --show-toplevel 2>/dev/null) || die "não está dentro de um repositório Git."
cd "$ROOT" || die "não foi possível entrar em $ROOT"

step "1. Pré-requisitos"
command -v gh >/dev/null 2>&1 || die "gh (GitHub CLI) não instalado. Instale e rode 'gh auth login'."
if ! gh auth status >/dev/null 2>&1; then
  die "gh sem autenticação. Rode 'gh auth login' primeiro."
fi
ACCOUNT=$(gh auth status 2>&1 | sed -n 's/.*account \([^ ]*\).*/\1/p' | head -1)
echo "  conta: ${ACCOUNT:-?}"
echo "  repo:  $ROOT"

COMMITS=$(git rev-list --count HEAD 2>/dev/null || echo 0)
[ "$COMMITS" -gt 0 ] || die "o repositório não tem commits. Commite antes de vincular."

step "2. Remoto atual"
EXISTING=$(git remote get-url origin 2>/dev/null || true)
if [ -n "$EXISTING" ]; then
  echo "  origin já configurado: $EXISTING"
  echo "  Nada a fazer. Para trocar, use: git remote set-url origin <url>"
  exit 0
fi
echo "  sem origin"

step "3. Configuração"
[ -n "$NAME" ] || NAME=$(basename "$ROOT" | tr '[:upper:] ' '[:lower:]-')
[ -n "$VIS" ] || VIS="private"

echo "  nome:       $NAME"
echo "  visibilidade: $VIS"
echo "  branch:     $(git branch --show-current)"

if [ "$DRY" -eq 1 ]; then
  echo
  echo "DRY-RUN: seria executado:"
  echo "  gh repo create \"$NAME\" --source=. --remote=origin --push --$VIS"
  exit 0
fi

if [ "$ASSUME_YES" -eq 0 ]; then
  printf '\nCriar repositório %s "%s" e publicar esta branch? [s/N] ' "$VIS" "$NAME"
  read -r ans
  case "$ans" in [sS]*) ;; *) echo "abortado"; exit 1 ;; esac
fi

step "4. Criando e publicando"
gh repo create "$NAME" --source=. --remote=origin --push --"$VIS" || die "gh repo create falhou."

step "5. Resultado"
git remote -v
echo
echo "Vinculado. Próximos passos:"
echo "  - push normal:  git push"
echo "  - abrir PR:     gh pr create --fill"
echo "  - proteção:     ver references/github.md"
