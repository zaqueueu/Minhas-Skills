# Checklist de segurança

Use isto como um registro de cobertura, não como substituto para rastrear os
fluxos reais de dados e de autoridade do projeto. Marque cada item como
aplicável, não aplicável com motivo, revisado com evidência, ou achado.

## 1. Escopo e arquitetura

- Fixe o commit/intervalo auditado e o modo de deploy.
- Identifique as fronteiras de confiança públicas, autenticadas, de admin,
  internas, locais, de plugin, de CI e de dependências.
- Identifique os ativos de dados sensíveis, credenciais, capacidade de
  execução, integridade, disponibilidade e cobrança.
- Desenhe os caminhos entrada -> parse -> validação -> autorização -> efeito
  colateral -> persistência -> saída/log.
- Identifique jobs em segundo plano e pontos de entrada alternativos que
  contornam o caminho principal da requisição.

## 2. Autenticação

- Use bibliotecas/protocolos de autenticação consagrados.
- Valide a assinatura/MAC antes de confiar nas claims.
- Valide emissor, audiência, sujeito, expiração, not-before e algoritmo.
- Impeça confusão de algoritmo, tokens sem assinatura, travessia/SSRF por
  key-id, repetição, fixação, downgrade e fallback inseguro.
- Use CSPRNG para tokens, com entropia suficiente.
- Guarde tokens/senhas com segurança; nunca os registre em log.
- Suporte expiração, rotação, revogação, logout e comprometimento de credencial.
- Compare segredos fixos em tempo constante, onde for relevante.
- Vincule sessões/callbacks/fluxos de dispositivo ao principal que os iniciou.

## 3. Autorização e multitenancy

- Negue por padrão numa fronteira centralizada de capacidade/política.
- Autentique e autorize toda rota, método, mensagem, job em segundo plano e
  ponto de entrada de protocolo alternativo.
- Verifique a posse do objeto e o escopo de tenant/workspace/projeto em toda
  leitura, busca, alteração, exportação, backup, restauração e operação
  destrutiva.
- Falhe fechado para identidade ausente, parcial, ambígua, velha ou conflitante.
- Mantenha as chaves de cache/índice/arquivo/object store com escopo completo.
- Impeça IDOR/BOLA, atribuição em massa, autopromoção de papel, confused
  deputy, reuso de capacidade e corridas entre checagem e uso.
- Confirme a separação admin/root tanto na UI quanto nos caminhos de API/
  funções auxiliares.
- Garanta que contagens, erros de existência, tempo de resposta, logs,
  ranqueamento de busca, embeddings e resumos gerados não vazem dados de outro
  tenant.

## 4. Entrada e injeção

- Normalize uma vez numa fronteira tipada; valide depois de decodificar/
  canonicalizar.
- Limite tamanho, profundidade, contagem, faixas numéricas, recursão e
  codificação.
- Use consultas parametrizadas e construtores estruturados.
- Passe o argv dos subprocessos separado; evite avaliação pelo shell.
- Escape para o contexto exato de saída (HTML, JS, URL, cabeçalho, CSV/fórmula,
  log, terminal, template).
- Restrinja caminhos de arquivo a raízes canônicas; trate symlinks e janelas de
  corrida.
- Valide as entradas de arquivos compactados antes de extrair; limite as taxas
  de expansão e os totais.
- Restrinja esquemas de URL, hosts, portas, redirecionamentos, resolução de
  DNS/IP e alvos de rede privada em requisições feitas pelo servidor.
- Evite desserialização insegura de objetos/nativa e ativação polimórfica de
  tipos.
- Trate prompts, texto recuperado e saída de ferramentas como dados; aplique a
  política de ferramentas/capacidades fora do modelo e sanitize o contexto que
  sai.
- Impeça injeção de CRLF/cabeçalho, de cabeçalho Host, redirecionamento aberto,
  regex, XPath/LDAP e DSL de consulta, quando esses destinos existirem.

