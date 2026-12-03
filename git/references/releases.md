# Releases, versões e tags

Referência para a seção **Releases e tags** da `SKILL.md`.

## SemVer

`MAJOR.MINOR.PATCH`, aplicado ao contrato público, não ao esforço:

| Mudança | Incremento |
| --- | --- |
| Quebra de compatibilidade | `MAJOR` |
| Funcionalidade nova compatível | `MINOR` |
| Correção compatível | `PATCH` |
| Pré-release | `1.4.0-rc.1`, `1.4.0-beta.2` |

Regras que evitam discussão:

- `0.y.z` é instável por definição: quebra pode subir `MINOR`.
- Em `1.0.0+`, quebra sempre sobe `MAJOR`, mesmo que "ninguém use".
- Build metadata (`+20261030`) não muda ordenação de versão.
- Nunca reaproveite número de versão. Publicou errado? `PATCH` novo.

## Derivação automática

Com Conventional Commits, a versão é consequência do histórico:

| Commits desde a última tag | Próxima versão |
| --- | --- |
| `fix:` apenas | `PATCH` |
| algum `feat:` | `MINOR` |
| algum `!` ou `BREAKING CHANGE:` | `MAJOR` |
| só `docs`/`chore`/`ci` | sem release (ou `PATCH` se o time publica tudo) |

```bash
# inspeção manual antes de deixar ferramenta decidir
git log --format='%s' v1.4.0..HEAD
git log --format='%s' v1.4.0..HEAD | grep -E '^(feat|fix)' | sort | uniq -c
```

## Tag

Sempre anotada. Assinada quando o time já tem chave configurada.

```bash
git tag -a v1.4.0 -m "release 1.4.0"
git tag -s v1.4.0 -m "release 1.4.0"      # assinada (GPG/SSH)
git push origin v1.4.0

git tag -n9                                 # lista com anotação
git verify-tag v1.4.0                       # verifica assinatura
```

Tag leve (`git tag v1.4.0`) serve para marcação pessoal, não para release:
não carrega autor, data nem mensagem.

Tag publicada é imutável. Se a tag aponta para o commit errado:

```bash
git tag -d v1.4.0
git push origin :refs/tags/v1.4.0     # exige aprovação: reescreve referência pública
git tag -s v1.4.1 -m "release 1.4.1"  # prefira publicar a próxima
```

## Changelog

Formato Keep a Changelog, gerado dos commits e revisado por humano:

```markdown
## [1.4.0] - 2026-10-30

### Added
- Cancelamento parcial de pedido (#318)

### Fixed
- Webhook não perde evento em retry (#322)

### Breaking
- `POST /orders` exige `Idempotency-Key` (SEC-142)
```

Geradores comuns: `git-cliff`, `standard-version`, `semantic-release`,
`changesets` (monorepo JS). O gerador escreve o rascunho; o humano corrige o
que o commit não explicou.

## Fluxo de release

```bash
# 1. main verde e sincronizada
git switch main && git pull --ff-only
git log --oneline v1.4.0..HEAD

# 2. validar
npm ci && npm test && npm run build

# 3. changelog
# 4. tag + push
git tag -s v1.5.0 -m "release 1.5.0"
git push origin v1.5.0

# 5. artefato publicado a partir da tag
```

Release sai **da tag**, nunca de uma branch que "estava parecida".

## Release branch

```bash
# congelamento
git switch -c release/1.5 main
git tag -s v1.5.0 -m "release 1.5.0"

# correção na linha 1.5
git switch release/1.5
git switch -c fix/1.5.1-webhook
# commit, PR contra release/1.5, merge
git tag -s v1.5.1 -m "release 1.5.1"

# não perder a correção no main
git switch main
git cherry-pick <sha>        # ou merge de release/1.5 em main
```

Regra: toda correção que sai em release volta para `main`. Sem isso, o bug
ressuscita na próxima release.

## Hotfix

Nasce da tag em produção, não de `main` — `main` pode ter mudanças que ainda
não foram validadas.

```bash
git switch -c hotfix/1.4.1 v1.4.0
# corrige, testa
git tag -s v1.4.1 -m "release 1.4.1"
git push origin v1.4.1
# merge de volta em main e na release branch, se existirem
```

## Pré-release

```bash
git tag -s v2.0.0-rc.1 -m "release candidate 1"
```

`-rc.N` ordena antes de `2.0.0`. Cada correção durante o RC gera novo número;
nunca mova a tag do RC.

## LTS

Quando existe contrato de suporte:

- Uma branch por linha: `lts/1.x`.
- Janela declarada: "1.x recebe correção de segurança até 2027-06".
- Só `fix` e `security` entram; `feat` não.
- Tag por correção, changelog próprio.

## Checklist antes de publicar

- [ ] `main` (ou release branch) verde no CI.
- [ ] Versão coerente com os commits desde a última tag.
- [ ] Changelog revisado, com breaking changes destacadas.
- [ ] Tag assinada e apontando para o commit validado.
- [ ] Artefato construído a partir da tag.
- [ ] Migração documentada, se houver mudança de schema ou contrato.
- [ ] Plano de rollback: versão anterior ainda instalável?
