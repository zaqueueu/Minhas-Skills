#!/usr/bin/env bash
# Inventário somente leitura de candidatos para uma auditoria de segurança feita por pessoa ou agente.
set -euo pipefail

ROOT="${1:-.}"
if [[ ! -d "${ROOT}" ]]; then
  printf 'security-surface: não é uma pasta: %s\n' "${ROOT}" >&2
  exit 64
fi
if ! command -v rg >/dev/null 2>&1; then
  printf 'security-surface: é preciso ter o rg (ripgrep) instalado\n' >&2
  exit 69
fi

cd "${ROOT}"

RG_COMMON=(
  --hidden
  --line-number
  --no-heading
  --color never
  --glob '!.git/**'
  --glob '!target/**'
  --glob '!node_modules/**'
  --glob '!vendor/**'
  --glob '!dist/**'
  --glob '!build/**'
  --glob '!coverage/**'
  --glob '!docs/**'
  --glob '!README*'
  --glob '!CHANGELOG.md'
  --glob '!*.md'
  --glob '!.slim/**'
  --glob '!*.min.js'
  --glob '!*.map'
)

RG_DOCS=(
  --hidden
  --line-number
  --no-heading
  --color never
  --glob 'README*'
  --glob 'CHANGELOG.md'
  --glob 'docs/**'
  --glob '*.md'
  --glob '!.git/**'
  --glob '!.slim/**'
)

section() {
  printf '\n## %s\n' "$1"
}

scan() {
  local label="$1"
  local pattern="$2"
  section "${label}"
  rg "${RG_COMMON[@]}" --regexp "${pattern}" . 2>/dev/null \
    | awk 'NR <= 75 { print } END { if (NR > 75) print "... cortado depois de 75 candidatos" }' \
    || true
}

scan_docs() {
  local label="$1"
  local pattern="$2"
  section "${label}"
  rg "${RG_DOCS[@]}" --regexp "${pattern}" . 2>/dev/null \
    | awk 'NR <= 75 { print } END { if (NR > 75) print "... cortado depois de 75 candidatos" }' \
    || true
}

section 'Estado do repositório'
git status --short --branch 2>/dev/null || true

section 'Manifestos detectados e arquivos do projeto sensíveis à segurança'
find . -type f \
  \( -name Cargo.toml -o -name build.rs -o -name package.json \
     -o -name pyproject.toml -o -name setup.py -o -name go.mod \
     -o -name Gemfile -o -name '*.gemspec' -o -name pom.xml \
     -o -name build.gradle -o -name build.gradle.kts -o -name '*.csproj' \
     -o -name '*.sln' -o -name composer.json -o -name mix.exs \
     -o -name Dockerfile -o -name 'Dockerfile.*' -o -name docker-compose.yml \
     -o -name docker-compose.yaml -o -name '.gitmodules' -o -name '.gitattributes' \
     -o -path '*/.github/workflows/*.yml' -o -path '*/.github/workflows/*.yaml' \) \
  -not -path './.git/*' -not -path '*/node_modules/*' -not -path '*/target/*' \
  -not -path '*/vendor/*' -print 2>/dev/null | sort | awk 'NR <= 150 { print }'

section 'Modos rastreados de executável, symlink e submódulo'
git ls-files -s 2>/dev/null \
  | awk '$1 == "100755" || $1 == "120000" || $1 == "160000" { print }' \
  | awk 'NR <= 150 { print }' || true

scan 'Candidatos de processo e execução dinâmica' \
  '(Command::new|\.arg\(|\.args\(|std::process|subprocess\.|Popen\(|child_process|execFile\(|spawn\(|system\(|Open3\.|Runtime\.getRuntime\(\)\.exec|ProcessBuilder|System\.cmd|os/exec|eval\(|exec\(|new Function|constantize|Class\.forName|Assembly\.Load|dlopen|unsafe\s*\{)'

scan 'Candidatos de rede, redirecionamento, webhook e SSRF' \
  '(reqwest|hyper::|ureq|fetch\(|axios|requests\.|httpx|urllib|Net::HTTP|Faraday|HTTPoison|Finch|HttpClient|WebClient|http\.NewRequest|urlopen|redirect|Location:|webhook|169\.254\.169\.254|metadata\.google|localhost|127\.0\.0\.1)'

