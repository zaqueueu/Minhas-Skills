# Cirurgia de histórico

Referência para reescrever, desfazer e recuperar sem perder trabalho.

## Regra de ouro

| Onde o commit está | Pode reescrever? | Ferramenta |
| --- | --- | --- |
| Só na sua máquina | Sim | `rebase`, `commit --amend`, `reset` |
| Sua branch no remoto, ninguém usa | Sim, com `--force-with-lease` | idem |
| Branch compartilhada ou `main` | Não | `revert` |
| Tag publicada | Não | nova versão |

Reescrever o que outra pessoa tem puxado transforma o próximo `pull` dela em
conflito de árvore inteira. O custo recai sobre quem não causou o problema.

## Rebase interativo

```bash
git rebase -i origin/main
```

Ações, do topo ao fim:

| Ação | Efeito |
| --- | --- |
| `pick` | manter |
| `reword` | manter, trocar mensagem |
| `edit` | parar para alterar conteúdo |
| `squash` | juntar com o anterior, somando mensagens |
| `fixup` | juntar com o anterior, descartando a mensagem |
| `drop` | remover |
| `exec` | rodar comando (bom para rodar testes por commit) |

Fluxo de correção durante desenvolvimento:

```bash
git commit --fixup=<sha>              # ou --fixup=amend:<sha>
git rebase -i --autosquash origin/main
```

## Amend

```bash
git add <arquivo>
git commit --amend --no-edit   # mesmo conteúdo, mensagem preservada
git commit --amend             # abre o editor para a mensagem
```

Só em commit não publicado. Amend em commit já em `main` cria divergência com
todo mundo.

## Revert

```bash
git revert <sha>                       # commit novo que desfaz, com mensagem
git revert -m 1 <sha-do-merge>         # desfaz um merge, mantendo o primeiro pai
git revert --no-commit <sha1> <sha2>   # vários de uma vez
```

`revert` de merge é delicado: reverter e depois querer "des-reverter" exige
reverter o revert. Registre no corpo da mensagem por que o merge saiu.

## Reset

```bash
git reset --soft <sha>     # move o ponteiro, mantém index e arquivos
git reset --mixed <sha>    # move o ponteiro, desfaz o stage (padrão)
git reset --hard <sha>     # move o ponteiro e apaga alterações locais
```

Sequência segura para "quero refazer esses três commits":

```bash
git tag backup/$(date +%Y%m%d-%H%M%S)   # ponto de retorno
git reset --soft HEAD~3
git status                               # tudo ainda está no index
```

`--hard` descarta alterações não commitadas sem reflog. Confirme antes.

## Recuperação por reflog

O reflog registra o que o HEAD fez, mesmo em commits que "sumiram".

```bash
git reflog                            # lista com sha, ação e tempo
git reflog show <branch>
git branch recuperada <sha>           # recria a branch perdida
git reset --hard <sha>                # volta a branch atual
```

Caso clássico — `reset --hard` errado:

```bash
git reflog
# a1b2c3d HEAD@{1}: commit: feat: cancelamento parcial
git switch -c resgate a1b2c3d
```

Caso — branch deletada:

```bash
git reflog --date=iso | Select-String 'branch'   # PowerShell
git reflog --date=iso | grep branch              # bash
git branch <nome> <sha>
```

Reflog local expira em 90 dias por padrão (30 para commits inalcançáveis).
Quanto antes agir, maior a chance.

## Remover arquivo ou segredo do histórico

`filter-repo` é a ferramenta atual; `filter-branch` está desencorajado e BFG
continua útil e mais simples para remoção em massa.

```bash
pip install git-filter-repo

# remover um caminho de todo o histórico
git filter-repo --path secrets/ --invert-paths

# substituir um literal (token) em todo o histórico
echo 'ghp_xxxxxxxxxxxx==>REDACTED' > replacements.txt
git filter-repo --replace-text replacements.txt
```

Antes de rodar:

1. **Rotacione a credencial.** O segredo já vazou; removê-lo do histórico não o
   invalida.
2. Avise o time: todos precisam re-clonar (`filter-repo` remove o remoto
   original de propósito).
3. Faça backup: `git clone --mirror` antes.
4. Só então force push em todas as branches e tags.

```bash
git clone --mirror git@host:org/repo.git repo-backup.git
git filter-repo --path <alvo> --invert-paths
git remote add origin git@host:org/repo.git
git push --force --all && git push --force --tags
```

## Bisect

Encontra o commit que introduziu um comportamento.

```bash
git bisect start
git bisect bad                  # versão atual quebrada
git bisect good v1.3.0          # última boa conhecida
# a cada parada:
git bisect good | git bisect bad
git bisect reset                # ao terminar

# automatizado
git bisect run npm test
```

Com teste automatizado confiável, `bisect run` resolve em minutos o que a
inspeção manual não resolveria em horas.

## Histórico linear: custo e benefício

`git log --graph` legível vale muito em projeto pequeno e vale pouco em
monorepo com merge queue. Escolha uma política e registre:

- **Linear** (`rebase`/squash sempre): histórico simples, hashes instáveis
  durante a revisão.
- **Merge commits**: preserva contexto de PR, gráfico poluído.
- **Híbrido**: squash em feature, `--no-ff` em release e hotfix. É a escolha
  mais comum em time médio.
