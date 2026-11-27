<#
.SYNOPSIS
    Configura automaticamente o ambiente KiCad 10 + MCP Konnect-EDA + Skills em um novo computador Windows.
.DESCRIPTION
    Execute este script na raiz da pasta KICAD_ANTYGRAVITY depois de copia-la (ou clona-la) para o novo PC.
#>

$ErrorActionPreference = "Stop"
$WorkspaceRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$KonnectExe = Join-Path $WorkspaceRoot "Repositorios GITHUB\Konnect-EDA\bin\konnect.exe"
$PcmZip = Join-Path $WorkspaceRoot "Repositorios GITHUB\Konnect-EDA\releases\konnect-pcm-v0.15.0-windows.zip"

Write-Host "=== Setup KICAD_ANTYGRAVITY em Novo Computador ===" -ForegroundColor Cyan
Write-Host "Pasta do workspace: $WorkspaceRoot"

# 1. Verificar KiCad 10
$kicadCli = Get-Command kicad-cli -ErrorAction SilentlyContinue
if (-not $kicadCli) {
    $kicadCli = Get-ChildItem "C:\Program Files\KiCad" -Recurse -Filter "kicad-cli.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
}
if ($kicadCli) {
    $ver = & $kicadCli.FullName --version
    Write-Host "[OK] KiCad encontrado: $($kicadCli.FullName) (v$ver)" -ForegroundColor Green
} else {
    Write-Warning "KiCad 10 nao encontrado. Instale o KiCad 10 em https://www.kicad.org/download/windows/ e ative 'Preferences -> Plugins -> Enable KiCad API'."
}

# 2. Verificar konnect.exe
if (-not (Test-Path $KonnectExe)) {
    throw "konnect.exe nao encontrado em: $KonnectExe"
}

# 3. Instalar skills no ~/.agents/skills
Write-Host "Instalando skills do Konnect para Codex/Antigravity..." -ForegroundColor Yellow
& $KonnectExe init --client codex

# 4. Instalar plugin PCM no KiCad 10
if (Test-Path $PcmZip) {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    $pluginDest = "$env:USERPROFILE\Documents\KiCad\10.0\3rdparty\plugins\com_github_mixelpixx_konnect"
    $resDest = "$env:USERPROFILE\Documents\KiCad\10.0\3rdparty\resources\com_github_mixelpixx_konnect"
    New-Item -ItemType Directory -Force -Path $pluginDest, $resDest | Out-Null

    $zip = [System.IO.Compression.ZipFile]::OpenRead($PcmZip)
    foreach ($entry in $zip.Entries) {
        if ([string]::IsNullOrEmpty($entry.Name)) { continue }
        if ($entry.FullName.StartsWith("plugins/")) {
            $rel = $entry.FullName.Substring("plugins/".Length).Replace('/', '\')
            $target = Join-Path $pluginDest $rel
            New-Item -ItemType Directory -Force -Path (Split-Path $target -Parent) | Out-Null
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
        } elseif ($entry.FullName.StartsWith("resources/")) {
            $rel = $entry.FullName.Substring("resources/".Length).Replace('/', '\')
            $target = Join-Path $resDest $rel
            New-Item -ItemType Directory -Force -Path (Split-Path $target -Parent) | Out-Null
            [System.IO.Compression.ZipFileExtensions]::ExtractToFile($entry, $target, $true)
        }
    }
    $zip.Dispose()
    Write-Host "[OK] Plugin PCM instalado em: $pluginDest" -ForegroundColor Green
}

# 5. Configurar mcp_config.json do Antigravity
$mcpDir = "$env:USERPROFILE\.gemini\config"
$mcpFile = Join-Path $mcpDir "mcp_config.json"
New-Item -ItemType Directory -Force -Path $mcpDir | Out-Null

if (Test-Path $mcpFile) {
    $cfg = Get-Content $mcpFile -Raw | ConvertFrom-Json
    if (-not $cfg.mcpServers) {
        $cfg | Add-Member -NotePropertyName "mcpServers" -NotePropertyValue ([PSCustomObject]@{})
    }
} else {
    $cfg = [PSCustomObject]@{ mcpServers = [PSCustomObject]@{} }
}

$konnectEntry = [PSCustomObject]@{ command = $KonnectExe }
if ($cfg.mcpServers.PSObject.Properties.Name -contains "konnect") {
    $cfg.mcpServers.konnect = $konnectEntry
} else {
    $cfg.mcpServers | Add-Member -NotePropertyName "konnect" -NotePropertyValue $konnectEntry
}

$cfg | ConvertTo-Json -Depth 10 | Set-Content $mcpFile -Encoding UTF8
Write-Host "[OK] MCP 'konnect' configurado em: $mcpFile" -ForegroundColor Green

Write-Host "`n=== Pronto! ===" -ForegroundColor Cyan
Write-Host "No KiCad 10: Preferences -> Plugins -> marque 'Enable KiCad API' e reinicie o KiCad."
Write-Host "Depois abra esta pasta no Antigravity (o AGENTS.md carregara tudo automaticamente)."