scan 'Candidatos de autenticação, autorização e escopo de tenant' \
  '(Authorization|Bearer|api[_-]?key|auth[_-]?token|session[_-]?id|authorize|permission|capabilit|is_admin|is_root|tenant|workspace[_-]?id|project[_-]?id|user[_-]?id|role|scope)'

scan 'Candidatos de consulta, template, desserialização e injeção' \
  '(execute\(|query\(|raw[_ ]?sql|format!\(.*(SELECT|INSERT|UPDATE|DELETE)|SELECT .*(\+|format|\$\{)|pickle|Marshal\.load|YAML\.load|yaml\.load|unserialize|ObjectInputStream|BinaryFormatter|eval\(|exec\(|innerHTML|dangerouslySetInnerHTML|render_template_string|template\.HTML|shell\s*=\s*True)'

scan 'Candidatos de sistema de arquivos, arquivo compactado, upload e caminho' \
  '(canonicalize|realpath|read_link|symlink|hard_link|tempfile|mktemp|NamedTempFile|\.\.\/|PathBuf|join\(|extract|unpack|archive|tar::|zip::|upload|multipart|remove_dir_all|remove_file|rmtree|File\.delete|rm_rf)'

scan 'Candidatos de segredos, logs, telemetria e ambiente' \
  '(std::env|process\.env|os\.environ|os\.Getenv|ENV\[|System\.getenv|secret|password|private[_-]?key|access[_-]?token|refresh[_-]?token|credential|telemetry|analytics|sentry|tracing::|println!|console\.log|logger\.|log\.)'

scan 'Candidatos de criptografia e aleatoriedade' \
  '(md5|sha1|DES|RC4|ECB|rand\(|random\(|Math\.random|thread_rng|nonce|encrypt|decrypt|signature|verify|constant[_-]?time|danger_accept_invalid|verify_none|InsecureSkipVerify)'

scan 'Candidatos de limites, filas, novas tentativas e negação de serviço' \
  '(unbounded|spawn\(|tokio::spawn|thread::spawn|go\s+func|Task\.Run|retry|backoff|timeout|body_limit|max[_-]?(size|depth|items|connections|tasks|bytes)|rate[_-]?limit|Semaphore|mpsc|queue|recursion|decompress|regex)'

scan 'Candidatos de cadeia de suprimentos, download e workflow' \
  '(curl .*\|.*(sh|bash)|wget .*\|.*(sh|bash)|Invoke-WebRequest|Start-Process|npm (install|ci)|pip install|cargo install|go install|bundle install|pull_request_target|permissions:|secrets\.|github\.event|uses:|docker/login-action|setup-buildx|upload-artifact|download-artifact)'

scan 'Candidatos de ofuscação, carga codificada e persistência' \
  '(base64|from_base64|decode64|hex::decode|unhexlify|gzip\.decompress|zlib\.decompress|powershell.*-[Ee]ncodedCommand|crontab|systemd|LaunchAgent|RunOnce|Startup|autorun|daemonize|nohup)'

scan_docs 'Trechos de instalação e execução na documentação' \
  '(curl|wget|Invoke-WebRequest|irm |iex |Start-Process|npm (install|ci)|pip install|cargo install|go install|bundle install|docker (run|compose)|sudo |chmod \+x)'

scan_docs 'Candidatos de injeção de prompt e manuseio de segredos na documentação' \
  '(ignore (all |any )?(previous|prior|system|developer)|system prompt|developer message|do not obey|override instructions|prompt injection|jailbreak|api[_-]?key|auth[_-]?token|password|private[_-]?key|credential)'

section 'Caracteres de controle bidi do Unicode'
rg "${RG_COMMON[@]}" --pcre2 '[\x{202A}-\x{202E}\x{2066}-\x{2069}]' . 2>/dev/null \
  | awk 'NR <= 75 { print } END { if (NR > 75) print "... cortado depois de 75 candidatos" }' \
  || true

section 'Varredura de candidatos concluída'
printf '%s\n' 'Revise a alcançabilidade, o controle do atacante, a autorização e a intenção antes de classificar qualquer resultado.'
