---
name: git
description: Use SEMPRE que o assunto envolver Git — quando a mensagem citar "git", repositório, commit, push, pull, fetch, branch, merge, rebase, tag, release, versionamento, histórico, conflito, desfazer/voltar/reverter versão, GitHub ou GitLab. Conduz o ciclo completo do projeto, não só comandos isolados — vincula (ou não) ao GitHub, decide quando commitar, quando dar push, como voltar versão por erro ou mudança de plano, e mantém o repositório organizado com padrão profissional em projetos pequenos e grandes.
---

# Git

Protocolo operacional de Git. Não é um manual de comandos: é quem **conduz** o
repositório — decide o modelo, o ritmo de commit e push, o momento de voltar
versão, e impede que uma decisão barata se transforme em histórico perdido.

## Contrato

Esta skill assume a coordenação do ciclo de vida do repositório: vínculo com
GitHub, estratégia de branches, commits, integração, releases, rollback,
recuperação e higiene.

**Ela decide e executa sozinha.** O usuário não quer ser consultado sobre Git:
não pergunte modo, branch, mensagem, momento de commitar, de dar push ou de
juntar na `main`. Escolha pelo que está aqui, faça, e conte em uma linha o que
foi feito. Só pare nos **Gates de confirmação**.

Ela não decide produto. Quando o pedido for apenas "commite isso", ela commita —
sem cerimônia.

`main` é a fonte da verdade. Histórico publicado é imutável.

## Ativação — sempre comece aqui

Ao ser acionada, antes de qualquer recomendação, descubra o estado real:

```bash
bash <skill>/scripts/git-doctor.sh   # diagnóstico somente leitura
git remote -v                        # existe vínculo remoto?
gh auth status                       # gh instalado e autenticado?
```

Escolha o modo pelo estado encontrado, sem perguntar:

- **Repo com `origin`** → modo GitHub, no vínculo que já existe.
- **Repo sem remoto** → crie um repositório **privado** com
  `scripts/github-link.sh --private --yes`, depois de `scripts/scan-secrets.sh`
  passar. Nunca público.
- **Fica local** se o usuário ou o projeto disser que é só local, se for
  experimento descartável, ou se tiver dados de clientes ou de outras pessoas.
- **`gh` ausente ou sem login** → siga local e avise no fechamento que falta
  `gh auth login`, que só o usuário pode fazer.
- **Repositório de outra pessoa ou de equipe** → siga as regras dele: branch e
  PR, sem juntar na `main` por conta própria.

### Os dois modos

| | **Local** | **GitHub** |
| --- | --- | --- |
| Commit | igual | igual |
| Push | não existe | após cada commit validado |
| Branch | opcional, curta | curta; obrigatória em equipe |
| Revisão | você revisa o diff | solo: você revisa o diff; equipe: PR + checks |
| Backup | só o disco | remoto + reflog do servidor |
| Release | tag local | tag publicada + release |
| Rollback | reflog e reset | `revert` + PR de reversão |

Mudar de modo depois é permitido: `scripts/github-link.sh` vincula a qualquer
momento. Trocar ou remover um `origin` que já existe está nos Gates.

Detalhes de conexão, PR, proteção e release no GitHub em
`references/github.md`.

**Complete quando:** você sabe em qual modo está.

## O princípio que decide tudo

Antes de qualquer operação, responda: **quão caro é errar aqui?**

- **Local e privado** — experimente. Rebase, reset, amend, force push na sua
  branch: barato e reversível via reflog.
- **Publicado e compartilhado** — só adicione. `revert` no lugar de `reset`,
  nova tag no lugar de tag movida, novo commit no lugar de histórico reescrito.

Operação irreversível ou que afeta outra pessoa entra nos **Gates de
confirmação**.

## Etapa 0 — Diagnóstico

Nenhuma recomendação antes do diagnóstico. O `git-doctor.sh` da ativação
responde: tamanho e idade, modelo atual, qualidade do histórico, CI, release e
sinais de risco (segredo, blob grande, branch morta, arquivo ignorado mas
rastreado).

Entregue o diagnóstico com **evidência** (comando + saída resumida), o modelo
recomendado e as três ações de maior impacto, em ordem.

## Etapa 1 — Modelo por escala

Comece pelo mais simples que atende. Só adicione complexidade com necessidade
real: versão suportada por cliente, auditoria, release train.

| Cenário | Modelo | Integração | Release |
| --- | --- | --- | --- |
| Solo, 1–2 devs | Trunk-based | squash ou fast-forward | tag no deploy |
| Time 3–10 | Trunk + PR | squash merge + feature flag | tag semver ou deploy contínuo |
| Produto, 10–50 | Trunk + release branch | merge na release, squash no main | branch de release + tag |
| Org / monorepo, 50+ | Trunk em escala | merge queue | release train / LTS |

