# Prepara um computador para usar IA: skills, ai-memory e a memória dos outros
# computadores pelo OneDrive. Não precisa de administrador e pode rodar de novo.
param([switch]$SemMemoria, [switch]$SemAgendar)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
[Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
$Casa = $env:USERPROFILE
$Base = Join-Path $Casa 'memoria-pcs'
$Avisos = New-Object Collections.Generic.List[string]

function Rodar([string]$Programa, [string[]]$Argumentos) {
    # Muitos programas escrevem avisos normais na saída de erro; só o código de saída indica falha.
    $ErrorActionPreference = 'Continue'
    $Saida = & $Programa @Argumentos 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { throw (($Saida | Select-Object -Last 5) -join "`n") }
    $Saida
}

function Servidor-Ativo {
    try { Invoke-RestMethod 'http://127.0.0.1:49374/healthz' -TimeoutSec 3 | Out-Null; $true } catch { $false }
}

function Achar-Node {
    $Opcoes = @((Get-Command node.exe -ErrorAction SilentlyContinue).Source, "$Base\node\node.exe") | Where-Object { $_ -and (Test-Path $_) }
    foreach ($N in $Opcoes) {
        # O programa usa o SQLite embutido, que existe a partir do Node 22.13.
        if ([version]((& $N --version).TrimStart('v') -replace '-.*') -ge [version]'22.13.0') { return $N }
    }
}

function Instalar-Node {
    $Url = 'https://nodejs.org/dist/latest-v24.x'
    $Soma = (Invoke-WebRequest -UseBasicParsing "$Url/SHASUMS256.txt").Content -split "`n" | Where-Object { $_ -match '^([0-9a-f]{64})\s+(node-v[\d.]+-win-x64)\.zip\s*$' } | Select-Object -First 1
    if (-not ($Soma -match '^([0-9a-f]{64})\s+(node-v[\d.]+-win-x64)\.zip')) { throw 'Não achei o Node.js no site oficial.' }
    $Hash, $Nome = $Matches[1], $Matches[2]
    $Temp = Join-Path ([IO.Path]::GetTempPath()) ('node-' + [Guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory $Temp | Out-Null
    try {
        Invoke-WebRequest -UseBasicParsing "$Url/$Nome.zip" -OutFile "$Temp\node.zip"
        if ((Get-FileHash "$Temp\node.zip" -Algorithm SHA256).Hash -ne $Hash) { throw 'O Node.js baixado não confere com o original.' }
        Expand-Archive "$Temp\node.zip" "$Temp\x"
        New-Item -ItemType Directory -Force $Base | Out-Null
        if (Test-Path "$Base\node") { throw "Já existe um Node.js antigo em $Base\node. Apague essa pasta e rode de novo." }
        Move-Item "$Temp\x\$Nome" "$Base\node"
    } finally { Remove-Item $Temp -Recurse -Force }
}

Write-Host '1/4 Skills'
$Destinos = @("$Casa\.claude\skills")
if (Test-Path "$Casa\.config\opencode") { $Destinos += "$Casa\.config\opencode\skills" }
if (Test-Path "$Casa\.codex") { $Destinos += "$Casa\.codex\skills" }
$Skills = Get-ChildItem $PSScriptRoot -Directory | Where-Object { Test-Path "$($_.FullName)\SKILL.md" }
function Link-Morto($Item) { $Item.LinkType -and -not (Test-Path "$($Item.FullName)\SKILL.md") }
foreach ($D in $Destinos) {
    New-Item -ItemType Directory -Force $D | Out-Null
    # Skill renomeada ou apagada no projeto: tira só o link, nunca a pasta de destino.
    foreach ($Item in @(Get-ChildItem $D -Force)) {
        if ((Link-Morto $Item) -and "$($Item.Target)".StartsWith("$PSScriptRoot\", 'OrdinalIgnoreCase')) {
            [IO.Directory]::Delete($Item.FullName)
            Write-Host "  ${D}: saiu $($Item.Name)"
        }
    }
    $Novas = 0
    foreach ($S in $Skills) {
        $Link = Join-Path $D $S.Name
        # Nunca troca o que já existe: pode ser uma skill de outra origem. Só refaz link quebrado.
        $Atual = Get-Item $Link -Force -ErrorAction SilentlyContinue
        if ($Atual) {
            if (-not (Link-Morto $Atual)) { continue }
            [IO.Directory]::Delete($Link)
        }
        New-Item -ItemType Junction -Path $Link -Target $S.FullName | Out-Null
        $Novas++
    }
    Write-Host "  ${D}: $Novas nova(s), $($Skills.Count) no projeto"
}
if ($SemMemoria) { Write-Host 'Pronto (só as skills). Reabra as IAs.'; return }

Write-Host '2/4 Node.js'
$Node = Achar-Node
if (-not $Node) { Instalar-Node; $Node = Achar-Node }
if (-not $Node) { throw 'O Node.js não funcionou neste computador.' }
Write-Host "  $Node"

Write-Host '3/4 ai-memory'
$Exe = "$env:LOCALAPPDATA\Programs\ai-memory\ai-memory.exe"
if (-not (Test-Path $Exe)) {
    Invoke-RestMethod 'https://github.com/akitaonrails/ai-memory/releases/latest/download/install.ps1' | Invoke-Expression
}
$Banco = "$env:LOCALAPPDATA\ai-memory\db\memory.sqlite"
if (Test-Path $Banco) { Write-Host '  já configurado, mantido como está' }
elseif (Servidor-Ativo) { throw 'Já existe outro ai-memory rodando neste computador. Pare aqui e peça ajuda ao Claude.' }
else {
    Rodar $Exe @('setup', '--yes') | ForEach-Object { Write-Host "  $_" }
    foreach ($i in 1..30) { if ((Test-Path $Banco) -and (Servidor-Ativo)) { break }; Start-Sleep 1 }
}
if (-not (Servidor-Ativo)) { $Avisos.Add('O ai-memory está instalado, mas não respondeu. Reinicie o computador e rode este instalador de novo.') }
try { Rodar $Exe @('install-skills', '--scope', 'global', '--agent', 'both') | Out-Null; Write-Host '  skills do ai-memory instaladas' }
catch { $Avisos.Add("As skills do ai-memory não foram instaladas: $($_.Exception.Message)") }

Write-Host '4/4 Memória dos outros computadores (OneDrive)'
$Extra = @(); if ($SemAgendar) { $Extra += '--sem-agendar' }
[Console]::OutputEncoding = [Text.Encoding]::UTF8
try { Rodar $Node (@("$PSScriptRoot\memoria\memoria-pcs.mjs", 'instalar') + $Extra) | ForEach-Object { Write-Host "  $_" } }
catch { $Avisos.Add("A memória pelo OneDrive não foi ligada: $($_.Exception.Message)") }

Write-Host ''
if ($Avisos.Count) { $Avisos | ForEach-Object { Write-Host "ATENÇÃO: $_" }; exit 1 }
Write-Host 'Tudo pronto. Feche e abra de novo o Claude, o Codex e o OpenCode.'
