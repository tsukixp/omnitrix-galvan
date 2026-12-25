# funções usadas pelo instalador e pelo JOGAR
$ErrorActionPreference = 'Stop'
$AQUI = $PSScriptRoot
$CONFIG = Join-Path $AQUI 'config.txt'
$PORTA = 47111
$EXE = 'Galvan-Win64-Shipping.exe'
function Titulo($t) { Write-Host ''; Write-Host "  $t" -ForegroundColor Green; Write-Host ('  ' + ('-' * $t.Length)) -ForegroundColor DarkGreen }
function Bom($t)   { Write-Host "  [ok] $t" -ForegroundColor Green }
function Aviso($t) { Write-Host "  [!]  $t" -ForegroundColor Yellow }
function Ruim($t)  { Write-Host "  [X]  $t" -ForegroundColor Red }
function Diz($t)   { Write-Host "       $t" -ForegroundColor Gray }

function Achar-Jogo {
    # devolve a pasta Galvan\Binaries\Win64
    if (Test-Path -LiteralPath $CONFIG) {
        $p = Get-Content -LiteralPath $CONFIG -Encoding UTF8 -TotalCount 1
        if ($p -and (Test-Path -LiteralPath (Join-Path $p $EXE))) { return $p }
    }
    $r = Get-Process 'Galvan-Win64-Shipping' -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($r -and $r.Path) { return (Split-Path -Parent $r.Path) }
    Diz 'Procurando o GALVAN no computador...'
    $onde = @((Join-Path $env:USERPROFILE 'Downloads'), [Environment]::GetFolderPath('Desktop'), [Environment]::GetFolderPath('MyDocuments'), (Split-Path -Parent (Split-Path -Parent $AQUI)))
    $onde += Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free } | ForEach-Object { ($_.Root + 'Jogos'), ($_.Root + 'Games') }
    foreach ($o in ($onde | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -Unique)) {
        $a = Get-ChildItem -LiteralPath $o -Filter $EXE -Recurse -Depth 6 -File -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($a) { return $a.DirectoryName }
    }
    Aviso 'Não achei sozinho. Vai abrir uma janela: escolha o Galvan.exe (dentro da pasta do jogo).'
    Add-Type -AssemblyName System.Windows.Forms
    $d = New-Object System.Windows.Forms.OpenFileDialog
    $d.Title = 'Escolha o Galvan.exe'; $d.Filter = 'GALVAN|Galvan*.exe'
    if ($d.ShowDialog() -ne 'OK') { return $null }
    $a = Get-ChildItem -LiteralPath (Split-Path -Parent $d.FileName) -Filter $EXE -Recurse -File -ErrorAction SilentlyContinue | Select-Object -First 1
    if ($a) { return $a.DirectoryName }
    return $null
}

function Jogo-Aberto { [bool](Get-Process 'Galvan-Win64-Shipping' -ErrorAction SilentlyContinue) }

function Instalar-Mod($w) {
    # UE4SS (carregador de mods) só se a pessoa ainda não tiver; os outros mods dela continuam como estão
    if (-not (Test-Path -LiteralPath (Join-Path $w 'ue4ss\UE4SS.dll'))) {
        Copy-Item -Path (Join-Path $AQUI 'ue4ss\*') -Destination $w -Recurse -Force
        Set-Content -LiteralPath (Join-Path $w 'ue4ss\instalado-pelo-omnitrix.txt') -Value 'UE4SS colocado pelo instalador do Omnitrix.' -Encoding UTF8
    }
    $mods = Join-Path $w 'ue4ss\Mods'; $meu = Join-Path $mods 'OmnitrixInscritos'
    New-Item -ItemType Directory -Force -Path (Join-Path $meu 'Scripts'), (Join-Path $meu 'canal') | Out-Null
    Copy-Item -LiteralPath (Join-Path $AQUI 'mod\OmnitrixInscritos\Scripts\main.lua') -Destination (Join-Path $meu 'Scripts\main.lua') -Force
    $lista = Join-Path $mods 'mods.txt'; $l = @()
    if (Test-Path -LiteralPath $lista) { $l = @(Get-Content -LiteralPath $lista) }
    if (-not ($l -match '^\s*OmnitrixInscritos\s*:\s*1')) {
        $l = @('OmnitrixInscritos : 1') + @($l | Where-Object { $_ -notmatch '^\s*OmnitrixInscritos\s*:' })
        [IO.File]::WriteAllLines($lista, [string[]]$l, (New-Object Text.ASCIIEncoding))
    }
}
