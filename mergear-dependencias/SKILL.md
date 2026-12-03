---
name: mergear-dependencias
description: Mergeia rápido e com segurança os PRs de atualização de dependência do Dependabot ou de outros bots. Use só para PRs criados por bot que mexem apenas em dependências (Dependabot, atualizações de gem/npm/pip); qualquer coisa que toque código da aplicação, migrations, Dockerfiles ou configuração que não seja de dependência vai para o pr-audit. Aciona com pedidos como "mergear os PRs de dependência", "atualizar o dependabot", "subir as bumps".
---

# Mergear dependências

Use este fluxo para limpar os PRs rotineiros de atualização de dependência do
Dependabot sem quebrar o app e sem publicar por acidente mudanças locais sem
relação.

O caso comum é um conjunto de PRs de atualização de gems do Bundler/Ruby que só
mexem no `Gemfile.lock`. Prefira uma única atualização local consolidada do
lockfile a mergear cada branch do Dependabot uma por uma.

Em lote, nunca em série: vários PRs de atualização são uma única unidade de
trabalho. Consolide todos, resolva cada dependência para a versão compatível
mais nova (que pode ser mais nova do que a proposta por qualquer um dos PRs),
verifique o conjunto inteiro com uma única passada de testes/CI e corrija o que
aparecer em commits seguintes. Mergear e testar uma atualização de cada vez é
exatamente o vaivém de pipeline que esta skill existe para evitar.

## Resumo do caminho rápido

1. Examine o estado local do git e os PRs abertos.
2. Confirme que cada PR é só atualização de dependência.
3. Consolide todas as atualizações localmente com o gerenciador de pacotes,
   levando cada dependência para a versão mais nova que resolver, em vez do
   alvo exato do PR.
4. Rode uma vez as verificações equivalentes ao CI sobre o conjunto
   consolidado inteiro — nunca por atualização.
5. Commite só os arquivos pretendidos, com referências `Closes #N`.
6. Dê push, confirme que os PRs fecharam e espere o CI do GitHub.
7. Faça deploy só depois que o CI passar, e só se o usuário pediu deploy.

## Pré-condições e proteções

- Nunca commite mudanças locais sem relação. Se o `git status` mostrar
  arquivos como `.ai-jail`, examine e deixe-os fora do stage, a menos que o
  usuário peça explicitamente para incluí-los.
- Antes de commitar, examine:
  - `git status --short --branch`
  - `git diff --stat`
  - `git diff -- <arquivos pretendidos>`
  - `git log --oneline -10`
- Se o comando de deploy faz o build a partir da árvore de trabalho, guarde
  temporariamente no stash os arquivos locais sem relação que entrariam no
  contexto do build e restaure-os depois do deploy. Isso evita publicar
  configuração local de rascunho.
- Não rode formatadores automáticos amplos como correção para PRs de
  dependência. Se o lint falhar por estilo que já existia, prefira um pequeno
  ajuste de configuração ou uma correção pontual. Se um formatador automático
  mudar dezenas de arquivos, desfaça e restrinja a correção.
- Se algum PR mudar código da aplicação, migrations, arquivos Docker ou
  configuração que não seja claramente metadado de dependência, pare e faça uma
  revisão normal de PR.
- Feche o ciclo de todo PR que você NÃO consolidar. "Adiar", "encaminhar para
  o `pr-audit`" ou "recusar" é uma destinação, não um estado de repouso: antes
  de terminar, deixe esse PR num estado limpo e autoexplicativo na plataforma —
  publique um comentário dizendo por que não foi mergeado (atualização major,
  build falhando, mudanças que não são metadado, origem suspeita) e então
  **feche-o** ou **abra uma issue de acompanhamento** para o trabalho adiado e
  ligue as duas. Nunca deixe uma atualização recusada ou adiada aberta em
  silêncio com o build vermelho. Mencioná-la só no resumo final não é
  resolvê-la — quem ler a lista de PRs precisa ver a decisão ali. Uma
  atualização major adiada e entregue ao `pr-audit` precisa ter essa
  destinação concreta, não só uma nota.
- Piso de cadeia de suprimentos: antes de rodar a atualização, confirme que
  cada dependência atualizada vem do registro público padrão (rubygems.org,
  npm, pypi) com o nome, a versão e os checksums esperados. Trate fontes
  git/path, pacotes renomeados ou republicados, nomes parecidos com
  typosquatting ou novos hooks de instalação/build aparecendo na resolução
  como motivo para parar e auditar: entregue o PR ao `pr-audit`. O
  `bundler-audit` só aponta alertas conhecidos — uma atualização de lockfile
  bem formada para uma gem com cavalo de troia passa em toda checagem de
  formato de arquivo, e é exatamente para esse caso que este piso existe.

