# Commits

Referência para a seção **Commits** da `SKILL.md`.

## Anatomia da mensagem

```text
<tipo>(<escopo opcional>): <assunto no imperativo, ≤72 chars>

<corpo: por que, impacto, o que foi descartado — quebrado em 72 colunas>

<rodapé: refs, breaking change, co-autoria>
```

O assunto é um **título de changelog**, não um diário. O diff mostra o *como*; a
mensagem responde *por que isso precisou acontecer* e *o que muda para quem
consome*.

## Tipos

| Tipo | Usa quando | Exemplo de assunto |
| --- | --- | --- |
| `feat` | Comportamento novo visível ao usuário | `feat(orders): permitir cancelamento parcial` |
| `fix` | Correção de defeito | `fix(webhook): não perder evento em retry` |
| `refactor` | Muda estrutura sem mudar comportamento | `refactor(auth): extrair validação de token` |
| `perf` | Melhora mensurável de desempenho | `perf(query): eliminar N+1 na listagem` |
| `test` | Só testes | `test(orders): cobrir cancelamento parcial` |
| `docs` | Só documentação | `docs(readme): documentar variável de retry` |
| `build` | Build, dependências, artefato | `build(deps): subir vite para 6.1` |
| `ci` | Pipeline e automação | `ci: rodar testes em node 22` |
| `chore` | Manutenção sem efeito no produto | `chore: remover script morto` |
| `style` | Formatação, sem mudança semântica | `style: aplicar prettier` |
| `revert` | Reversão de commit anterior | `revert: "feat(orders): cancelamento parcial"` |

`style` e `chore` são os tipos que mais escondem commit grande. Se o diff tem
lógica, não é `chore`.

## Escopo

Use o módulo ou área afetada, em minúsculas, curto e estável: `auth`, `api`,
`billing`, `web`. Se precisa de dois escopos, provavelmente são dois commits.

Em monorepo, escopo é o pacote: `feat(ui/button): ...`.

## Breaking change

Quebra de contrato é sempre sinalizada, duas vezes:

```text
feat(api)!: exigir header de idempotência em POST /orders

BREAKING CHANGE: clientes sem Idempotency-Key recebem 400. A versão
anterior aceitava POST duplicado e criava dois pedidos.
```

O `!` aparece na leitura rápida e no changelog; o rodapé explica a migração.

## Corpo

Escreva quando o assunto não basta. Estrutura que funciona:

1. **Contexto** — qual problema ou risco existia.
2. **Decisão** — o que foi feito e por que essa opção.
3. **Impacto** — o que muda para usuário, operação ou time.
4. **Alternativas** — o que foi descartado e por quê (evita retrabalho futuro).

Se o corpo não acrescenta nada além de repetir o assunto, corte.

## Atomicidade

Um commit é atômico quando passa nos três testes:

1. **Reversão** — `git revert <sha>` deixa o projeto funcionando.
2. **Compreensão** — um leitor entende a intenção sem abrir o diff.
3. **Independência** — reordenar em relação ao commit vizinho não quebra nada.

Corolário prático: **um commit, uma razão**. Se você precisa de "e" no assunto,
são dois commits.

## Como dividir um diff grande

```bash
git add -p                     # hunk por hunk
git add -N <arquivo>           # rastrear intenção de arquivo novo
git reset -p                   # tirar hunk do stage
git stash push -p              # guardar parte
```

Ordem que funciona: `refactor` → `test` → `feat`/`fix`. Assim o teste novo
falha antes e passa depois, e o refactor fica reversível sozinho.

Depois de commitar em pedaços errados:

```bash
git commit --fixup=<sha>       # marca para juntar depois
git rebase -i --autosquash origin/main
```

## Anti-padrões

| Anti-padrão | Por que dói | Correção |
| --- | --- | --- |
| `WIP`, `.`, `fix`, `update` | Não responde "o que muda" | `--amend` antes do push |
| Feature + refactor + formatação juntos | Revisão impossível, bisect inútil | dividir com `add -p` |
| Commit que quebra o build | `main` deixa de ser confiável | CI obrigatório, squash antes do merge |
| Mensagem no passado ("added") | Quebra o padrão de changelog | imperativo: "add" |
| Referenciar ticket só no título | Título fica ilegível | `Refs:` no rodapé |
| Commitar arquivo gerado | Ruído e conflito eterno | `.gitignore` |
| "merge main into feat" repetido | Polui o histórico do PR | `rebase origin/main` |
| Assunto com 200 caracteres | Truncado em qualquer UI | ≤72, detalhe no corpo |

## Rodapé

```text
Refs: SEC-142
Closes: #318
Co-authored-by: Ana <ana@example.com>
```

`Closes` fecha issue automaticamente no GitHub. `Refs` só referencia.

## Verificação

Antes do push, uma checagem rápida do que você produziu:

```bash
git log --oneline origin/main..HEAD
git log --format='%s' origin/main..HEAD | awk 'length > 72 {print "longo:", $0}'
```

Se a lista mistura assuntos sem relação, ainda dá tempo de reorganizar:

```bash
git rebase -i origin/main
```

Depois do push em branch compartilhada, não reorganize mais.
