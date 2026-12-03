---
name: refletir
description: Revisa o trabalho recente, encontra padrões repetidos no fluxo de trabalho e sugere skills, agentes, comandos, mudanças de configuração ou playbooks reutilizáveis. Use quando o usuário pedir para aprender com sessões passadas, melhorar fluxos recorrentes ou identificar o que deveria virar instrução reutilizável para agentes. Aciona com pedidos como "aprender com as sessões passadas", "o que eu repito sempre?", "transformar meu fluxo em skill", "revisar meus padrões de trabalho".
---

# Refletir

Refletir é um fluxo exclusivo do orquestrador para aprender com trabalho
repetido. Ele olha para as sessões recentes, as notas do projeto e os recursos
de agente que já existem, e recomenda a menor melhoria útil: uma skill, um
agente personalizado, um comando, uma mudança de configuração, uma regra de
prompt, um playbook de documentação, ou nenhuma mudança.

O objetivo é identificar atritos que realmente se repetem e sugerir melhorias
práticas, com evidências.

## Quando usar

Use quando o usuário pedir para:

- rodar `/refletir` ou `/refletir <foco>`;
- aprender com sessões recentes ou fluxos repetidos;
- achar trabalho que ele continua fazendo à mão;
- melhorar a configuração do oh-my-opencode-slim com base no uso real, usando a skill do oh-my-opencode-slim;
- avaliar se um processo recorrente deveria virar um playbook reutilizável;
- transformar atrito repetido no fluxo num padrão futuro mais seguro.

Não use para trabalho comum de implementação, depuração pontual, revisão ampla
de arquitetura ou criação especulativa de agentes sem evidência do fluxo.

## Contrato principal

Esta skill precisa ser conservadora e guiada por evidências.

Comportamento obrigatório:

- examinar os recursos existentes antes de sugerir novos;
- preferir atritos recentes, repetidos e visíveis ao usuário a incidentes isolados;
- recomendar a menor forma útil;
- tratar "não criar nada" como um resultado bem-sucedido quando a evidência for fraca;
- perguntar antes de mudar prompts, skills, comandos, agentes, acesso a MCP ou configuração;
- evitar duplicar recursos existentes;
- explicar quando é preciso reiniciar após mudanças em configuração, prompt,
  agente, skill, MCP ou plugin do OpenCode.

## Fontes de evidência

Use as evidências disponíveis nesta ordem:

1. A conversa atual e as instruções explícitas do usuário.
2. Orientações e memórias locais do projeto, como `AGENTS.md`, `.opencode/`,
   `.slim/`, notas, checkpoints, arquivos de progresso de tarefas e codemaps.
3. Skills, comandos, agentes, substituições de prompt, permissões de MCP e
   configuração do oh-my-opencode-slim já existentes.
4. Logs recentes do OpenCode ou artefatos de sessão, se estiverem disponíveis e
   forem seguros de inspecionar.
5. Documentação externa, só quando um fluxo proposto depender de uma ferramenta
   ou biblioteca de terceiros cujo comportamento precise de confirmação.

Respeite os limites de privacidade e segurança. Não examine arquivos pessoais
sem relação, credenciais, mensagens privadas ou contas externas, a menos que o
usuário peça explicitamente e o fluxo exija.

## Fluxo

A skill pode ser acionada diretamente:

```text
/refletir
/refletir fluxo de release e verificações
```

Sem argumentos, revise o trabalho recente de forma ampla. Com argumentos, foque
a revisão naquela área do fluxo, sem deixar de verificar se algum recurso
existente já cobre o caso.

### 1. Faça o inventário dos recursos existentes

Antes de propor qualquer coisa, identifique o que já existe:

- skills embutidas e instaladas pelo usuário;
- agentes personalizados e suas orientações de `orchestratorPrompt`;
- comandos personalizados;
- substituições de prompt e arquivos de acréscimo;
- preset ativo do oh-my-opencode-slim, roteamento de modelos, skills e permissões de MCP;
- playbooks do projeto, documentação, codemaps e notas locais de fluxo.

Se um recurso existente já cobre o candidato, recomende estender ou usar esse
recurso em vez de criar algo quase igual.

