param([string]$Jogo)
. (Join-Path $PSScriptRoot 'comum.ps1')
$w = if ($Jogo) { $Jogo } else { Achar-Jogo }
if (-not $w) { Ruim 'Não achei o jogo.'; exit 1 }
while ((-not $Jogo) -and (Jogo-Aberto)) { Aviso 'Feche o GALVAN e aperte Enter.'; [void](Read-Host) }
$u = Join-Path $w 'ue4ss'; $meu = Join-Path $u 'Mods\OmnitrixInscritos'
if (Test-Path -LiteralPath $meu) { Remove-Item -LiteralPath $meu -Recurse -Force }
$lista = Join-Path $u 'Mods\mods.txt'
if (Test-Path -LiteralPath $lista) {
    $l = @(Get-Content -LiteralPath $lista | Where-Object { $_ -notmatch '^\s*OmnitrixInscritos\s*:' })
    [IO.File]::WriteAllLines($lista, [string[]]$l, (New-Object Text.ASCIIEncoding))
}
# só tira o UE4SS se foi este instalador que colocou e não sobrou nenhum outro mod
$outros = @(Get-ChildItem -LiteralPath (Join-Path $u 'Mods') -Directory -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne 'shared' })
if ((Test-Path -LiteralPath (Join-Path $u 'instalado-pelo-omnitrix.txt')) -and $outros.Count -eq 0) {
    Remove-Item -LiteralPath $u -Recurse -Force; Remove-Item -LiteralPath (Join-Path $w 'dwmapi.dll') -Force
}
Bom 'Jogo de volta ao que era. Seu progresso não foi mexido.'
Diz 'No relógio, desinstale o "Omnitrix GALVAN" como qualquer app.'
