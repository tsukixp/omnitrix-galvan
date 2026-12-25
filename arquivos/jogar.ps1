param([switch]$SoPonte)
. (Join-Path $PSScriptRoot 'comum.ps1')
try { $Host.UI.RawUI.WindowTitle = 'Omnitrix + GALVAN (deixe esta janela aberta)' } catch {}
$SUPREMOS = 'BigChill', 'Cannonbolt', 'EchoEcho', 'Humungousaur', 'Spidermonkey', 'Swampfire', 'Waybig', 'Wildmutt'
$RELOGIO = @{ PROTOTIPO = 'DA_Prototype'; RECALIBRADO = 'DA_Recalibrated'; COMPLETO = 'DA_Official' }

# clicar na janela do console congelava a ponte ("Selecionar"): desliga a edição rápida
try {
    Add-Type -Namespace K -Name C -MemberDefinition '[DllImport("kernel32.dll")] public static extern System.IntPtr GetStdHandle(int n); [DllImport("kernel32.dll")] public static extern bool GetConsoleMode(System.IntPtr h, out uint m); [DllImport("kernel32.dll")] public static extern bool SetConsoleMode(System.IntPtr h, uint m);'
    $h = [K.C]::GetStdHandle(-10); $m = [uint32]0
    if ([K.C]::GetConsoleMode($h, [ref]$m)) { [void][K.C]::SetConsoleMode($h, [uint32](([int64]$m -band (-bnot 0x40L)) -bor 0x80)) }
} catch {}

$w = if (Test-Path -LiteralPath $CONFIG) { Achar-Jogo }
if (-not $w) { Ruim 'Rode primeiro o 1-INSTALAR.bat.'; exit 1 }
$canal = Join-Path $w 'ue4ss\Mods\OmnitrixInscritos\canal'
$lista = Join-Path $canal 'lista.txt'; $pedido = Join-Path $canal 'pedido.txt'
if (-not (Test-Path -LiteralPath $canal) -or -not (Test-Path -LiteralPath (Join-Path $w 'dwmapi.dll'))) {
    if (Jogo-Aberto) { Ruim 'A ligação sumiu do jogo (ele foi atualizado?). Feche o GALVAN e abra o 2-JOGAR.bat de novo.'; exit 1 }
    Instalar-Mod $w; Bom 'Ligação recolocada no jogo.'
}
try { $udp = New-Object Net.Sockets.UdpClient $PORTA } catch { Ruim 'Já existe outra janela do JOGAR aberta. Use aquela.'; exit 1 }
$udp.Client.ReceiveTimeout = 500
# o Windows derruba o recebimento quando um relógio some no meio da conversa: ignora
try { [void]$udp.Client.IOControl(-1744830452, [byte[]](0, 0, 0, 0), $null) } catch {}

Write-Host ''; Write-Host '  OMNITRIX + GALVAN' -ForegroundColor Green
Diz 'Deixe esta janela aberta enquanto joga. Para sair, é só fechar.'; Write-Host ''
if (-not $SoPonte -and -not (Jogo-Aberto)) { Diz 'Abrindo o GALVAN...'; Start-Process -FilePath (Join-Path $w $EXE) -WorkingDirectory $w }

$vistos = New-Object System.Collections.Generic.Queue[string]
$livres = @(); $faltam = @(); $ult = $false; $aberto = $false; $dataLista = [datetime]::MinValue
$ouvi = [datetime]::MinValue; $relOn = $false; $jogoOn = $null; $inicio = Get-Date; $dica = $false

