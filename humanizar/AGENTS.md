# Guia para agentes

Este arquivo explica como mudar a skill Humanizar sem quebrar o pacote nem o prompt.

## O que este repositório contém

Humanizar é uma skill de agente escrita em Markdown. O `SKILL.md` é o prompt que os agentes leem. O repositório não tem etapa de build.

Mantenha a skill portátil. Não escreva instruções que a limitem a uma ou duas ferramentas de agente.

## Arquivos principais

- `SKILL.md` é a fonte da verdade e o único arquivo de skill do repositório. Ele tem metadados YAML portáteis, uma explicação de por que o texto de IA soa como soa e padrões numerados, agrupados em cinco seções e ordenados por força e frequência.
- `README.md` explica a instalação, o uso, os padrões e o histórico de versões.
- `.claude-plugin/plugin.json` descreve o plugin do Claude e aponta o carregador de skills dele para o `SKILL.md` da raiz.
- `.claude-plugin/marketplace.json` permite adicionar este repositório como um marketplace do Claude.
- `agents/openai.yaml` guarda o nome de exibição, a descrição curta e o prompt padrão para agentes compatíveis com a OpenAI.
- `scripts/validate-package.py` confere os arquivos do pacote e os valores compartilhados.

## Regras para mudanças

Mantenha o `SKILL.md` e o `README.md` em sincronia.

- **Padrões:** os padrões são numerados a partir de 1, sem buracos, dos mais fortes e frequentes para os mais fracos. Uma marca nova só ganha um padrão quando nenhum padrão existente já a cobre; prefira encaixá-la num padrão existente. Se você acrescentar, remover ou renumerar um padrão, atualize as tabelas do README, o título da seção de padrões do README ("Os N padrões") e toda referência com §. O validador tira a contagem dos títulos.
- **Versão:** mantenha a mesma versão no `SKILL.md` em `metadata.version`, na primeira entrada de versão do README e no `.claude-plugin/plugin.json`. Não acrescente um campo `version` no nível de cima da skill.
- **Compatibilidade:** mantenha as instruções de instalação e uso neutras entre agentes. Nomes como Claude Code, OpenCode e Codex são exemplos, não limites.
- **Histórico:** acrescente uma nota curta de versão no README para qualquer mudança de comportamento ou correção que não seja óbvia.
- **Checagens:** antes de publicar, rode `python3 scripts/validate-package.py`, `npx skills add . --list` e `claude plugin validate .`.

## Estilo de escrita

Use linguagem simples em comentários de código, prompts, documentação, descrições, mensagens de validação e relatórios de progresso.

- Comece pelo ponto principal.
- Use palavras comuns e voz ativa.
- Mantenha frases e parágrafos curtos.
- Use um único termo para a mesma coisa.
- Use "precisa" para requisitos.
- Use títulos, listas e tabelas quando ajudarem o leitor.
- Tire palavras repetidas ou desnecessárias.
- Limite siglas e explique termos técnicos.
- Evite dupla negação.
- Mantenha exatos os identificadores, comandos, caminhos, campos de schema, citações, expressões vigiadas e exemplos que definem comportamento.
- Mantenha o sentido técnico completo.

## Editando a skill

- Mantenha válidos os metadados YAML.
- Trate o prompt abaixo dos metadados como o produto.
- Prefira uma instrução curta e clara a mais uma exceção ou explicação repetida.
