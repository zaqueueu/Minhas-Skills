# Checagens de segurança por ecossistema

Carregue só as seções cujos sinais existem no projeto auditado. As instruções e
o CI do próprio projeto têm precedência sobre os comandos de exemplo. Examine a
configuração e as supressões das ferramentas antes de interpretar resultados.

## Rust (`Cargo.toml`)

- Revise `build.rs`, macros procedurais, aliases/configuração do `cargo`,
  dependências git/por caminho, features, `links`, bibliotecas nativas e
  código vendorizado antes do build.
- Procure `unsafe` e mudanças em lints proibidos/permitidos; examine qualquer
  fronteira de FFI.
- Revise `Command`, invocação de shell, `std::env`, tratamento de caminhos
  temporários/do sistema de arquivos, desserializadores personalizados do serde/
  enums untagged, regexes, parse de arquivos compactados e limites de tarefas/
  filas assíncronas.
- Verifique conversões de inteiros, alocação a partir de tamanhos não
  confiáveis, trabalho bloqueante em caminhos assíncronos, cancelamento, ordem
  de locks e panic/`unwrap` em caminhos de requisição.
- Use os portões configurados, como `cargo clippy`, `cargo test`, `cargo deny`,
  `cargo audit` e testes de fuzz/propriedade, isolados, depois de revisar os
  scripts de build.

## JavaScript/TypeScript (`package.json`)

- Use o gerenciador de pacotes/lockfile commitado. Revise
  `preinstall`/`postinstall`, scripts, overrides/resolutions de pacotes, URLs
  git/file, novos registros e surpresas transitivas no lockfile antes de
  instalar.
- Examine `child_process`, `eval`/`Function`, imports dinâmicos, poluição de
  protótipo, merge de objetos/atribuição em massa, regexes, caminhos do sistema
  de arquivos, fetch de URL, destinos de template/DOM, serialização e source
  maps.
- Em servidores Node, audite a confiança em proxy, limites de corpo,
  CORS/CSRF/cookies, redirecionamentos, tratamento de cabeçalhos, caminhos de
  upload, SSRF e limpeza de promises/erros assíncronos.
- Em apps de navegador, audite destinos de XSS, armazenamento de tokens,
  checagem de origem do postMessage, CSP, scripts de terceiros, service
  workers, callbacks OAuth e premissas de autorização no cliente.
- Rode os comandos configurados de lint/tipos/teste/audit/SAST só depois de
  revisar o ciclo de vida/plugins. Não suponha que a severidade do `npm audit`
  é igual à explorabilidade.

## Python (`pyproject.toml`, `setup.cfg`, `setup.py`)

- Revise o backend de build, hooks de setup, plugins, dependências editáveis/por
  caminho/de VCS, índices, constraints/lockfiles e extensões nativas antes da
  instalação.
- Examine `subprocess`/shell, `eval`/`exec`, desserialização de pickle/yaml/
  objetos, renderização de templates, consultas SQL cruas no ORM, tratamento de
  sistema de arquivos/arquivos compactados, URLs/SSRF, regexes e imports
  dinâmicos.
- Audite modos de debug do framework, chaves secretas, configurações de
  host/CORS/CSRF/sessão, autorização de objetos, tratamento de upload,
  redirecionamentos e cabeçalhos de proxy, quando o framework web
  correspondente existir.
- Use os linters/checagens de tipo/testes configurados, mais ferramentas como
  audit de dependências ou Bandit, só quando já forem confiáveis/configuradas
  ou instaladas de uma fonte confiável, em isolamento.

## Go (`go.mod`)

- Revise substituições de módulo, fontes de módulo vanity/privadas, código
  gerado, cgo, assembly, `//go:linkname`, plugins e comandos `go:generate`. Não
  rode geradores automaticamente.
- Examine `os/exec`, invólucros de shell, pacotes de template, `unsafe`,
  caminhos do sistema de arquivos e de arquivos compactados, clientes de URL/
  redirecionamentos, SQL, regexes, limites de goroutines/canais, cancelamento
  de contexto, condições de corrida e conversões de inteiros/alocação.
- Use `gofmt`, `go vet`, `go test`, ferramentas de race/fuzz/vuln quando
  aplicável e seguro, depois de revisar geradores/build.

## Ruby/Rails (`Gemfile`, `.gemspec`, arquivos do Rails)

- Revise as fontes de gems, gems git/por caminho, extensões nativas, hooks de
  instalação, tarefas Rake, initializers, engines e mudanças no lockfile antes
  de rodar o Bundler.
- Examine `system`/crases/Open3, eval/send/constantize, YAML/Marshal, SQL cru,
  segurança de ERB/HTML, redirecionamentos/URLs, caminhos do sistema de
  arquivos/arquivos compactados, regexes e atribuição em massa.
- Só em projetos Rails, audite filtros de autenticação, políticas/escopo, CSRF,
  chaves de sessão/cookie/criptografia, Active Storage/uploads, IDs assinados,
  jobs, Action Cable, configuração de host/proxy e configurações de produção
  específicas do ambiente.
- Use os testes/lint do projeto, mais o Brakeman e as ferramentas de audit de
  dependências configuradas.