## Passo 1: examine os PRs abertos

Use o GitHub CLI:

```bash
gh pr list --state open \
  --json number,title,headRefName,baseRefName,author,labels,mergeStateStatus,isDraft,updatedAt,url
```

Para cada PR candidato:

```bash
gh pr diff <número> --name-only
gh pr view <número> --json commits,files,statusCheckRollup,mergeable,mergeStateStatus
```

Sinais de um PR rotineiro e seguro:

- o autor é `app/dependabot` ou `dependabot[bot]`
- a label inclui `dependencies`
- o título é uma atualização simples, por exemplo `Bump bootsnap from 1.24.5 to 1.24.6`
- os arquivos alterados são só metadados de dependência, geralmente o `Gemfile.lock`
- a atualização é patch/minor, a menos que o projeto já tenha aceitado a major
  e os testes sejam fortes o bastante

O CI da branch pode estar falhando porque o Dependabot atualizou um lockfile
parcial ou desatualizado e o modo congelado do Bundler o rejeita. Examine os
logs, mas não conclua que a atualização é ruim até que uma atualização local
consolidada falhe.

## Passo 2: consolide com o gerenciador de pacotes

Para gems do Bundler/Ruby, atualize juntas todas as gems com PR aberto, na
branch padrão atual. **Não** aplique apenas a versão exata do PR do
Dependabot. Trate o PR como um sinal de que a dependência precisa de atenção e
deixe o Bundler resolver a versão compatível mais nova dentro das restrições
atuais do `Gemfile`:

```bash
bundle update <gem_um> <gem_dois> ...
bundle check
```

Isso resolve os conflitos do lockfile e atualiza corretamente os checksums das
dependências transitivas. Pode atualizar pequenas dependências transitivas,
como o `msgpack` para o `bootsnap`; inclua essas no resumo final.

O objetivo é "a mais nova segura/resolvível", não "a versão proposta pelo PR".
Isso reduz o vaivém de pequenas atualizações repetidas depois. No Bundler,
`bundle update <gem>` normalmente significa a versão mais nova que o grafo de
dependências e as restrições atuais do Gemfile permitem.

Não afrouxe as restrições do `Gemfile`, não pule para uma nova versão major e
não faça mudanças na aplicação só para perseguir a última versão do upstream,
a menos que o usuário peça explicitamente. Se a verdadeira última versão do
upstream exigir mudar as restrições, pare e informe que a versão compatível
mais nova foi aplicada e o que seria preciso para ir além.

Não mergeie cada branch do Dependabot se houver vários PRs de lockfile abertos
e com chance de conflito. Um único commit consolidado com referências
`Closes #N` é mais rápido e gera um lockfile limpo.

## Passo 3: verifique localmente

Rode as verificações equivalentes ao CI seguindo as instruções do projeto.
Neste projeto Rails, o conjunto de comandos testado é:

```bash
bundle check
RAILS_ENV=test \
  ACTIVE_RECORD_ENCRYPTION_PRIMARY_KEY=0123456789abcdef0123456789abcdef \
  ACTIVE_RECORD_ENCRYPTION_DETERMINISTIC_KEY=abcdef0123456789abcdef0123456789 \
  ACTIVE_RECORD_ENCRYPTION_KEY_DERIVATION_SALT=0123456789abcdef0123456789abcdef \
  bin/rails db:test:prepare test
bin/rubocop -f github
bin/brakeman --no-pager
bin/bundler-audit
```

Rode as verificações independentes em paralelo quando possível, mas garanta
antes que o `bundle check` ou a instalação deu certo.

Se os testes falharem:

1. Reproduza localmente o subconjunto que falhou.
2. Descubra se a falha vem da mudança de dependência, do ambiente do CI ou de
   uma fragilidade de teste que já existia.
3. Faça só correções mínimas e robustas.
4. Rode de novo o teste focado e o conjunto completo de comandos equivalentes
   ao CI.
5. Corrija para frente. Faça entrar a atualização consolidada e depois os
   commits de reparo por cima — não desmonte o lote de volta em merges por PR.
   Se precisar isolar a dependência culpada para diagnosticar, faça isso numa
   worktree de rascunho e depois expresse o resultado dentro da mudança
   consolidada como uma versão fixada, um ajuste de restrição ou uma correção
   de código.

Padrões conhecidos de reforço do CI neste projeto:

