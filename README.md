# Minhas Skills

Repositório das minhas skills para o Claude Code, todas em português.

Cada pasta é uma skill, com um `SKILL.md` dentro. O nome da pasta é o comando:
a pasta `git/` vira `/git`, a pasta `simplificar/` vira `/simplificar`, e assim
por diante. Também dá para pedir a tarefa em linguagem comum, sem digitar o
comando: cada skill descreve os pedidos que a acionam.

## As skills

| Comando | Para que serve |
| --- | --- |
| `/auditoria-seguranca` | Auditoria de segurança: vulnerabilidades, vazamento de segredos, injeção, cadeia de suprimentos |
| `/git` | Todo o ciclo do Git: commits, branches, push, merge, desfazer versões, GitHub |
| `/guia-web-moderna` | Boas práticas atuais de HTML, CSS e JS no navegador |
| `/humanizar` | Reescrever texto que parece escrito por IA |
| `/lancar-versao` | Cortar e publicar versões: número da versão, changelog, tag, release |
| `/mapa-do-codigo` | Mapear e documentar um repositório desconhecido |
| `/melhorar-arquitetura` | Achar oportunidades de refatoração e desacoplamento |
| `/mergear-dependencias` | Mergear os PRs de atualização de dependências do Dependabot |
| `/navegador` | Automatizar o navegador: abrir sites, preencher formulários, prints, testes |
| `/planejar-verificacao` | Planejar como provar que uma mudança funciona |
| `/pos-refatoracao` | Revisar o código depois de refatorações ou merges |
| `/refletir` | Analisar sessões passadas e sugerir novas skills e fluxos |
| `/resolver-auditoria` | Aplicar o que uma auditoria de PR ou issue aprovou e fechar os tickets |
| `/simplificar` | Simplificar código sem mudar o comportamento |
| `/worktrees` | Trabalhar em paralelo com Git worktrees isoladas |

## Como estão ligadas ao Claude Code

O Claude Code lê as skills em `~/.claude/skills`. Nesta máquina,
`~/.claude/skills` aponta para `~/.config/opencode/skills`, e lá dentro há uma
junção (link de pasta do Windows) para cada pasta deste repositório. Por isso,
qualquer edição feita aqui vale na hora no Claude Code, sem copiar nada.

## Adicionar uma skill nova

1. Crie a pasta aqui, com um `SKILL.md`. O campo `name:` do `SKILL.md` precisa
   ser igual ao nome da pasta.
2. Crie a junção na pasta de skills (no PowerShell):

   ```powershell
   New-Item -ItemType Junction -Path "$HOME\.config\opencode\skills\<nome>" -Target "G:\Meu Drive\Projetos GPT\skills\<nome>"
   ```

3. Reinicie a sessão do Claude Code para a skill nova carregar.

Para renomear uma skill, renomeie a pasta com `git mv`, ajuste o `name:` do
`SKILL.md` e refaça a junção com o nome novo (apague a junção antiga com
`cmd /c rmdir`, que remove só o link, não a pasta de destino).

## Dependências externas

| Skill | Precisa de |
| --- | --- |
| `navegador` | O programa `agent-browser`: `npm i -g agent-browser && agent-browser install` |
| `guia-web-moderna` | Node.js e acesso à rede (baixa o `modern-web-guidance` pelo `npx`) |
| `mapa-do-codigo` | Node.js (roda `scripts/codemap.mjs`) |
| `auditoria-seguranca` | `rg` (ripgrep) para o script `security-surface.sh` |
| `git`, `resolver-auditoria`, `mergear-dependencias`, `lancar-versao` | `git` e o GitHub CLI (`gh`) autenticado |

Os nomes dos programas e pacotes (`agent-browser`, `modern-web-guidance`)
continuam em inglês porque são os nomes reais deles. O conteúdo que esses
programas devolvem também vem em inglês; as skills mandam ler normalmente e
responder em português.

## Origem

Estas skills partiram do repositório público de skills do Fabio Akita e foram
traduzidas e adaptadas para português. Algumas têm origem própria:

| Skill | Origem |
| --- | --- |
| `humanizar` | [blader/humanizer](https://github.com/blader/humanizer), licença MIT; exemplos e listas de palavras adaptados para português |
| `simplificar` | Adaptada da skill `code-simplification` de [Addy Osmani](https://github.com/addyosmani/agent-skills) |
| `navegador` | Ponto de entrada da CLI [agent-browser](https://www.npmjs.com/package/agent-browser) |
| `auditoria-seguranca` | Modelo de verificação adaptado de [cloudflare/security-audit-skill](https://github.com/cloudflare/security-audit-skill) (MIT) |

A pasta `guia-web-moderna/guides/` guarda os guias de referência da CLI
`modern-web-guidance` e continua em inglês: são material de consulta para o
Claude, com exemplos de código, e a própria CLI busca nesse acervo em inglês.

## Regras

O `.gitignore` bloqueia `.venv/`, `__pycache__/`, binários (`*.pdf`, imagens,
arquivos compactados) e arquivos com cara de credencial (`.env`, `*.key`,
`*token*`, `*secret*`). Este repositório é público: nada que pareça chave ou
token pode entrar aqui.

O `.gitattributes` força quebra de linha LF em todos os arquivos, para que os
scripts `.sh` funcionem no bash mesmo editados no Windows.