## 5. Sistema de arquivos, processos e plugins

- Use usuários com o menor privilégio e permissões restritivas na criação.
- Evite caminhos temporários previsíveis; abra de forma atômica e resista a
  corridas com symlink/hardlink.
- Preserve a posse canônica e o escopo em leitura/escrita/exclusão/movimentação/
  restauração.
- Valide os caminhos de executáveis e a procedência dos plugins.
- Limpe ambiente herdado, pasta de trabalho, descritores de arquivo e
  credenciais.
- Limite tempo/saída/recursos dos subprocessos e trate cancelamento/limpeza.
- Não dê a plugins/hooks mais capacidades do que o necessário.
- Trate compiladores, macros, scripts de build, hooks de ciclo de vida de
  pacotes, descoberta de testes e migrations como execução de código.
- Verifique canais de atualização, checksums/assinaturas, rollback e
  comportamento de downgrade.

## 6. Rede e web

- Faça bind por padrão na interface menos exposta.
- Exija autenticação antes de interpretar corpos de requisição caros/sensíveis.
- Aplique limites de corpo/cabeçalho/tempo/concorrência/taxa.
- Valide os cabeçalhos de host/proxy e a configuração de proxies confiáveis.
- Configure o CORS de forma estreita; use defesas de CSRF em alterações
  autenticadas por cookie.
- Defina as flags seguras de cookie e os cabeçalhos de segurança do navegador,
  onde se aplicar.
- Verifique as assinaturas de webhooks sobre os bytes brutos; impeça repetição.
- Não vaze stack traces, segredos, caminhos, existência de tenants ou URLs
  internas.
- Valide certificados/hostnames TLS; torne explícito o uso remoto em texto puro.
- Impeça request smuggling/dessincronização nas fronteiras entre proxy e
  backend, onde se aplicar.

## 7. Persistência, consistência e ciclo de vida

- Valide antes de alterar e autorize dentro da fronteira correta de transação/
  corrida.
- Commite os índices derivados junto com os dados canônicos, ou exponha um
  estado de recuperação confiável.
- Use escritas atômicas de arquivo e padrões duráveis de rename/fsync, onde for
  necessário.
- Tenha um único modelo claro de posse para escritores concorrentes.
- Torne as operações destrutivas explícitas, com escopo, confirmadas, auditadas
  e recuperáveis.
- Verifique as migrations para frente e os caminhos de rollback/recuperação com
  dados representativos.
- Valide backups/restaurações, caminhos de arquivos compactados, versões, posse
  e integridade.
- Preserve a atribuição da auditoria; não deixe usuários se passarem por outro
  ator.
- Defina o comportamento de retenção/exclusão para dados canônicos, caches,
  logs, exportações, backups, embeddings e contexto de modelo.

## 8. Segredos e privacidade

- Mantenha segredos reais fora do código-fonte, do histórico, de fixtures,
  documentação, imagens, artefatos, logs, erros, métricas, telemetria, linhas de
  comando e listagens de processos.
- Centralize a resolução de segredos/configuração e diferencie valor ausente de
  valor vazio.
- Minimize a coleta de dados e o contexto enviado a modelos/provedores.
- Sanitize antes da persistência/transporte/log, não depois.
- Redija campos aninhados e estruturados, não só padrões óbvios de string.
- Proteja exportações/backups e evite destinos padrão inseguros.
- Torne visível a divulgação para provedores externos/de outros países, onde
  for relevante.
- Teste a exclusão/retenção e a separação entre usuários/tenants.

## 9. Criptografia

- Use primitivas e protocolos padrão e mantidos.
- Use CSPRNG e nonces/IVs únicos, conforme exigido.
- Separe as chaves por finalidade e rotacione com segurança.
- Autentique o texto cifrado e os metadados; não invente formatos de
  criptografia.