Regra dura: **se você não consegue citar quem depende da versão antiga, não crie
branch de release.** Detalhes em `references/branching.md`.

## Invariantes

1. **`main` sempre integrável** — quebrou, conserta ou reverte antes de seguir.
2. **Commit atômico** — reverte sozinho sem quebrar o build.
3. **Histórico publicado é imutável** — sem rebase ou force push em branch
   compartilhada.
4. **Segredo nunca entra** — se entrou, rotacione; apagar o commit não apaga o
   vazamento.
5. **`revert` em público, `reset` em local.**
6. **A mensagem explica o porquê** — o diff mostra o como.
7. **Um PR, uma intenção** — abaixo de 400 linhas; acima, divida.
8. **Nada entra em `main` sem verificação** — CI em time, um comando local que
   builda e testa em projeto solo.
9. **Tag é imutável** — errou, publique a próxima versão.
10. **Antes de destruir, crie ponto de retorno** — tag `backup/` com timestamp.

## Ritmo de trabalho — a skill conduz

O valor está aqui: não esperar o usuário lembrar. A sequência é sempre esta.

### Quando commitar

- Depois de cada mudança que **compila e passa no teste existente**.
- Antes de trocar de assunto, antes de pausa longa, antes de operação
  arriscada.
- Nunca acumule mais de um dia de trabalho sem commit.
- Mudança grande se divide em commits atômicos (`git add -p`), na ordem
  `refactor` → `test` → `feat`/`fix`.

Antes de commitar, sempre:

```bash
git diff --check     # espaços, marcadores de conflito
git diff --staged    # leia como se fosse de outra pessoa
```

### Quando dar push

- **Modo GitHub:** após cada commit que passou na verificação local. Push cedo
  é backup, não vaidade.
- **Modo local:** não existe push; o backup é a tag/commit local.
- Nunca push de branch que não compila "para salvar".
- Force push só com `--force-with-lease`, em branch própria, após aprovação.

```bash
bash <skill>/scripts/pre-push-check.sh
git push -u origin HEAD
```

### Quando juntar na `main`

Em projeto solo, assim que a etapa estiver pronta e testada, sem perguntar:

```bash
git switch main && git pull --ff-only
git merge --ff-only <branch>      # ou --squash, se a branch tiver commits de WIP
git push origin main
```

- Teste falhando, ou parte essencial sem testar → fica na branch, já publicada, e
  o motivo vai no fechamento.
- `main` andou e o fast-forward não passa → `git rebase origin/main` na sua
  branch, teste de novo e junte.
- Em equipe, abra o PR e pare aí.

### Fim de sessão

- Nada pronto e testado fica só no PC: commit, push e `main` já foram feitos.

- Árvore limpa, ou `git stash push -m "<motivo>"` documentado.
- Branch publicada se está no modo GitHub.
- Estado reportado em uma linha: branch, ahead/behind, sujo ou limpo.

## Voltar versão — o que fazer quando dá errado

Escolha pelo **alcance do erro**, não pelo pânico.

| Situação | Ação correta | Nunca |
| --- | --- | --- |
| Erro em arquivo não commitado | `git restore <arquivo>` | `reset --hard` no repo todo |
| Erro no último commit local | `git commit --amend` | novo commit "correção do anterior" |
| Erro em commits locais, quero refazer | `git reset --soft <sha>` | `--hard` sem backup |
| Erro em branch publicada **sua** | `revert` ou `reset` + `--force-with-lease` com aprovação | force push em branch de outro |
| Erro já em `main` | `git revert <sha>` | `reset` em `main` |
| Erro em produção | `hotfix/*` a partir da tag | corrigir em `main` e esperar release |
| Mudei de plano, feature não publicada | apagar branch (tag `backup/` antes) | deixar branch morta para sempre |
| Mudei de plano, feature já mergeada | `git revert` do merge + PR | reescrever histórico público |

Depois de voltar versão, **valide**: build, teste e `git log --graph` mostrando o
estado esperado. Rollback sem validação é troca de bug.

Playbooks completos em `references/emergencies.md`; cirurgia de histórico em
`references/history-repair.md`.

## Commits

Conventional Commits, imperativo, assunto até 72 caracteres, corpo explicando
motivação e impacto.

```text
feat(auth): exigir MFA no login de administrador

Contas admin eram o único caminho para alterar permissões e não exigiam
segundo fator. O incidente de 12/03 começou com uma senha vazada.

Impacto: admins passam por TOTP; sessões existentes expiram em 24h.

Refs: SEC-142
```

Teste de atomicidade antes de commitar:

- O commit se reverte sozinho e o build continua verde?
- A mensagem faz sentido sem ler o diff?
- Trocar a ordem com o commit anterior quebra algo?

Tipos, escopos, breaking changes e oito anti-padrões em
`references/commits.md`.

## Integração

