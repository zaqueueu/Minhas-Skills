#!/usr/bin/env bash
# big-files.sh — lista os maiores blobs do histórico (somente leitura).
# Uso: ./scripts/big-files.sh [quantidade]   (padrão: 20)
set -uo pipefail

N="${1:-20}"
case "$N" in ''|*[!0-9]*) echo "uso: big-files.sh [quantidade]" >&2; exit 2 ;; esac

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || {
  echo "ERRO: não é um repositório Git." >&2; exit 1; }

printf '%-10s %-12s %s\n' "TAMANHO" "OBJETO" "CAMINHO"
git rev-list --objects --all \
  | git cat-file --batch-check='%(objecttype) %(objectname) %(objectsize) %(rest)' 2>/dev/null \
  | awk -v n="$N" '/^blob/ {
      size = $3; path = "";
      for (i = 4; i <= NF; i++) path = path (i > 4 ? " " : "") $i;
      size_mb = size / 1048576;
      if (size_mb < 0.1) next;
      printf "%.2f MB|%s|%s\n", size_mb, $2, path;
    }' \
  | sort -t'|' -k1,1 -rn \
  | head -n "$N" \
  | awk -F'|' '{ printf "%-10s %-12s %s\n", $1, substr($2, 1, 11), $3 }'

cat <<'EOF'

Limites comuns de remoto:
  GitHub  — 100 MB por arquivo (bloqueia), warning acima de 50 MB
  GitLab  — 100 MB por arquivo em instalação padrão

Se o arquivo é necessário e binário, considere LFS:
  git lfs migrate import --include='<padrão>' --everything
Se não é necessário, remova do histórico:
  git filter-repo --path <caminho> --invert-paths
EOF
