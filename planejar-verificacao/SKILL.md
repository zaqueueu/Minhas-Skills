---
name: planejar-verificacao
description: Planejamento de verificação para trabalho de código não trivial. Use antes de implementar uma funcionalidade, correção de bug, refatoração, mudança que atravessa sistemas ou mudança de comportamento que exige alta confiança e precisa de um caminho de evidências crível e específico do projeto. Aciona com pedidos como "planejar como testar isso", "como provo que funciona?", "plano de verificação", "quais evidências preciso?".
---

# Planejamento de verificação

## Monte um caminho de evidências

Antes de mudar um sistema não trivial, monte um **caminho de evidências**: uma
rota, específica do projeto, que leva da afirmação feita até evidências capazes
de comprová-la, limitá-la ou refutá-la.

O objetivo não é escolher uma técnica conhecida. É decidir como este sistema
pode revelar a verdade sobre esta mudança em particular.

## 1. Formule a afirmação

Diga qual comportamento precisa passar a ser verdade e quais condições poderiam
tornar errada uma conclusão confiante.

Pense no que precisa mudar, no que precisa continuar valendo, em onde o
comportamento cruza uma fronteira e em qual falha mais importaria.

**Concluído quando:** a afirmação, a incerteza que importa e os modos de falha
relevantes estão concretos o bastante para serem investigados.

## 2. Desenhe o caminho de evidências

Tire os caminhos possíveis do próprio sistema: suas entradas controláveis,
efeitos observáveis, transições de estado, invariantes, fronteiras, artefatos e
a capacidade de repetir ou desfazer um cenário.

Gere alternativas antes de escolher. Prefira o caminho que leva a uma conclusão
confiável com custo, segurança e esforço proporcionais.

**Concluído quando:** existe um caminho preferido, as limitações dele estão
entendidas e há uma alternativa mais fraca ou mais forte caso as circunstâncias
mudem.

## Defina um orçamento de verificação

No estado final, liste as afirmações distintas, dê a cada uma um único
responsável por comprová-la ou refutá-la e escolha o mínimo de evidência, sem
repetição, que cubra as afirmações e as fronteiras importantes. Reaproveite uma
evidência só enquanto o código, as entradas, o ambiente e o estado relevantes
continuarem válidos. As verificações obrigatórias do repositório e da release
continuam valendo; amplie ou repita a verificação só quando uma condição
declarada justificar.

## 3. Crie um recurso de verificação quando precisar

Quando o sistema atual deixa a verdade decisiva indireta ou ambígua demais,
estenda o caminho com um **recurso de verificação**: a menor capacidade que
torna o estado relevante controlável, observável, repetível e diagnosticável
por um agente.

Pergunte que capacidade permitiria a um agente comprovar a afirmação
diretamente, repetir o cenário a partir de um estado conhecido e explicar uma
falha sem precisar deduzir. Prefira um recurso que reforce a franqueza do
sinal, o determinismo, a legibilidade para agentes, o isolamento, a capacidade
de reiniciar ou o reaproveitamento futuro.

Trate o recurso como parte do caminho de evidências, não como uma
funcionalidade automática do produto. Decida de propósito, antes de construir,
se ele é temporário ou permanente.

**Concluído quando:** o caminho escolhido comprova a afirmação de forma direta
o bastante para o que está em jogo, e qualquer recurso necessário tem um ciclo
de vida definido.

## 4. Pesquise quando o caminho for desconhecido

Quando o caminho certo depende de uma dependência, framework, serviço externo
ou capacidade que muda rápido e que você não conhece, peça ao `@librarian` uma
pesquisa focada antes de se comprometer com uma abordagem.

Peça os recursos oficiais ou específicos do projeto, as restrições e os
trade-offs que afetam exatamente este problema de verificação. Use diretamente
as evidências que o projeto já tem quando elas resolverem a escolha.

**Concluído quando:** o caminho escolhido se apoia em capacidades conhecidas e
restrições reais, não em suposições.

## 5. Deixe o caminho executável

Prepare só o suporte necessário para seguir o caminho de evidências com
confiança. Mantenha esse suporte enxuto, repetível e seguro de inspecionar.

Decida se esse suporte tem valor recorrente ou se existe só para resolver a
incerteza atual. Mantenha de propósito o que tem valor duradouro; remova o
suporte temporário depois que ele cumprir seu papel.

Pergunte antes de introduzir dependências, superfícies de diagnóstico
permanentes ou mudanças estruturais cujo único propósito seja coletar
evidências.

**Concluído quando:** dá para seguir o caminho sem adivinhar nada sobre
preparação, estado ou interpretação.

## 6. Feche o caminho de evidências

Depois da implementação, siga o caminho planejado e interprete as evidências
obtidas em relação à afirmação original.

Diga se a afirmação foi comprovada, limitada ou refutada; separe os fatos
conhecidos da incerteza que resta.

**Concluído quando:** quem ler depois consegue ver o que sustenta a conclusão e
o que fica fora do alcance dela.

## Escopo

Use esta skill na medida certa. Mudanças pequenas e mecânicas podem seguir
direto as verificações normais do projeto. Em trabalhos maiores, com várias
fases, deixe esta skill definir o caminho de evidências que o restante do
trabalho vai seguir.
