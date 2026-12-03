#!/usr/bin/env bash
# check-commit-msg.sh — hook commit-msg: valida Conventional Commits.
# Instalação: ./scripts/install-hooks.sh
# Uso manual: ./scripts/check-commit-msg.sh .git/COMMIT_EDITMSG
set -uo pipefail

MSG_FILE="${1:-}"
[ -n "$MSG_FILE" ] && [ -f "$MSG_FILE" ] || { echo "uso: check-commit-msg.sh <arquivo-de-mensagem>" >&2; exit 2; }

fail() { printf '\n  ✗ %s\n\n' "$1" >&2; exit 1; }

# Ignora linhas de comentário do template e normaliza CRLF/BOM do Windows.
CLEAN=$(grep -v '^#' "$MSG_FILE" | tr -d '\r')
CLEAN=$(printf '%s\n' "$CLEAN" | sed '1s/^\xEF\xBB\xBF//')
SUBJECT=$(printf '%s\n' "$CLEAN" | awk 'NF {print; exit}')
SECOND=$(printf '%s\n' "$CLEAN" | sed -n '2p')

# Merge, revert automático e fixup passam direto.
case "$SUBJECT" in
  "Merge "*|"Revert "*|"fixup! "*|"squash! "*|"amend! "*) exit 0 ;;
esac

TYPES='feat|fix|refactor|perf|test|docs|build|ci|chore|style|revert'

[ -n "$SUBJECT" ] || fail "Mensagem vazia."

if ! printf '%s' "$SUBJECT" | grep -Eq "^($TYPES)(\([a-z0-9][a-z0-9/._-]*\))?!?: .+"; then
  cat >&2 <<EOF

  ✗ Formato inválido.

    esperado: <tipo>(<escopo opcional>): <assunto no imperativo>
    tipos:    $(printf '%s' "$TYPES" | tr '|' ' ')

    recebido: $SUBJECT
EOF
  exit 1
fi

LEN=${#SUBJECT}
[ "$LEN" -le 72 ] || fail "Assunto com $LEN caracteres (máximo 72). Detalhe vai no corpo."

case "$SUBJECT" in *.) fail "Assunto não termina com ponto." ;; esac

DESC=$(printf '%s' "$SUBJECT" | sed 's/^[^:]*: //' | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z].*//')
case "$DESC" in
  wip|temp|update|updates|changes|fix|test|teste|commit) fail "Assunto genérico ('$SUBJECT'). Descreva o que muda." ;;
esac

# Se há corpo, exige linha em branco entre assunto e corpo.
if [ -n "$(printf '%s' "$SECOND" | tr -d '[:space:]')" ]; then
  fail "Falta linha em branco entre assunto e corpo."
fi

exit 0