function Ler-Lista {
    # o mod reescreve a lista a cada 3 s: se ela está fresca, o jogo está aberto e respondendo
    $f = Get-Item -LiteralPath $lista -ErrorAction SilentlyContinue
    if (-not $f) { return }                                  # no meio da troca do arquivo: tenta na próxima volta
    $script:aberto = ((Get-Date) - $f.LastWriteTime).TotalSeconds -lt 12
    if ($f.LastWriteTime -eq $script:dataLista) { return }
    try { $l = [IO.File]::ReadAllLines($lista) } catch { return }
    $t = $l | Where-Object { $_ -like 'Transformations=*' } | Select-Object -First 1; if (-not $t) { return }
    $n = $t.Substring(16) -split ',' | Where-Object { $_ -match '^[\w-]+[+?-]$' }
    $antes = $script:livres
    $script:livres = @($n | Where-Object { $_.EndsWith('+') } | ForEach-Object { $_.Substring(0, $_.Length - 1) })
    $script:faltam = @($n | Where-Object { $_.EndsWith('-') } | ForEach-Object { $_.Substring(0, $_.Length - 1) })
    $script:ult = [bool]($l -match 'OmnitrixFeature_Ultimate\+'); $script:dataLista = $f.LastWriteTime
    if ($antes.Count) { foreach ($a in $script:livres) { if ($antes -notcontains $a) { Write-Host "  *** DNA NOVO: $a! Já está no relógio. ***" -ForegroundColor Cyan } } }
}
function Pedir($c) {
    for ($i = 0; $i -lt 20 -and (Test-Path -LiteralPath $pedido); $i++) { Start-Sleep -Milliseconds 50 }
    [IO.File]::WriteAllText("$pedido.tmp", "$c`n")
    if (Test-Path -LiteralPath $pedido) { Remove-Item -LiteralPath $pedido -Force -ErrorAction SilentlyContinue }
    try { [IO.File]::Move("$pedido.tmp", $pedido) } catch { Aviso 'O jogo não pegou o pedido. Tente de novo.' }
}

while ($true) {
    Ler-Lista
    if ($aberto -ne $jogoOn) {
        $jogoOn = $aberto
        if ($aberto) { Bom "Jogo respondendo: $($livres.Count) aliens desbloqueados ($($livres -join ', '))" } else { Diz 'Esperando o jogo...' }
    }
    if ($relOn -and ((Get-Date) - $ouvi).TotalSeconds -gt 15) { $relOn = $false; Diz 'O relógio saiu (app fechado ou tela apagada).' }
    if (-not $dica -and $ouvi -eq [datetime]::MinValue -and ((Get-Date) - $inicio).TotalSeconds -gt 60) {
        $dica = $true; Aviso 'Nenhum sinal do relógio. Abra o "Omnitrix GALVAN" nele e confira se está no MESMO Wi-Fi do PC.'
    }
    $de = New-Object Net.IPEndPoint ([Net.IPAddress]::Any), 0
    try { $b = $udp.Receive([ref]$de) } catch { continue }
    try { $ev = [Text.Encoding]::UTF8.GetString($b) | ConvertFrom-Json } catch { continue }
    if ($ev.e -eq 'oi') {
        $ouvi = Get-Date
        if (-not $relOn) { $relOn = $true; Bom "Relógio conectado ($($de.Address))" }
        $r = @{ e = 'lib'; aberto = $aberto; ult = $ult; livres = ($livres -join ','); faltam = ($faltam -join ',') } | ConvertTo-Json -Compress
        $r = [Text.Encoding]::UTF8.GetBytes($r); try { [void]$udp.Send($r, $r.Length, $de) } catch {}
        continue
    }
    if (-not $ev.id -or $vistos.Contains([string]$ev.id)) { continue }
    $vistos.Enqueue([string]$ev.id); if ($vistos.Count -gt 50) { [void]$vistos.Dequeue() }
    if ($ev.e -eq 'ben') { Diz 'voltou a ser o Ben'; Pedir 'ben' }
    elseif ($ev.e -eq 'alien') {
        $a = [string]$ev.jogo
        if ($livres -notcontains $a) { Aviso "$($ev.nome -replace '[^\w -]', '') ainda está bloqueado no jogo."; continue }
        if ($ev.ult) {
            if (-not $ult) { Aviso 'A forma suprema ainda está bloqueada no jogo.' }
            elseif ($SUPREMOS -notcontains $a) { Aviso "O GALVAN não tem o supremo de $a." }
            else { Write-Host "  >>> $a SUPREMO" -ForegroundColor Green; Pedir "ult $a" }
        } else { Write-Host "  >>> $a" -ForegroundColor Green; Pedir ("alien $a " + $RELOGIO[[string]$ev.modelo]).Trim() }
    }
}
