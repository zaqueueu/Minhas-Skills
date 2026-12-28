# GitHub — vínculo, PR e automação

Referência para **Ativação** e para o modo GitHub da `SKILL.md`.

## Decidir o modo

| Pergunta | Resposta | Modo |
| --- | --- | --- |
| O trabalho precisa de backup fora da máquina? | sim | GitHub |
| Outra pessoa (ou outro agente) vai acessar? | sim | GitHub |
| Precisa de CI, PR ou release publicada? | sim | GitHub |
| É experimento descartável, código sensível ou não há conta? | não | Local |

A skill escolhe por esta tabela e não pergunta. O repositório nasce privado.

Modo local não é inferior: `git` funciona completo sem remoto. O que se perde é
backup e revisão externa.

## Autorização

```bash
gh auth status                 # quem está logado
gh auth login                  # escolhe HTTPS ou SSH, escopos repo + workflow
gh auth switch                 # alterna entre contas
```

Escopos usuais: `repo`, `workflow`, `read:org` (se o repo for de organização).
Para deletar repositório, `delete_repo` é necessário e deve ser concedido
conscientemente.

Verificação de SSH, quando o protocolo é SSH:

```bash
ssh -T git@github.com          # espera "successfully authenticated"
```

## Vincular um repositório existente

Criar o remoto, configurar `origin` e publicar o primeiro push:

```bash
gh repo create <nome> --source=. --remote=origin --push --private
# --public em vez de --private para repositório aberto
```

Equivalente manual, quando o repo já existe no GitHub:

```bash
git remote add origin git@github.com:<owner>/<repo>.git
git push -u origin main
```

Vincular a um repositório que já tem conteúdo (README inicial):

```bash
git remote add origin git@github.com:<owner>/<repo>.git
git fetch origin
git branch --set-upstream-to=origin/main main   # se as histórias divergirem
git pull --rebase origin main                   # ou --allow-unrelated-histories
```

Nunca combine `--allow-unrelated-histories` com pressa: inspecione o que veio.

## Primeiro push

Pré-requisitos: pelo menos um commit, mensagem válida, nenhum segredo.

```bash
git rev-list --count HEAD          # precisa ser > 0
bash <skill>/scripts/scan-secrets.sh
git push -u origin main
```

## PR

```bash
gh pr create --fill --base main            # usa commits para título e corpo
gh pr create --title "feat(x): ..." --body-file .github/pull_request_template.md
gh pr checks --watch                       # acompanha os checks
gh pr merge --squash --delete-branch       # integra e limpa
gh pr view --web                           # abre no navegador
```

Regras que valem no PR: um assunto, menos de 400 linhas, corpo com contexto,
decisão, risco e como testar.

## Proteção de branch

Hook local é contornável com `--no-verify`; proteção no servidor não é.

```bash
cat > /tmp/protection.json <<'EOF'
{
  "required_status_checks": { "strict": true, "contexts": ["ci"] },
  "enforce_admins": true,
  "required_pull_request_reviews": { "required_approving_review_count": 1 },
  "restrictions": null,
  "allow_force_pushes": false,
  "allow_deletions": false
}
EOF

gh api --method PUT "repos/{owner}/{repo}/branches/main/protection" \
  --input /tmp/protection.json
```

Conferir:

```bash
gh api "repos/{owner}/{repo}/branches/main/protection" --jq '.required_pull_request_reviews'
```

Merge queue em repositório grande: habilite em Settings → Branches ou via API de
rulesets. Sem fila, dois PRs verdes separados podem quebrar juntos.

## Release

```bash
git tag -s v1.4.0 -m "release 1.4.0"
git push origin v1.4.0
gh release create v1.4.0 --title "1.4.0" --generate-notes
```

`--generate-notes` produz um rascunho a partir de PRs e commits; revise antes de
publicar.

## Operações sensíveis

| Operação | Comando | Antes de rodar |
| --- | --- | --- |
| Tornar público | `gh repo edit --visibility public` | varrer histórico por segredo |
| Transferir | `gh api -X POST repos/{owner}/{repo}/transfer -f new_owner=<org>` | avisar colaboradores |
| Arquivar | `gh repo archive <owner>/<repo>` | confirmar que ninguém commita mais |
| Deletar | `gh repo delete <owner>/<repo> --yes` | backup com `git clone --mirror` |

Deletar repositório é irreversível e não tem reflog. Só com aprovação explícita
e backup espelhado.

## Multi-conta

Erro comum: push autenticando com a conta errada.

```bash
gh auth status                         # mostra todas as contas
gh auth switch --user <conta>
git remote -v                          # confirme owner/repo
git config user.email                  # confirme identidade do commit
```

Por repositório, a identidade pode ser local:

```bash
git config user.name "Nome"
git config user.email "email@org.com"
```

## Voltar ao modo local

```bash
git remote remove origin     # exige aprovação; não apaga o repo no GitHub
```

O histórico remoto continua existindo; só o vínculo local some.
