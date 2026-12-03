# Playbooks de emergência

Cada playbook segue a mesma ordem: **sintoma → contenção → correção →
validação → prevenção**. Nunca pule a contenção: corrigir antes de parar o
sangramento costuma piorar o estrago.

Regra transversal: antes de qualquer passo destrutivo,

```bash
git tag backup/$(git branch --show-current)-$(date +%Y%m%d-%H%M%S)
```

---

## 1. Commitei um segredo

**Sintoma:** chave, token, senha ou `.env` entrou em um commit — com ou sem push.

**Contenção:**

1. **Rotacione a credencial agora.** Isso não é opcional e não depende do Git.
   Considere o valor vazado no instante em que foi commitado.
2. Identifique o alcance:

```bash
git log --all -p -S 'ghp_' --oneline        # por literal
git log --all --oneline -- '*.env' '.env*'
```

**Correção:**

- Commit local, sem push:

```bash
git rm --cached .env
printf '\n.env\n' >> .gitignore
git commit --amend --no-edit
```

- Já publicado:

```bash
git revert <sha>                 # tira do estado atual; mantém no histórico
```

`revert` não apaga o histórico. Se a exposição importa (repo público ou
credencial com escopo amplo), é preciso reescrever — ver
`history-repair.md` → *Remover arquivo ou segredo do histórico*, com aviso ao
time e re-clone obrigatório.

**Validação:**

```bash
git log --all --oneline -- '*.env'
git grep -n 'ghp_' $(git rev-list --all) -- | head
```

**Prevenção:** `scripts/scan-secrets.sh` no pre-push, secret scanning no
servidor, `.gitignore` com padrões de credencial desde o primeiro commit.

---

## 2. Force push apagou trabalho de outra pessoa

**Sintoma:** alguém puxa a branch e os commits dela não existem mais.

**Contenção:** peça para ninguém rodar `fetch`/`pull`/`gc` até o resgate.

**Correção:**

```bash
# no clone de quem perdeu, o reflog ainda tem os commits
git reflog --date=iso
git switch -c resgate <sha-do-commit-perdido>

# ou, se o reflog já foi limpo e existe cópia em outra máquina
git fetch <outro-remoto-ou-caminho> <branch>
```

Depois, reintegre por PR normal. Não refaça force push para "consertar".

**Validação:** `git log --graph --all --oneline` mostra a branch resgatada
conectada.

**Prevenção:** `--force-with-lease` sempre; branch protegida com force push
bloqueado.

---

## 3. `reset --hard` levou meu trabalho

**Sintoma:** commits e/ou alterações desapareceram.

**Correção:**

```bash
git reflog
# encontre o HEAD anterior
git switch -c resgate HEAD@{2}
# ou, se quer voltar a branch atual
git reset --hard HEAD@{2}
```

Alterações **não commitadas** não têm reflog. Ainda podem estar no índice ou em
objetos órfãos:

```bash
git fsck --lost-found
git show $(git fsck --unreachable | awk '/blob/ {print $3}' | head -1)
```

**Prevenção:** `git stash push -m "wip"` antes de operações arriscadas; commit
frequente em branch descartável.

---

## 4. Apaguei uma branch

**Sintoma:** `git branch -D feat/x` e a branch sumiu.

**Correção:**

```bash
git reflog --date=iso | grep -i 'feat/x\|checkout'
git branch feat/x <sha>
```

Se a branch existia só no remoto e foi deletada lá:

```bash
git fetch origin
git reflog --all | grep <sha-curto>
git switch -c feat/x <sha>
```

O servidor pode manter o commit acessível por um tempo; muitos provedores
expõem a URL do PR fechado com os commits.

**Prevenção:** prefira `git branch -d` (recusa se não mergeada); `-D` só com
confirmação.

---

## 5. Merge com dezenas de conflitos

**Sintoma:** `git merge` ou `rebase` deixou 30 arquivos em conflito.

**Contenção:**

```bash
git merge --abort       # ou: git rebase --abort
```

**Correção:** refaça em partes menores.

1. Atualize a base e resolva antes de trazer seu trabalho:

```bash
git switch main && git pull --ff-only
git switch feat/x
git rebase origin/main          # se a branch é privada
```

2. Se o conflito é estrutural (dois refactors no mesmo arquivo), combine com o
   autor antes de resolver no braço.