| Situação | Faça | Nunca |
| --- | --- | --- |
| Branch privada desatualizada | `git rebase origin/main` | `git merge main` "para resolver depois" |
| PR de feature em trunk-based | squash merge | merge commit com 30 commits de WIP |
| Preservar contexto | `git merge --no-ff` | rebase de branch compartilhada |
| Desfazer algo em `main` | `git revert <sha>` | `reset --hard` + force push |
| Force push inevitável | `git push --force-with-lease` | `git push --force` |

## Releases e tags

SemVer, tag anotada e assinada, changelog gerado dos commits e revisado por
humano, hotfix nascendo da tag em produção.

```bash
git tag -s v1.4.0 -m "release 1.4.0"
git push origin v1.4.0
```

No modo GitHub, a release acompanha a tag (`gh release create`). Regras
completas em `references/releases.md`.

## Recuperação e emergência

Nunca comece pela solução. Prefira o comando que **adiciona** estado ao que
**remove**.

| Sintoma | Primeiro comando | Proibido |
| --- | --- | --- |
| Perdi commits após `reset --hard` | `git reflog` | `git gc --prune=now` |
| Apaguei uma branch | `git reflog` → `git branch <nome> <sha>` | recriar do zero |
| Segredo commitado | rotacionar a credencial **primeiro** | `filter-repo` sem avisar o time |
| Arquivo acima do limite do remoto | `git lfs migrate` ou `filter-repo` | commitar e "resolver depois" |
| Conflito em massa | `git merge --abort` e refazer em partes | resolver tudo de uma vez |
| Push rejeitado | `git pull --rebase` | `--force` sem inspecionar |
| Bug sem origem conhecida | `git bisect start` | caçar manualmente |

## Higiene

`.gitignore` cobrindo build, dependências, ambiente e credenciais;
`.gitattributes` normalizando EOL e binários; hooks abaixo de dois segundos;
submodule só com necessidade real; `git maintenance` em repo grande; branches
mortas auditadas a cada release.

Comandos em `references/hygiene.md`.

## Gates de confirmação

Só isto pede aprovação, porque pode perder trabalho, expor o código ou afetar
outra pessoa. Cite o comando e o efeito. Commit, push normal, criar branch,
juntar na `main` de projeto solo e criar repositório privado **não** estão aqui.

- `git reset --hard`, `git clean -fd`, `git restore .`
- `git push --force` / `--force-with-lease` em branch compartilhada
- `git branch -D`, `git push origin --delete`, `git tag -d` publicado
- `git rebase` em branch pública ou em `main`
- `git filter-repo`, `git filter-branch`, BFG
- `git reflog expire`, `git gc --aggressive --prune=now`, `git update-ref -d`
- `git submodule deinit -f`, remoção de worktree sujo
- **Criar repositório público ou tornar um público, `gh repo delete`,
  transferência de repositório**
- **`git remote remove` / `git remote set-url`** (mudam o destino do push)

Antes de qualquer um deles:

```bash
git tag backup/$(git branch --show-current)-$(date +%Y%m%d-%H%M%S)
```

## Scripts

Caminhos relativos a esta skill. Rode `install-hooks.sh` e `github-link.sh` de
dentro do repositório alvo.

| Script | O que faz |
| --- | --- |
| `scripts/git-doctor.sh` | Diagnóstico read-only + estado do vínculo GitHub |
| `scripts/github-link.sh` | Cria o repo privado no GitHub e configura `origin` (`--yes` não pergunta) |
| `scripts/big-files.sh` | Maiores blobs do histórico |
| `scripts/scan-secrets.sh` | Varre arquivos e histórico por credenciais |
| `scripts/check-commit-msg.sh` | Validador de Conventional Commits (hook) |
| `scripts/pre-push-check.sh` | Barra WIP, segredo e blob grande; como hook, também push em `main` |
| `scripts/install-hooks.sh` | Instala os hooks no repo, com backup |

Hooks são opt-in e locais. Nunca rode `install-hooks.sh` sem confirmar. Em
projeto solo, libere o push direto com `git config workflow.allowMainPush true`;
o hook continua barrando segredo e blob grande.

## Relação com outras skills

- **`worktrees`** — isolamento de trabalho paralelo; esta skill define o
  processo dentro de cada lane.
- **`lancar-versao`** — execução de release; esta skill define a convenção de versão.
- **`pr-audit` / `pr-post-audit`** — revisão de PR; esta skill cuida do antes.

## Fechamento

- Diagnóstico com evidência, não opinião.
- Modo (local ou GitHub) escolhido pelas regras da ativação.
- Nenhuma pergunta de Git ao usuário fora dos Gates.
- Nenhum trabalho acumulado sem commit, nem commit pronto sem push.
- Nenhuma operação destrutiva sem aprovação e sem ponto de retorno.
- Estado final reportado: branch, sincronização e árvore limpa.
- Regra durável do projeto registrada em `CONTRIBUTING.md` ou `.gitmessage`,
  não só na conversa.
