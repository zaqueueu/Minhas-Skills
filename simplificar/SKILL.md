---
name: simplificar
description: Simplifica código para deixá-lo mais claro sem mudar o comportamento. Use para melhorar a legibilidade, a manutenção e reduzir a complexidade depois que o comportamento já está entendido. Aciona com pedidos como "simplificar esse código", "deixar mais legível", "reduzir a complexidade", "limpar sem mudar comportamento".
---

# Simplificação de código

## Visão geral

Simplifique o código reduzindo a complexidade e preservando exatamente o comportamento. O objetivo não é ter menos linhas, e sim um código mais fácil de ler, entender, modificar e depurar. Toda simplificação precisa passar num teste simples: "Alguém novo no time entenderia isto mais rápido do que o original?"

## Quando usar

- Depois que uma funcionalidade está funcionando e os testes passam, mas a implementação parece mais pesada do que precisa
- Na revisão de código, quando apontam problemas de legibilidade ou complexidade
- Quando você encontra lógica muito aninhada, funções longas ou nomes pouco claros
- Ao refatorar código escrito com pressa
- Ao juntar lógica relacionada que está espalhada por vários arquivos
- Depois de mergear mudanças que trouxeram duplicação ou inconsistência

**Quando NÃO usar:**

- O código já está limpo e legível: não simplifique só por simplificar
- Você ainda não entende o que o código faz: entenda antes de simplificar
- O código é crítico para desempenho e a versão "mais simples" seria mensuravelmente mais lenta
- Você vai reescrever o módulo inteiro em breve: simplificar código descartável é esforço perdido

## Os cinco princípios

### 1. Preserve o comportamento exatamente

Não mude o que o código faz, só a forma como ele se expressa. Entradas, saídas, efeitos colaterais, comportamento de erro e casos de borda precisam continuar idênticos. Se você não tem certeza de que uma simplificação preserva o comportamento, não faça.

Antes de cada mudança, pergunte:

- Isto produz a mesma saída para toda entrada?
- Mantém o mesmo comportamento de erro?
- Preserva os mesmos efeitos colaterais e a mesma ordem?
- Todos os testes existentes continuam passando sem alteração?

### 2. Siga as convenções do projeto

Simplificar é deixar o código mais coerente com a base de código, não impor preferências de fora.

Antes de simplificar:

1. Leia o `AGENTS.md` / as convenções do projeto
2. Veja como o código vizinho lida com padrões parecidos
3. Siga o estilo do projeto em imports, nomes, estilo de função, tratamento de erro e anotações de tipo

Simplificação que quebra a coerência do projeto não é simplificação: é retrabalho.

### 3. Prefira clareza a esperteza

Código explícito é melhor do que código compacto quando a versão compacta exige uma pausa mental para ser lida.

- Troque ternários aninhados por um fluxo de controle legível
- Troque transformações densas numa linha só por passos intermediários com nome, quando isso deixar a intenção clara
- Mantenha nomes úteis, mesmo que custem algumas linhas a mais

### 4. Mantenha o equilíbrio

Cuidado com a simplificação exagerada:

- Não elimine nomes que carregam significado
- Não junte lógicas sem relação numa função maior
- Não remova abstrações que servem à testabilidade ou à extensibilidade
- Não otimize a contagem de linhas em vez da compreensão

### 5. Limite-se ao que mudou

Por padrão, simplifique o código modificado recentemente. Evite refatorações de passagem em partes sem relação, a menos que peçam explicitamente.

## Processo

### Passo 1: entenda antes de mexer

Antes de mudar ou remover qualquer coisa, entenda por que aquilo existe.

Responda:

- Qual é a responsabilidade deste código?
- Quem chama ele? O que ele chama?
- Quais são os casos de borda e os caminhos de erro?
- Existem testes que definem o comportamento esperado?
- Por que ele pode ter sido escrito assim?

Se não souber responder, leia mais contexto primeiro.

### Passo 2: procure oportunidades de simplificação

Sinais:

- Aninhamento profundo
- Funções longas com responsabilidades misturadas
- Ternários aninhados
- Argumentos booleanos que mudam o comportamento (flags)
- Condicionais repetidas
- Nomes genéricos ou enganosos
- Lógica duplicada
- Código morto
- Invólucros ou abstrações que não acrescentam nada

### Passo 3: aplique as mudanças aos poucos

Faça uma simplificação de cada vez.

Para cada uma:

1. Faça a mudança
2. Rode os testes relevantes
3. Mantenha só se o comportamento foi preservado

Separe a refatoração do trabalho de funcionalidade sempre que possível.

### Passo 4: verifique o resultado

Depois de simplificar, confirme:

- O código ficou de fato mais fácil de entender
- O diff está limpo e fácil de revisar
- As convenções do projeto continuam sendo seguidas
- Nenhum comportamento, tratamento de erro ou efeito colateral mudou

## Orientação para este repositório

- Prefira TypeScript direto a compressões espertas
- Preserve o comportamento em tempo de execução, os testes e os hooks existentes
- Prefira nomes explícitos e funções auxiliares menores e focadas quando melhorarem a legibilidade
- Mantenha as refatorações restritas à tarefa ou ao retorno da revisão

## Checklist de verificação

- [ ] Os testes existentes passam sem alteração
- [ ] Build, checagem de tipos e lint continuam passando
- [ ] Nenhum arquivo sem relação foi refatorado
- [ ] Nenhum tratamento de erro foi enfraquecido ou removido
- [ ] O resultado é mais simples de revisar do que o original