3. Habilite `rerere` para não resolver o mesmo conflito duas vezes:

```bash
git config --global rerere.enabled true
```

**Validação:** teste e build depois de resolver — conflito resolvido sem
compilar não é conflito resolvido.

**Prevenção:** branch curta, rebase diário, PR pequeno.

---

## 6. Push rejeitado (non-fast-forward)

**Sintoma:** `! [rejected] ... fetch first`.

**Diagnóstico, sempre antes de agir:**

```bash
git fetch origin
git log --oneline HEAD..origin/main        # o que o remoto tem que eu não tenho
git log --oneline origin/main..HEAD        # o que eu tenho que o remoto não tem
```

**Decisão:**

- Só o remoto avançou → `git pull --rebase` (ou `--ff-only` se não há trabalho
  local).
- Só eu tenho commits → `git push` normal.
- Ambos divergiram em branch privada → `git pull --rebase`, resolver, push.
- Ambos divergiram em branch compartilhada → **merge**, nunca rebase.

**Proibido:** `git push --force` para "resolver" sem inspecionar os dois lados.

---

## 7. Commitei na branch errada

**Sintoma:** commit foi para `main` (ou para outra feature) por engano.

**Correção (ainda local):**

```bash
git switch -c feat/correta      # leva o commit junto
git switch main
git reset --hard HEAD~1         # exige confirmação
```

**Correção (já no remoto, protegida):**

```bash
git revert <sha>                # desfaz o efeito no main
git switch -c feat/correta <sha>
# reaplica como PR
```

Se o commit entrou em `main` com outros commits em cima, `revert` é o caminho
seguro; `reset` exigiria force push em `main`, que está fora de questão.

---

## 8. Arquivo grande rejeitado no push

**Sintoma:** `remote: error: File X is 180.00 MB; this exceeds GitHub's file size limit of 100.00 MB`.

**Correção, se o commit é o último e não publicado:**

```bash
git rm --cached <arquivo>
printf '\n<arquivo>\n' >> .gitignore
git lfs track '<padrão>'
git add .gitattributes
git commit --amend --no-edit
```

**Se já está no histórico:**

```bash
git lfs migrate import --include='*.mp4' --everything
# ou remover o arquivo do histórico
git filter-repo --path <arquivo> --invert-paths
```

Depois, force push coordenado e re-clone do time.

**Prevenção:** `.gitattributes` com padrões de LFS definidos antes do primeiro
binário grande; hook de pre-push com limite de tamanho.

---

## 9. Repositório corrompido

**Sintoma:** `fatal: bad object`, `index file corrupt`, `unable to read tree`.

**Diagnóstico:**

```bash
git fsck --full
git status
```

**Correção progressiva — do menos invasivo ao mais:**

```bash
# índice corrompido
rm .git/index && git reset

# objeto faltando: buscar do remoto
git fetch --all --prune
git fsck --full

# clone de trabalho corrompido: re-clonar é mais barato que consertar
git clone git@host:org/repo.git repo-novo
# copie branches locais não publicadas via bundle antes de descartar
git bundle create backup.bundle --all
```

**Validação:** `git fsck --full` sem erros e `git log --all --oneline` completo.

---

## 10. Repositório ficou lento

**Sintoma:** comandos demoram segundos; `git status` arrasta.

**Diagnóstico:**

```bash
git count-objects -vH
./scripts/big-files.sh
git config --get core.fsmonitor
```

**Correção, em ordem de custo:**

```bash
git maintenance start                 # gc, commit-graph, prefetch agendados
git gc --prune=now                    # pontual; exige confirmação
```

Monorepo: partial clone, sparse-checkout, `core.fsmonitor=true`. Só considere
dividir o repositório depois de esgotar essas opções.

---

## 11. Perdi o remoto / troquei de URL

```bash
git remote -v
git remote set-url origin git@host:org/repo.git
git fetch --all --prune
git branch -u origin/main            # restabelece upstream
```

---

## 12. Preciso desfazer um merge já publicado

```bash
git revert -m 1 <sha-do-merge>
```

`-m 1` mantém o primeiro pai (a branch de destino). O corpo do revert precisa
dizer qual merge caiu e por quê.

Se depois o mesmo merge precisar voltar, reverta o revert — reaplicar o merge
original não funciona, porque o Git considera os commits já presentes.
