# Deixa as skills deste computador iguais às do GitHub. Só recebe: nunca envia nem
# descarta nada. Com -Conferir, apenas mostra a situação.
param([switch]$Conferir)
$ErrorActionPreference = 'Stop'
[Console]::OutputEncoding = [Text.Encoding]::UTF8

function Rodar([string]$Programa, [string[]]$Argumentos) {
    # Muitos programas escrevem avisos normais na saída de erro; só o código de saída indica falha.
    $ErrorActionPreference = 'Continue'
    $Saida = & $Programa @Argumentos 2>&1 | ForEach-Object { "$_" }
    if ($LASTEXITCODE -ne 0) { throw (($Saida | Select-Object -Last 8) -join "`n") }
    $Saida
}
function Git([string[]]$Argumentos) { Rodar 'git.exe' (@('-C', $Repo, '-c', 'core.quotepath=false') + $Argumentos) }
function Parar([string]$Motivo) { Write-Host "PAROU: $Motivo"; exit 1 }

if (-not (Get-Command git.exe -ErrorAction SilentlyContinue)) { Parar 'o Git não está instalado neste computador.' }
$Repo = $PSScriptRoot
# O Git segue a junção de ~\.claude\skills e devolve a pasta verdadeira do repositório.
try { $Repo = [IO.Path]::GetFullPath("$(Git @('rev-parse', '--show-toplevel'))") }
catch { Parar "esta pasta não é um clone do GitHub (foi baixada como ZIP?): $PSScriptRoot" }
Write-Host "Computador: $env:COMPUTERNAME"
Write-Host "Pasta: $Repo"

$Ramo = "$(Git @('branch', '--show-current'))"
if ($Ramo -ne 'main') { Parar "a pasta está no ramo '$Ramo', e não no 'main'." }
try { Git @('fetch', '--quiet', 'origin', 'main') | Out-Null } catch { Parar "não consegui falar com o GitHub.`n$_" }

$Mudancas = @(Git @('status', '--porcelain', '--untracked-files=all'))
$AEnviar = @(Git @('log', '--format=%h %s', 'origin/main..HEAD'))
$AReceber = @(Git @('log', '--format=%h %s', 'HEAD..origin/main'))
function Mostrar([string]$Titulo, [string[]]$Linhas) {
    Write-Host "${Titulo}: $($Linhas.Count)"
    $Linhas | Select-Object -First 20 | ForEach-Object { Write-Host "  $_" }
}
Mostrar 'A receber do GitHub' $AReceber
Mostrar 'Commits daqui que faltam enviar' $AEnviar
Mostrar 'Arquivos mudados aqui sem commit' $Mudancas
if ($Conferir) { exit 0 }

if ($AReceber.Count) {
    if ($AEnviar.Count) {
        if ($Mudancas.Count) { Parar 'há novidades dos dois lados. Faça o commit das mudanças daqui e rode de novo.' }
        try { Git @('rebase', 'origin/main') | Out-Null }
        catch {
            $Erro = $_
            try { Git @('rebase', '--abort') | Out-Null } catch { }
            Parar "a mesma parte mudou nos dois computadores. Nada foi alterado aqui.`n$Erro"
        }
    } else {
        # Se um arquivo mudado aqui também mudou no GitHub, o Git recusa e não altera nada.
        try { Git @('merge', '--ff-only', 'origin/main') | Out-Null }
        catch { Parar "um arquivo mudado aqui também mudou no GitHub. Nada foi alterado.`n$_" }
    }
    Write-Host 'Novidades recebidas.'
}

# Mesmo sem novidades, refaz os links que faltarem nas IAs deste computador.
Rodar 'powershell.exe' @('-NoProfile', '-ExecutionPolicy', 'Bypass', '-File', "$Repo\instalar.ps1", '-SemMemoria') | ForEach-Object { Write-Host $_ }

# A memória roda de uma cópia fora do repositório, que precisa ser trocada à parte.
$Copia = Join-Path $env:USERPROFILE 'memoria-pcs'
if (Test-Path "$Copia\memoria-pcs.mjs") {
    $Velhos = @('memoria-pcs.mjs', 'opencode-lembrar.ts' | Where-Object {
        -not (Test-Path "$Copia\$_") -or (Get-FileHash "$Copia\$_").Hash -ne (Get-FileHash "$Repo\memoria\$_").Hash })
    if ($Velhos.Count) {
        $Node = @("$Copia\node\node.exe", (Get-Command node.exe -ErrorAction SilentlyContinue).Source) | Where-Object { $_ -and (Test-Path $_) } | Select-Object -First 1
        if (-not $Node) { Parar 'as skills estão em dia, mas falta o Node.js para atualizar a memória.' }
        try { Rodar $Node @("$Repo\memoria\memoria-pcs.mjs", 'instalar') | ForEach-Object { Write-Host "  $_" } }
        catch { Parar "as skills estão em dia, mas a memória não foi atualizada.`n$_" }
        Write-Host 'Programa da memória atualizado.'
    }
}

if ($AEnviar.Count -or $Mudancas.Count) { Write-Host 'FALTA ENVIAR: há mudanças que só existem neste computador.' }
else { Write-Host "Tudo igual ao GitHub ($(Git @('log', '-1', '--format=%h, %cd', '--date=format:%d/%m/%Y %H:%M')))." }
