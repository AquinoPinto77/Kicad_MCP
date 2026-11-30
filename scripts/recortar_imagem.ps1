<#
.SYNOPSIS
    Divide e amplia uma imagem de esquematico em quadrantes com sobreposicao (2x2 ou 3x2)
    usando apenas System.Drawing nativo do Windows (sem instalar pacotes).
.EXAMPLE
    powershell -ExecutionPolicy Bypass -File scripts/recortar_imagem.ps1 -Imagem ".\esquema.png" -Saida ".\recortes" -Cols 2 -Rows 2 -Escala 2
#>
param(
    [Parameter(Mandatory = $true)][string]$Imagem,
    [string]$Saida = ".\scratch\recortes",
    [int]$Cols = 2,
    [int]$Rows = 2,
    [double]$Escala = 2.0,
    [double]$Sobreposicao = 0.15
)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing

if (-not (Test-Path $Imagem)) {
    throw "Imagem nao encontrada: $Imagem"
}

New-Item -ItemType Directory -Force -Path $Saida | Out-Null
$src = [System.Drawing.Bitmap]::FromFile((Resolve-Path $Imagem))

try {
    $w = $src.Width
    $h = $src.Height
    $cellW = $w / $Cols
    $cellH = $h / $Rows
    $padX = [int]($cellW * $Sobreposicao)
    $padY = [int]($cellH * $Sobreposicao)

    $baseName = [System.IO.Path]::GetFileNameWithoutExtension($Imagem)
    $count = 0

    for ($r = 0; $r -lt $Rows; $r++) {
        for ($c = 0; $c -lt $Cols; $c++) {
            $x0 = [Math]::Max(0, [int]($c * $cellW) - $padX)
            $y0 = [Math]::Max(0, [int]($r * $cellH) - $padY)
            $x1 = [Math]::Min($w, [int](($c + 1) * $cellW) + $padX)
            $y1 = [Math]::Min($h, [int](($r + 1) * $cellH) + $padY)

            $cw = $x1 - $x0
            $ch = $y1 - $y0
            $dw = [int]($cw * $Escala)
            $dh = [int]($ch * $Escala)

            $dst = New-Object System.Drawing.Bitmap($dw, $dh)
            $g = [System.Drawing.Graphics]::FromImage($dst)
            $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
            $g.DrawImage($src, (New-Object System.Drawing.Rectangle(0, 0, $dw, $dh)), (New-Object System.Drawing.Rectangle($x0, $y0, $cw, $ch)), [System.Drawing.GraphicsUnit]::Pixel)
            $g.Dispose()

            $outFile = Join-Path $Saida "${baseName}_r${r}_c${c}.png"
            $dst.Save($outFile, [System.Drawing.Imaging.ImageFormat]::Png)
            $dst.Dispose()
            $count++
            Write-Output "Gerado: $outFile (${dw}x${dh})"
        }
    }
    Write-Output "Total de recortes: $count"
} finally {
    $src.Dispose()
}
