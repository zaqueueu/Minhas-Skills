#!/usr/bin/env bash
# install-hooks.sh — instala commit-msg e pre-push como hooks locais.
# Faz backup de hooks existentes; não altera configuração global.
# Uso: ./scripts/install-hooks.sh [--yes]
set -uo pipefail

HERE=$(cd "$(dirname "$0")" && pwd)
REPO=$(git rev-parse --show-toplevel 2>/dev/null) || {
  echo "ERRO: execute dentro de um repositório Git." >&2; exit 1; }
HOOKS=$(git rev-parse --git-path hooks 2>/dev/null || echo "")
case "$HOOKS" in
  /*|[A-Za-z]:[\\/]*) ;;                    # caminho absoluto
  *) HOOKS="$REPO/$HOOKS" ;;               # relativo ao topo
esac
STAMP=$(date +%Y%m%d-%H%M%S)

if [ ! -d "$HOOKS" ]; then
  echo "ERRO: $HOOKS não existe (repo com hooksPath customizado?)." >&2
  echo "Ajuste 'core.hooksPath' ou instale manualmente." >&2
  exit 1
fi

CUSTOM=$(git config --get core.hooksPath || true)
if [ -n "$CUSTOM" ]; then
  echo "AVISO: core.hooksPath = $CUSTOM — instalar em .git/hooks não terá efeito." >&2
  printf 'Continuar mesmo assim? [s/N] ' >&2
  read -r ans; case "$ans" in [sS]*) ;; *) echo "abortado" >&2; exit 1 ;; esac
fi

if [ "${1:-}" != "--yes" ]; then
  cat <<EOF
Serão instalados em $HOOKS:
  commit-msg  ← check-commit-msg.sh  (formato da mensagem)
  pre-push    ← pre-push-check.sh    (push em main, WIP, segredo, blob grande)

Hooks existentes serão preservados como <nome>.bak-$STAMP.
Os hooks são locais e não versionados; cada clone precisa rodar este script.

Confirmar? [s/N]
EOF
  read -r ans
  case "$ans" in [sS]*) ;; *) echo "abortado" >&2; exit 1 ;; esac
fi

install_one() {
  local src="$1" name="$2"
  [ -f "$src" ] || { echo "ERRO: origem inexistente: $src" >&2; return 1; }
  if [ -e "$HOOKS/$name" ] && [ ! -L "$HOOKS/$name" ]; then
    mv "$HOOKS/$name" "$HOOKS/$name.bak-$STAMP"
    echo "  backup: $name.bak-$STAMP"
  fi
  [ -L "$HOOKS/$name" ] && rm -f "$HOOKS/$name"
  cp "$src" "$HOOKS/$name"
  chmod +x "$HOOKS/$name"
  echo "  instalado: $name"
}

install_one "$HERE/check-commit-msg.sh" commit-msg
install_one "$HERE/pre-push-check.sh" pre-push

cat <<EOF

Pronto. Teste sem risco:
  git commit --allow-empty -m "teste"          # deve falhar no formato
  git commit --allow-empty -m "chore: teste"   # deve passar

Desinstalar:
  rm -f "$HOOKS/commit-msg" "$HOOKS/pre-push"
  # restore dos backups, se houver: mv "$HOOKS/<nome>.bak-$STAMP" "$HOOKS/<nome>"
EOF
