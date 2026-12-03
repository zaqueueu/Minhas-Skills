# Branches e integração

Referência para **Etapa 1 — Escolha do modelo por escala** da `SKILL.md`.

## Nome de branch

```text
<tipo>/<ticket>-<slug-curto>
feat/SEC-142-checkout-mfa
fix/318-webhook-retry
hotfix/1.4.1-token-expiry
release/1.5
```

Regras: minúsculas, hífen, sem acento, sem espaço, sem seu nome de usuário
(o Git já sabe quem você é). Branch longa viva é sinal de trabalho mal
decomposto, não de dedicação.

## Os quatro modelos

### 1. Trunk-based (padrão)

Uma única linha viva: `main`. Trabalho acontece em branches curtas — horas, no
máximo dois dias.

- Integração: squash merge, ou fast-forward se a branch tem um commit só.
- Feature incompleta entra atrás de feature flag, não de branch longa.
- Release: tag no `main` no momento do deploy.

**Escolha quando:** projeto solo, time pequeno, produto web com deploy contínuo,
sem versão suportada por cliente.

```bash
git switch -c feat/SEC-142-checkout-mfa
# commits pequenos, rebase diário em origin/main
git fetch origin && git rebase origin/main
git push -u origin HEAD
```

### 2. Trunk-based com PR

Mesmo modelo, com revisão obrigatória antes do merge.

- `main` protegida: PR obrigatório, checks obrigatórios, sem push direto.
- 1 aprovação para time pequeno; 2 para caminho crítico (auth, pagamento,
  migração).
- Squash merge com mensagem editada — o título do PR vira o commit.
- Tamanho alvo: menos de 400 linhas. Acima de 800, a revisão é teatral.

**Escolha quando:** 3 a 10 devs, ou qualquer projeto com mais de um
contribuidor humano.

### 3. Trunk + release branch

`main` é o desenvolvimento; `release/x.y` é o que está em produção para quem
não atualiza na hora.

- `release/x.y` nasce de `main` no congelamento.
- Correções vão para `release/x.y` e são **mergeadas de volta** em `main`.
- `hotfix/*` nasce da tag em produção, não de `main`.
- Tag sai da release branch.

**Escolha quando:** software distribuído, cliente enterprise, mobile com
aprovação de loja, contrato de suporte a versão antiga.

**Não escolha quando:** você não consegue nomear quem depende da versão antiga.

### 4. Trunk em escala (monorepo / org grande)

- Merge queue obrigatória: o merge testa contra o `main` atual, não contra o
  base do PR.
- `CODEOWNERS` por path; aprovação vem de quem é dono do diretório tocado.
- Checks por path (`paths:`) para não rodar 40 pipelines por PR.
- Release trains: corte periódico, não por demanda.
- LTS: branch por linha de suporte, com janela de manutenção declarada.

**Escolha quando:** mais de ~20 pessoas no mesmo repo, ou muitos serviços com
dependência compartilhada.

## Git flow: por que evitar

`develop` + `feature` + `release` + `hotfix` + `main` foi desenhado para
software com versão empacotada e release espaçado. Em produto web ele cria
duas linhas de verdade, merges eternos de volta e um `develop` que ninguém
consegue descrever.

Use só se o projeto já funciona assim e a migração custa mais do que o ganho.
Se for criar do zero, prefira trunk-based.

## Proteção de branch

Configuração mínima de `main` em qualquer projeto com mais de uma pessoa:

- Push direto bloqueado.
- PR obrigatório, com pelo menos 1 aprovação.
- Check obrigatório: build + testes.
- Aprovação de quem abriu o PR não conta.
- Histórico linear exigido (squash ou rebase), se o time combinar.
- Force push e deleção bloqueados.
- Assinatura de commit exigida apenas se o time já assina; caso contrário,
  vira atrito sem ganho real.

## Merge queue

Sem fila, dois PRs verdes separadamente quebram juntos. A fila resolve:

1. PR aprovado entra na fila.
2. O sistema cria uma branch temporária com o `main` atual + PR.
3. Roda os checks nessa combinação.
4. Passou, faz o merge; falhou, devolve para o autor.

Custo: latência de merge. Ganho: `main` para de quebrar por combinação.

## Monorepo

- `CODEOWNERS` mantém a revisão no time certo.
- Path filters evitam pipeline desnecessário.
- Partial clone e sparse-checkout reduzem o custo local:

```bash
git clone --filter=blob:none --sparse git@host:org/mono.git
cd mono && git sparse-checkout set apps/web libs/ui
```

- Merge queue e checks por path são pré-requisito, não luxo.

## Comparativo

| Critério | Trunk | Trunk+PR | Trunk+release | Escala |
| --- | --- | --- | --- | --- |
| Custo de processo | mínimo | baixo | médio | alto |
| Suporta versão antiga | não | não | sim | sim |
| Exige CI forte | não | sim | sim | sim + fila |
| Conflito de merge | raro | raro | recorrente na volta | tratado por fila |
| Ideal para | solo/protótipo | time pequeno | produto versionado | org/monorepo |
