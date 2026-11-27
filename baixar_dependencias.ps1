<#
.SYNOPSIS
    Baixa o Konnect-EDA v0.15.0 e os projetos de exemplo em um computador novo, e executa a instalacao.
.PARAMETER ComExemplos
    Se informado (-ComExemplos), tambem clona os repositorios de referencia em Projetos_Exemplos_IA/.
#>
param(
    [switch]$ComExemplos
)

$ErrorActionPreference = "Stop"
$WorkspaceRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$KonnectDir = Join-Path $WorkspaceRoot "Repositorios GITHUB\Konnect-EDA"
$BinDir = Join-Path $KonnectDir "bin"
$RelDir = Join-Path $KonnectDir "releases"

New-Item -ItemType Directory -Force -Path $BinDir, $RelDir | Out-Null

Write-Host "=== 1. Baixando Konnect-EDA v0.15.0 ===" -ForegroundColor Cyan
$WinZip = Join-Path $RelDir "konnect-v0.15.0-x86_64-pc-windows-msvc.zip"
$PcmZip = Join-Path $RelDir "konnect-pcm-v0.15.0-windows.zip"

if (-not (Test-Path $WinZip)) {
    Invoke-WebRequest -Uri "https://github.com/Orchis-ai-LLC/Konnect-EDA/releases/download/v0.15.0/konnect-v0.15.0-x86_64-pc-windows-msvc.zip" -OutFile $WinZip
}
if (-not (Test-Path $PcmZip)) {
    Invoke-WebRequest -Uri "https://github.com/Orchis-ai-LLC/Konnect-EDA/releases/download/v0.15.0/konnect-pcm-v0.15.0-windows.zip" -OutFile $PcmZip
}
Expand-Archive -Path $WinZip -DestinationPath $BinDir -Force

if ($ComExemplos) {
    Write-Host "=== 2. Clonando projetos de referencia em Projetos_Exemplos_IA ===" -ForegroundColor Cyan
    $ExBase = Join-Path $WorkspaceRoot "Projetos_Exemplos_IA"
    New-Item -ItemType Directory -Force -Path $ExBase | Out-Null
    $Repos = @{
        "Glasgow"       = "https://github.com/GlasgowEmbedded/glasgow.git"
        "HackRF"        = "https://github.com/greatscottgadgets/hackrf.git"
        "CIAA-Hardware" = "https://github.com/ciaa/Hardware.git"
        "HadesFCS"      = "https://github.com/pms67/HadesFCS.git"
        "OLINUXINO-master" = "https://github.com/OLIMEX/OLINUXINO.git"
    }
    foreach ($name in $Repos.Keys) {
        $dest = Join-Path $ExBase $name
        if (-not (Test-Path "$dest\.git")) {
            Write-Host "Clonando $name..."
            git clone --depth 1 $Repos[$name] $dest
        }
    }
}

Write-Host "=== 3. Executando instalar_em_novo_pc.ps1 ===" -ForegroundColor Cyan
& (Join-Path $WorkspaceRoot "instalar_em_novo_pc.ps1")