- Verifique as assinaturas antes do uso e fixe a raiz de confiança/procedência
  pretendida.
- Evite hashes, cifras e modos inseguros, bypass de certificado e
  downgrade/fallback silencioso.

## 10. Disponibilidade e abuso

- Limite tamanhos de requisição, contagens de coleções, profundidade de grafos,
  trabalho de regex, descompressão, saída gerada, cardinalidade de logs e
  crescimento de disco.
- Limite filas, tarefas, threads, conexões, pools e trabalho por usuário/global.
- Aplique timeouts, cancelamento, limite de novas tentativas, backoff
  exponencial e jitter.
- Evite repetir efeitos colaterais não idempotentes sem deduplicação.
- Impeça inanição de lock/deadlock e transações longas em caminhos quentes.
- Aplique limite de taxa em caminhos caros de autenticação, busca, geração,
  upload, exportação e webhook, conforme apropriado.
- Faça dependências degradadas falharem de forma previsível, sem esgotamento em
  cascata.

## 11. Cadeia de suprimentos, CI e release

- Explique cada dependência acrescentada e cada mudança de registro/origem.
- Revise lockfiles, checksums, revisões git, dependências por caminho,
  features, scripts de build, hooks de ciclo de vida de pacotes, código
  vendorizado e licenças.
- Investigue typosquatting, mudanças de mantenedor/procedência, pacotes velhos/
  sem manutenção e avisos de segurança.
- Mantenha mínimas as permissões do CI e fixe as actions de terceiros conforme
  a política do projeto.
- Nunca rode código de PR não confiável com segredos do repositório ou tokens
  de escrita.
- Audite `pull_request_target`, matrizes dinâmicas, interpolação no shell,
  nomes/caminhos de artefatos, caches e entradas de workflows reutilizáveis.
- Separe o build da publicação; publique só commits exatos, com tag e testados.
- Verifique a coerência de versão/tag, checksums/assinaturas/atestados,
  procedência dos artefatos, registro de destino e rollback.
- Proteja as credenciais de deploy/release contra logs e código controlado por
  colaboradores.

## 12. Indícios de código malicioso

Estes são pistas, não provas. Determine a intenção e a alcançabilidade.

- Novos destinos de rede, DNS, telemetria, webhooks, túneis ou uploads.
- Busca por credenciais, pasta home, dados do navegador ou metadados de nuvem.
- Shell/eval/carregamento dinâmico ou execução de algo baixado.
- Blobs em base64/hex/comprimidos/criptografados, ou caminhos de decodificar e
  executar em etapas.
- Caracteres de controle bidi do Unicode, identificadores com homóglifos,
  condições invisíveis, código minificado, arquivos gerados sem fonte, binários
  sem explicação.
- Comportamento disparado por hora/usuário/host/CI/região e ativação atrasada.
- Contas escondidas, chaves/tokens estáticos, bypasses de debug/admin, fallback
  permissivo.
- Persistência por arquivos de inicialização, cron/serviços, hooks de pacote,
  plugins, workflows, imagens ou canais de atualização.
- Desativação de ferramentas de segurança, testes, log, auditoria, TLS,
  checagem de assinatura, autenticação, sandbox ou limites de recursos.
- Testes/mocks que escondem efeitos colaterais reais ou verificam
  comportamento vazio.
- Limpeza destrutiva fora das raízes do projeto, ou comportamento anti-análise.

## 13. Qualidade da evidência

- Diferencie código alcançável de resultados de grep.
- Declare os pré-requisitos do atacante e o controle que ele tem sobre cada
  entrada.
- Prove o destino sensível e o controle ausente/que falhou.
- Inclua um caso de controle legítimo nos testes.
- Verifique de novo todos os chamadores alternativos e os caminhos de falha/
  fallback.
- Verifique as correções no commit final exato e no formato de deploy.
- Declare o risco residual, em vez de transformar incógnitas em aprovação.
