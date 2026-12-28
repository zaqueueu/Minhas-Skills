---
name: delegar
description: Passa tarefas simples e volumosas para um modelo gratuito no OpenCode, confere o resultado e registra a economia de tokens. Use por conta própria antes de resumir arquivos longos ou de escrever texto repetitivo em muitos arquivos. Não use para ajuste pequeno, para o que um comando resolve, nem para o que exige julgamento. Aciona também com pedidos como "delega isso", "manda pro OpenCode", "economizar tokens", "quanto economizei?", "desliga a delegação".
---

# Delegar ao OpenCode

O Claude planeja, faz o que é difícil e confere. O OpenCode faz o volume. Esta skill é só
para o Claude Code: se você é outra IA, faça a tarefa você mesmo.

## Decidir

| Tarefa | Quem faz |
| --- | --- |
| Resumir ou extrair dados de arquivos com mais de 20 KB | OpenCode, com `--ler` |
| Escrever mais de umas 100 linhas de texto repetitivo (comentários, traduções, testes parecidos) | OpenCode |
| Renomear, trocar em massa ou achar algo que o `grep` acha | Claude, com um comando |
| Ajuste de poucas linhas | Claude |
| Bug, arquitetura, segurança, regra de negócio | Claude |

Delegue **antes** de ler os arquivos: se o Claude já leu, quase não há economia. Na dúvida,
faça você mesmo: em tarefa pequena, delegar gasta mais.

Nunca vão para o OpenCode: senhas, chaves, dados pessoais e nada do projeto finan. O
script barra os casos que reconhece, mas quem decide é você. Só use
`--liberado-pelo-usuario` se o usuário liberou aquela tarefa nesta conversa.

## Mandar

Antes, diga ao usuário em uma linha o que vai, o modelo, o custo e para onde os dados vão
(`modelos` lista isso). Só há modelos gratuitos na lista. Pago ou fora dela, só se o usuário aprovar.

```bash
node ~/.claude/skills/delegar/delegar.mjs mandar --pasta "<projeto>" --arquivos "src/**/*.js" --conferir "<comando de teste>" "<instrução>"
```

Repita `--arquivos` para mais de um padrão. Leva de 10 a 90 segundos.
A instrução precisa se bastar: o que fazer, o que não mexer e, se ajudar, um exemplo do
resultado. O OpenCode não vê esta conversa, não tem terminal e só enxerga os arquivos listados.

## Conferir

O resultado já volta aplicado na pasta, com um trecho das mudanças e o resultado do
`--conferir`. Olhe o trecho e o teste; não releia os arquivos inteiros. Sem um teste que pegue
erro, revise todas as mudanças. Num resumo, o script confere se os números estão nas linhas
citadas; o sentido é com você: abra com um só `sed -n` as linhas do que for importante.

- Ficou ruim: `devolver <id> "<o que está errado>"`, uma vez só.
- Falhou de novo: `desfazer <id>` e faça você mesmo. Não reescreva o pedido para tentar outra vez.
- Acabou a cota gratuita (umas 250 chamadas por dia, somando o uso do usuário; uma tarefa gasta
  umas 8): faça você mesmo, sem insistir.

Diga ao usuário o que foi delegado e como foi conferido.

## Medir e desligar

`medir` mostra as tarefas, os resultados e os tokens. `desligar` e `ligar` valem para todos os projetos.
