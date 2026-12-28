#!/usr/bin/env bash
# pre-push-check.sh — hook pre-push: barreiras baratas antes de publicar.
# Bloqueia push direto em branch protegida, WIP, segredo e blob gigante.
# Instalação: ./scripts/install-hooks.sh
# À mão, sem argumentos: confere os commits da branch atual que o remoto não tem.
# Escape consciente: ALLOW_MAIN_PUSH=1 git push ...
set -uo pipefail

PROTECTED='main master'
MAX_MB="${MAX_FILE_MB:-100}"
ALLOW_MAIN_PUSH="${ALLOW_MAIN_PUSH:-$(git config --get workflow.allowMainPush 2>/dev/null || echo 0)}"
case "$ALLOW_MAIN_PUSH" in
  1|true|yes|on|TRUE|True) ALLOW_MAIN_PUSH=1 ;;
  *) ALLOW_MAIN_PUSH=0 ;;
esac
FAIL=0
err() { printf '  ✗ %s\n' "$1" >&2; FAIL=$((FAIL+1)); }
warn() { printf '  ! %s\n' "$1" >&2; }
ok() { printf '  ✓ %s\n' "$1" >&2; }

ZERO='0000000000000000000000000000000000000000'

# O Git chama o hook com o remoto como argumento e manda as refs pela entrada.
# Sem argumento não há quem mande nada: monta a linha aqui, em vez de esperar.
refs() {
  if [ "$#" -gt 0 ]; then cat; return; fi
  local b; b=$(git branch --show-current)
  printf 'refs/heads/%s %s refs/heads/%s %s\n' "$b" "$(git rev-parse HEAD)" "$b" "$ZERO"
}
[ "$#" -gt 0 ] || ALLOW_MAIN_PUSH=1

while read -r LOCAL_REF LOCAL_SHA REMOTE_REF REMOTE_SHA; do
  [ -n "${LOCAL_REF:-}" ] || continue
  [ "$LOCAL_SHA" = "$ZERO" ] && continue   # deleção de branch

  echo "→ $LOCAL_REF" >&2

  # 1. Branch protegida
  BRANCH=${REMOTE_REF#refs/heads/}
  if [ "$REMOTE_REF" != "${REMOTE_REF#refs/heads/}" ]; then
    for p in $PROTECTED; do
      if [ "$BRANCH" = "$p" ] && [ "$ALLOW_MAIN_PUSH" != "1" ]; then
        err "push direto em '$p' bloqueado. Abra PR, ou libere com: git config workflow.allowMainPush true"
      fi
    done
  fi

  # 2. Intervalo de commits sendo enviado
  if [ "$REMOTE_SHA" = "$ZERO" ]; then
    RANGE="$LOCAL_SHA --not --remotes"
  else
    RANGE="$REMOTE_SHA..$LOCAL_SHA"
  fi
  # shellcheck disable=SC2086
  COMMITS=$(git log --format='%h %s' $RANGE 2>/dev/null || true)

  if [ -n "$COMMITS" ]; then
    WIP=$(printf '%s\n' "$COMMITS" | grep -Ei '^[0-9a-f]+ (wip|fixup!|squash!|temp|\.$)' || true)
    [ -n "$WIP" ] && err "commit de trabalho em progresso no push:"$'\n'"$(printf '%s' "$WIP" | sed 's/^/      /')"

    GENERIC=$(printf '%s\n' "$COMMITS" | awk '{ s = $0; sub(/^[0-9a-f]+ /, "", s); if (length(s) > 72) print }')
    [ -n "$GENERIC" ] && warn "assunto acima de 72 caracteres (não bloqueia)."
  fi

  # 3. Arquivos grandes no intervalo
  BIG=$(git rev-list --objects $RANGE 2>/dev/null \
    | git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' 2>/dev/null \
    | awk -v max="$MAX_MB" '/^blob/ && $3 > max*1048576 { printf "%.0f MB  %s\n", $3/1048576, $4 }' || true)
  [ -n "$BIG" ] && err "arquivo acima de ${MAX_MB} MB no push:"$'\n'"$(printf '%s' "$BIG" | sed 's/^/      /')"

  # 4. Segredo nos arquivos alterados
  FILES=$(git log --name-only --pretty=format: $RANGE 2>/dev/null | sed '/^$/d' | sort -u | grep -Ev '\.(lock|min\.js|map|snap)$' || true)
  if [ -n "$FILES" ]; then
    PAT='AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{20,}|github_pat_[A-Za-z0-9_]{20,}|sk-[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{10,}|-----BEGIN (RSA |EC |OPENSSH |PGP )?PRIVATE KEY-----|AIza[0-9A-Za-z_-]{35}'
    SECRETS=$(printf '%s\n' "$FILES" | while read -r f; do
      [ -f "$f" ] && grep -nIE "$PAT" "$f" 2>/dev/null | sed "s|^|$f:|"
    done || true)
    [ -n "$SECRETS" ] && err "possível credencial no push:"$'\n'"$(printf '%s' "$SECRETS" | head -10 | sed 's/^/      /')"
  fi

  [ "$FAIL" -eq 0 ] && ok "verificações locais passaram"
done < <(refs "$@")

if [ "$FAIL" -gt 0 ]; then
  printf '\nPush bloqueado (%d problema(s)). Rode ./scripts/git-doctor.sh para o diagnóstico completo.\n' "$FAIL" >&2
  printf 'Para ignorar de forma consciente: git push --no-verify (não recomendado).\n' >&2
  exit 1
fi

exit 0