### 2. Encontre padrões repetidos no fluxo

Procure sinais repetidos, como:

- a mesma sequência de comandos aparece em várias sessões;
- o usuário pede várias vezes o mesmo processo de revisão, configuração,
  release ou depuração;
- os mesmos passos manuais de pesquisa ou coleta de contexto se repetem;
- a mesma decisão de roteamento para um especialista é necessária de novo e de novo;
- a mesma regra específica do projeto é explicada de novo;
- falhas se repetem porque falta a um agente uma instrução estável, uma
  ferramenta ou um limite de permissão.

Bons candidatos costumam ter pelo menos duas ocorrências, entradas estáveis,
uma saída clara e uma condição de parada clara.

### 3. Pontue os candidatos

Para cada candidato, avalie:

- **Frequência:** quantas vezes aconteceu?
- **Custo:** desperdiça tempo, contexto, dinheiro ou atenção de forma relevante?
- **Risco:** uma execução inconsistente causa bugs, regressões, más decisões ou
  mudanças inseguras?
- **Estabilidade:** as entradas e a saída desejada são previsíveis?
- **Cobertura:** já existe um recurso que resolve bem?

Só recomende criar ou mudar recursos quando a confiança for alta.

### 4. Escolha a menor forma útil

Escolha a forma menos poderosa que resolva o problema repetido:

- **Regra de prompt/configuração:** uma pequena mudança de comportamento num agente existente.
- **Skill:** orientação de fluxo reutilizável para um tipo de tarefa.
- **Comando:** um gatilho manual repetível, com entradas estáveis.
- **Agente personalizado:** uma trilha de especialista distinta, com regras claras de delegação.
- **Mudança de permissão de MCP/ferramenta:** um ajuste de acesso seguro para um agente existente.
- **Playbook/documento do projeto:** orientação de processo legível por humanos,
  quando automatizar seria pesado demais.
- **Pular:** trabalho fraco, pontual, ambíguo, sensível ou já coberto.

Evite criar agentes personalizados quando uma regra de prompt ou uma skill
bastar. Evite skills quando um playbook curto do projeto bastar. Evite mudanças
de configuração quando o benefício não estiver claro.

### 5. Proponha antes de mudar

A menos que o usuário tenha pedido explicitamente uma edição específica,
apresente uma proposta curta antes de escrever arquivos ou mudar configuração:

```text
Encontrei 2 fluxos que se repetem com força e 1 candidato fraco.

Recomendado:
- Adicionar uma pequena regra de prompt do orquestrador para <fluxo> porque <evidência>.
- Estender a skill <skill> existente em vez de criar uma nova porque <sobreposição>.

Pular:
- <candidato> porque apareceu só uma vez.

Sigo com as edições propostas?
```

Ao aplicar mudanças, preserve as configurações existentes do usuário e prefira
edições estreitas, só de acréscimo.

## Formato da saída

Devolva um relatório compacto:

```text
Achados
- <fluxo>: evidência, frequência/confiança, forma recomendada.

Mudanças recomendadas
- <recurso/configuração/documento>: propósito em uma linha e por que esta é a menor forma útil.

Pulados
- <candidato>: por que não vale a pena empacotar agora.

Precisa de mais evidência
- <candidato>: o que o tornaria acionável.
```

Se nada se qualificar, diga:

```text
Não encontrei nenhum fluxo que se repita com força. Por enquanto eu não
adicionaria nem mudaria nenhum recurso reutilizável.
```

## Proteções

- Não fabrique recursos para justificar o fluxo.
- Não crie skills ou agentes que se sobreponham.
- Não mude configuração global, prompts ou permissões em silêncio.
- Não acrescente instruções amplas que deixem os agentes mais afobados, caros
  ou invasivos sem um benefício claro.
- Não se ajuste demais a uma única sessão, a menos que o usuário peça
  explicitamente aquele fluxo reutilizável exato.
- Não use material privado ou sensível como exemplo nos recursos gerados.
- Quando arquivos de configuração, prompt, agente, skill, MCP ou plugin
  mudarem, avise o usuário: "Isso deve valer na próxima execução do OpenCode;
  reinicie o OpenCode se precisar que valha agora."