- Testes que instanciam clientes de API precisam definir chaves de API falsas
  antes de construir o cliente e restaurar o valor original do `ENV` no
  teardown.
- Os jobs de teste do GitHub Actions precisam de variáveis de ambiente
  determinísticas para a criptografia do Active Record (os valores hex
  sequenciais acima são chaves de teste determinísticas, que não são de
  produção).
- Se o deploy com Docker faz o build a partir da árvore de trabalho, guarde no
  stash as mudanças locais do `.ai-jail`, para que a imagem bata com o código
  commitado.

## Passo 4: commit e push

Descubra primeiro a branch padrão e dê push nela — nunca suponha que é a
`master`:

```bash
gh repo view --json defaultBranchRef --jq .defaultBranchRef.name
```

O `Closes #N` só fecha o PR quando o commit entra na branch padrão; um push
fixo na `master` num repositório cuja padrão é a `main` deixa os PRs abertos e
aponta o acompanhamento do CI para uma branch que nunca recebeu o push.

Coloque no stage só os arquivos pretendidos, geralmente só o `Gemfile.lock`:

```bash
git add Gemfile.lock
git diff --cached --stat
git diff --cached
git commit -m "chore(deps): atualizar <gem_um> e <gem_dois>" -m "Closes #<pr1>. Closes #<pr2>."
git push origin <branch-padrão>
```

(Mantenha `Closes #N` em inglês: é a palavra-chave que o GitHub reconhece para
fechar o PR.)

Se você fez pequenas correções de reforço do CI/testes, coloque-as
explicitamente no stage num commit separado, com uma mensagem específica.
Mantenha as mudanças de dependência e de infraestrutura de teste fáceis de
auditar.

Depois do push:

```bash
gh pr list --state open --json number,title,url
gh run list --branch <branch-padrão> --limit 5 --json databaseId,status,conclusion,headSha,displayTitle,event,createdAt,url
gh run watch <id-da-execução-do-ci> --exit-status
```

Não faça deploy até que a execução de CI do push relevante passe, a menos que o
usuário aceite explicitamente esse risco.

## Passo 5: deploy, quando pedido

Use o comando de deploy do projeto. Neste projeto Rails:

```bash
bin/deploy
```

Se mudanças locais sem relação fossem entrar no contexto de build do Docker,
guarde-as temporariamente no stash e restaure depois. No zsh, não use uma
variável chamada `status`, porque ela é somente leitura. Use `deploy_rc`:

```bash
stash_created=0
if ! git diff --quiet -- .ai-jail; then
  git stash push -m opencode-temp-pr-bump-deploy -- .ai-jail
  stash_created=1
fi

bin/deploy
deploy_rc=$?

if [ "$stash_created" = 1 ]; then
  git stash pop
fi

exit "$deploy_rc"
```

Um `bin/deploy` bem-sucedido deve fazer o build, publicar a imagem `latest`,
reiniciar os serviços do Compose no servidor e mostrar o container do app
saudável, além do worker/fetcher no ar.

## Checklist da resposta final

Relate de forma concisa:

- números dos PRs fechados
- versões de dependências diretas e transitivas alteradas, avisando quando a
  versão final é mais nova do que a proposta no PR do Dependabot
- verificações locais rodadas e se passaram ou falharam
- resultado do CI do GitHub
- resultado do deploy e saúde dos serviços
- PRs que deliberadamente não foram consolidados, e por quê (origem suspeita,
  atualização major, testes falhando, arquivos que não são de dependência) — e
  o estado concreto em que cada um ficou: comentado + fechado, ou comentado +
  acompanhado na issue #N. Todo PR não consolidado precisa já estar num desses
  estados antes do relatório, nunca só descrito aqui enquanto continua aberto.
- quaisquer mudanças locais não commitadas que foram deixadas de propósito

Exemplo de nota final:

```md
Pronto.

- PRs #29 e #30 fechados.
- bootsnap 1.24.5 -> 1.24.7 (mais nova que o alvo do PR, 1.24.6), image_processing 2.0.1 -> 2.0.3, msgpack 1.8.0 -> 1.8.1.
- Testes locais, RuboCop, Brakeman e bundler-audit passaram.
- CI do GitHub passou.
- Deploy feito; o app está saudável, o worker e o fetcher de e-mail estão no ar.
- #31 adiado (atualização major do rmcp 2.0): comentado + fechado no PR, issue
  de acompanhamento #47.
- O `.ai-jail` continua com mudanças locais não commitadas e não foi mexido.
```
