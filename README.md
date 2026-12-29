# Minhas Skills

Tudo o que preciso para usar IA num computador novo: minhas skills em português,
a memória das IAs (ai-memory) e o acesso às memórias dos meus outros computadores
pelo OneDrive.

## Instalar num computador novo

Antes: instale o Claude Code (ou Codex, ou OpenCode) e abra-o uma vez, entre no
OneDrive com a minha conta e baixe este repositório com `git clone` (não como ZIP, que
não atualiza) para uma pasta definitiva, porque as skills ficam ligadas a ela. Depois,
na pasta do repositório, rode no PowerShell:

```powershell
powershell -ExecutionPolicy Bypass -File .\instalar.ps1
```

Não precisa de administrador, e pode rodar de novo sem duplicar nada. Também dá para
abrir o Claude Code na pasta e pedir "instale tudo". O instalador:

1. liga as skills ao Claude Code, ao Codex e ao OpenCode, sem trocar as que já existem;
2. baixa o Node.js para a pasta do usuário, se faltar;
3. instala e configura o ai-memory, se ainda não houver um. O que já existe é mantido;
4. liga a memória entre computadores e agenda o backup.

Para instalar só as skills, acrescente `-SemMemoria`.

## Manter as skills iguais em todos os computadores

Peça "atualiza minhas skills" ou use `/atualizar-skills`. Ao sair de um computador, ela
envia o que mudou para o GitHub; ao chegar no outro, recebe tudo e refaz os links.

No computador que ainda não tem essa skill, rode uma vez na pasta do repositório:

```powershell
git pull --ff-only; powershell -ExecutionPolicy Bypass -File .\instalar.ps1 -SemMemoria
```

## Memória entre computadores

Cada computador grava só em `OneDrive\Memoria-IA\<COMPUTADOR>` e lê as pastas dos
outros, então nada é sobrescrito. O backup é um script offline que roda a cada 30
minutos, quando algo mudou. Ficam as 6 cópias mais recentes e a última de cada um dos
14 dias mais recentes com backup.

Vão junto, em `arquivos\`, as notas do Claude e as conversas completas do Claude, do
Codex e do OpenCode, sem senhas nem chaves de acesso. Dali nada é apagado.

A memória chega à IA sem ninguém pedir: a cada pedido, um gancho (`lembrar`) procura
conversas relacionadas em todos os computadores e entrega os melhores trechos; ao abrir
um projeto, a IA recebe o que foi pedido nele por último em outro computador. O
instalador também liga a captura das respostas da IA, que o ai-memory deixa desligada.
O Codex pode pedir para aprovar os ganchos novos na primeira vez.

Uma IA da NVIDIA pode organizar as conversas em páginas. A chave fica no OneDrive,
travada com senha. Num computador novo, depois do instalador, rode isto numa janela do
PowerShell e digite a senha. Já começa a valer, sem reiniciar o Windows:

```powershell
node "$HOME\memoria-pcs\memoria-pcs.mjs" usar-chave
```

A leitura usa uma cópia local, somente leitura. A busca é por palavras, não por
significado. As cópias contêm conversas inteiras: a pasta `Memoria-IA` é particular e
nunca entra neste repositório. Os detalhes de uso estão em `memoria/SKILL.md`.

Cada pasta é uma skill, com um `SKILL.md` dentro. O nome da pasta é o comando:
a pasta `git/` vira `/git`, a pasta `simplificar/` vira `/simplificar`, e assim
por diante. Também dá para pedir a tarefa em linguagem comum, sem digitar o
comando: cada skill descreve os pedidos que a acionam.

## As skills

| Comando | Para que serve |
| --- | --- |
| `/atualizar-skills` | Deixar as skills iguais em todos os computadores, pelo GitHub |
| `/auditoria-seguranca` | Auditoria de segurança: vulnerabilidades, vazamento de segredos, injeção, cadeia de suprimentos |
| `/delegar` | Passar tarefas volumosas a um modelo gratuito no OpenCode, conferir e medir a economia de tokens |
| `/git` | Todo o ciclo do Git: commits, branches, push, merge, desfazer versões, GitHub |
| `/guia-web-moderna` | Boas práticas atuais de HTML, CSS e JS no navegador |
| `/humanizar` | Reescrever texto que parece escrito por IA |
| `/lancar-versao` | Cortar e publicar versões: número da versão, changelog, tag, release |
| `/mapa-do-codigo` | Mapear e documentar um repositório desconhecido |
| `/memoria` | Buscar na memória dos outros computadores e cuidar do backup no OneDrive |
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

O Claude Code lê as skills em `~/.claude/skills`. No computador principal,
`~/.claude/skills` aponta para `~/.config/opencode/skills`, e lá dentro há uma
junção (link de pasta do Windows) para cada pasta deste repositório. Por isso,
qualquer edição feita aqui vale na hora no Claude Code, sem copiar nada.

## Adicionar uma skill nova

1. Crie a pasta aqui, com um `SKILL.md`. O campo `name:` do `SKILL.md` precisa
   ser igual ao nome da pasta.
2. Rode o `instalar.ps1 -SemMemoria`, ou crie a junção na mão (no PowerShell):

   ```powershell
   New-Item -ItemType Junction -Path "$HOME\.config\opencode\skills\<nome>" -Target "G:\Meu Drive\Projetos GPT\skills\<nome>"
   ```

3. Reinicie a sessão do Claude Code para a skill nova carregar.

Para renomear uma skill, renomeie a pasta com `git mv`, ajuste o `name:` do
`SKILL.md` e rode o `instalar.ps1 -SemMemoria`: ele cria o link novo e tira o antigo.

## Dependências externas

| Skill | Precisa de |
| --- | --- |
| `navegador` | O programa `agent-browser`: `npm i -g agent-browser && agent-browser install` |
| `guia-web-moderna` | Node.js e acesso à rede (baixa o `modern-web-guidance` pelo `npx`) |
| `mapa-do-codigo` | Node.js (roda `scripts/codemap.mjs`) |
| `auditoria-seguranca` | `rg` (ripgrep) para o script `security-surface.sh` |
| `delegar` | Node.js 22 ou mais novo e o app do OpenCode, com uma conta gratuita ligada (só para o Claude Code) |
| `memoria` | Node.js 22.13 ou mais novo, ai-memory e OneDrive (o `instalar.ps1` cuida dos dois primeiros) |
| `atualizar-skills` | `git` e acesso ao GitHub |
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