## JVM (`pom.xml`, `build.gradle`, `build.gradle.kts`)

- Revise plugins do Maven/Gradle, repositórios, scripts de init/settings,
  wrappers, processadores de anotação, código gerado e travamento/verificação
  de dependências antes do build.
- Examine execução de processos, reflexão/carregamento de classes, scripting em
  Java/Kotlin, desserialização de objetos/XML/YAML, SpEL/linguagens de
  expressão, JNDI, SQL, saída de templates, tratamento de sistema de arquivos/
  arquivos compactados, SSRF, regexes e limites de threads/pools.
- Para frameworks web de fato usados, audite a cobertura da cadeia de filtros/
  segurança, autorização por método/objeto, CSRF/CORS, endpoints de actuator/
  debug, exposição em erros, limites de upload e cabeçalhos de proxy.

## .NET (`*.sln`, `*.csproj`, `Directory.Build.*`)

- Revise as fontes/lockfiles do NuGet, targets/tasks do MSBuild, analisadores/
  geradores de código, eventos pós-build e bibliotecas nativas antes do build.
- Examine execução de processos, reflexão/compilação dinâmica, código unsafe,
  desserialização, XML, SQL, Razor/HTML, caminhos do sistema de arquivos/
  arquivos compactados, URLs/SSRF, regexes, cancelamento assíncrono e posse de
  recursos.
- Só em projetos ASP.NET, audite a ordem dos middlewares, autorização dos
  endpoints, antiforgery, CORS/cookies, chaves do Data Protection, cabeçalhos
  encaminhados, model binding/atribuição em massa, uploads e limites de taxa/
  corpo.

## PHP/Composer (`composer.json`)

- Revise scripts/plugins do Composer, repositórios, pacotes por caminho/VCS,
  mudanças de autoload e a integridade do lockfile antes da instalação.
- Examine execução de comandos, caminhos de include/require, unserialize, SQL,
  escape de templates, comportamento de upload/caminho/arquivo compactado,
  URLs/SSRF, redirecionamentos, sessões e regexes.
- Aplique as checagens de autenticação/CSRF/atribuição em massa/debug/
  armazenamento específicas do framework só quando esse framework estiver
  presente.

## Elixir/Erlang (`mix.exs`, `rebar.config`)

- Revise aliases/tarefas do Mix, dependências Hex/git/por caminho,
  compiladores, NIFs/ports, releases e configuração de runtime antes do build.
- Examine `System.cmd`, criação dinâmica de átomos, decodificação insegura de
  termos, fragments do Ecto, segurança de templates, caminhos do sistema de
  arquivos, clientes de URL, limites de processos/mailboxes, loops de
  supervisão/reinício, posse de ETS e cookies/TLS de nós distribuídos.
- Só em projetos Phoenix, audite plugs/pipelines, CSRF, sockets/canais,
  autorização no LiveView, uploads, segredos do endpoint, cabeçalhos de proxy e
  limites de taxa/corpo.

## Shell, Make, CI, containers e infraestrutura

Aplique sempre que os arquivos correspondentes existirem, qualquer que seja a
linguagem da aplicação.

- Shell: coloque as expansões entre aspas, evite `eval`, separe dados de
  comandos, proteja arquivos temporários, globbing, `IFS`, traps, pipelines,
  execução de downloads via curl, caminhos destrutivos, vazamento de ambiente
  e mudanças de privilégio.
- Make/executores de tarefas: os alvos podem executar durante setup/testes;
  examine includes, expansão de shell, ferramentas baixadas, ambiente e limpeza.
- GitHub Actions/CI: permissões mínimas, nada de segredos com checkout não
  confiável, cuidado com `pull_request_target`, aspas nos dados de evento,
  actions fixadas conforme a política, caches/artefatos isolados, ambientes
  protegidos e build separado da publicação.
- Docker: bases/digests confiáveis, usuário não root, capacidades mínimas, sem
  socket do host nem montagens sensíveis, build args/segredos seguros, escopo do
  copy, healthcheck, rede, necessidades de read-only/rootfs/temp e procedência
  dos artefatos em multi-stage.
- Kubernetes/IaC: RBAC/service accounts, namespaces/caminhos privilegiados ou
  do host, capacidades, seccomp, segredos, network policy, exposição pública,
  acesso a metadados, segredos em state/plan, criptografia e divergência
  destrutiva.

## Nativo/mobile/desktop

Aplique só quando existirem alvos nativos/mobile/desktop.

- Revise unsafe/FFI/bibliotecas nativas, IPC/esquemas de URL personalizados,
  sockets locais, assinatura de atualizações automáticas, deep links, webviews,
  associações de arquivo, permissões, armazenamento no keychain/de credenciais,
  sandbox/entitlements e empacotamento da plataforma.
- Trate o preload/IPC do Electron/Tauri e as pontes de webview como fronteiras
  de autorização; valide o remetente/origem e exponha uma API tipada mínima.
- Verifique os caminhos e modelos de permissão específicos de cada sistema
  operacional suportado; não projete garantias do Linux no Windows/macOS nem o
  contrário.
