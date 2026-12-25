param([string]$Jogo, [switch]$SemRelogio, [switch]$SemFirewall)
. (Join-Path $PSScriptRoot 'comum.ps1')
try { $Host.UI.RawUI.WindowTitle = 'Omnitrix + GALVAN - instalador' } catch {}
Write-Host ''; Write-Host '  OMNITRIX + GALVAN' -ForegroundColor Green; Diz 'Instala a ligação no jogo e o Omnitrix no seu relógio.'

try {
# ---------------------------------------------------------------- 1. jogo
Titulo 'PASSO 1 de 3 - o jogo'
$w = if ($Jogo) { $Jogo } else { Achar-Jogo }
if (-not $w) { Ruim 'Sem o GALVAN não dá para continuar. Baixe grátis em https://haezdev.itch.io/galvan, extraia o .zip e rode de novo.'; exit 1 }
Bom "GALVAN em $w"
while ((-not $Jogo) -and (Jogo-Aberto)) { Aviso 'O jogo está aberto. Salve, feche o GALVAN e aperte Enter.'; [void](Read-Host) }
Instalar-Mod $w
if (-not $Jogo) { [IO.File]::WriteAllText($CONFIG, $w, (New-Object Text.UTF8Encoding $false)) }
Bom 'Ligação com o relógio instalada no jogo (nada é desbloqueado: vale o seu progresso).'

# ---------------------------------------------------------------- 2. firewall
function Porta-Liberada { $ErrorActionPreference = 'Continue'; [void](netsh advfirewall firewall show rule name="Omnitrix GALVAN" 2>&1); return ($LASTEXITCODE -eq 0) }
Titulo 'PASSO 2 de 3 - deixar o relógio falar com o PC'
if ($SemFirewall) { Diz 'pulado' }
elseif (Porta-Liberada) { Bom 'O Windows já deixa.' }
else {
    Diz 'O Windows vai pedir permissão. Clique em SIM (libera só a porta do relógio, só na sua rede).'
    $c = "New-NetFirewallRule -DisplayName 'Omnitrix GALVAN' -Direction Inbound -Protocol UDP -LocalPort $PORTA -RemoteAddress LocalSubnet -Action Allow -Profile Any"
    try {
        $p = Start-Process powershell -Verb RunAs -Wait -PassThru -WindowStyle Hidden -ArgumentList '-NoProfile', '-Command', "`"`$ErrorActionPreference='Stop'; $c`""
        if ($p.ExitCode -eq 0 -or (Porta-Liberada)) { Bom 'Liberado.' }
        else { Aviso 'Não consegui liberar. Se o relógio não conectar, veja o LEIA-ME.' }
    } catch { Aviso 'Você não autorizou. Se o relógio não conectar, rode este instalador de novo e clique em SIM.' }
}

# ---------------------------------------------------------------- 3. relógio
if ($SemRelogio) { Diz 'Relógio pulado.'; exit 0 }
Titulo 'PASSO 3 de 3 - o Omnitrix no relógio'
$adb = @((Join-Path $AQUI 'platform-tools\adb.exe'), (Join-Path $env:LOCALAPPDATA 'Android\Sdk\platform-tools\adb.exe')) | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (-not $adb) {
    Diz 'Baixando do Google a ferramenta oficial que envia apps para o relógio...'
    [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; $ProgressPreference = 'SilentlyContinue'
    $z = Join-Path $AQUI 'platform-tools.zip'
    Invoke-WebRequest -UseBasicParsing 'https://dl.google.com/android/repository/platform-tools-latest-windows.zip' -OutFile $z
    Expand-Archive -LiteralPath $z -DestinationPath $AQUI -Force; Remove-Item -LiteralPath $z
    $adb = Join-Path $AQUI 'platform-tools\adb.exe'
}
function Usar-Adb { $ErrorActionPreference = 'Continue'; $s = & $adb @args 2>&1 | ForEach-Object { "$_" }; return ($s -join "`n") }
function Achar-Relogio {
    foreach ($l in (Usar-Adb devices) -split "`n") {
        if ($l -match '^(\S+)\s+device\s*$') { $s = $Matches[1]; if ((Usar-Adb -s $s shell getprop ro.build.characteristics) -match 'watch') { return $s } }
    }
}
function Endereco($tipo) { foreach ($l in (Usar-Adb mdns services) -split "`n") { if ($l -match "_adb-tls-$tipo\._tcp\.?\s+(\d+\.\d+\.\d+\.\d+:\d+)") { return $Matches[1] } } }
function Pergunta($t, $regra, $ex) { while ($true) { $r = "$(Read-Host "       $t")".Trim(); if ($r -match $regra) { return $r }; Aviso "Não entendi. Exemplo: $ex" } }
function Conectar { $e = Endereco 'connect'; if ($e) { [void](Usar-Adb connect $e) }; Start-Sleep 1; Achar-Relogio }

[void](Usar-Adb start-server); Start-Sleep 2
$rel = Achar-Relogio; if (-not $rel) { $rel = Conectar }
if (-not $rel -and (Usar-Adb devices) -match '\soffline') {
    # já pareado, mas o relógio dormiu e derrubou o Wi-Fi
    Aviso 'O relógio já foi pareado, mas está dormindo. Acenda a tela dele e deixe acesa.'
    for ($k = 0; $k -lt 15 -and -not $rel; $k++) { [void](Usar-Adb reconnect offline); Start-Sleep 2; $rel = Conectar }
}
if (-not $rel) {
    Write-Host ''
    Diz 'NO RELÓGIO (só na primeira vez), no mesmo Wi-Fi do PC:'
    Diz ' 1. Configurações > Sobre o relógio > Informações do software'
    Diz ' 2. Toque 7 vezes em "Versão do software" (libera as Opções do desenvolvedor)'
    Diz ' 3. Volte em Configurações > Opções do desenvolvedor > ligue "Depuração ADB"'
    Diz ' 4. Entre em "Depuração sem fio", ligue e aceite a rede'
    Diz ' 5. Toque em "Parear novo dispositivo". Aparece um CÓDIGO de 6 números. Deixe essa tela aberta.'
    Write-Host ''
    for ($i = 1; $i -le 5 -and -not $rel; $i++) {
        $cod = Pergunta 'Digite o CÓDIGO de 6 números' '^\d{6}$' '123456'
        $e = Endereco 'pairing'
        if (-not $e) {
            Diz 'Não achei o relógio sozinho. Preciso do endereço que aparece junto do código.'
            $e = Pergunta 'Endereço IP e porta' '^\d+\.\d+\.\d+\.\d+:\d+$' '192.168.0.15:37123'
        }
        $r = Usar-Adb pair $e $cod
        if ($r -notmatch 'Successfully paired') { Ruim 'Não pareou. O código muda toda vez: toque de novo em "Parear novo dispositivo" e use o código novo.'; continue }
        Bom 'Pareado!'
        for ($k = 0; $k -lt 8 -and -not $rel; $k++) { $rel = Conectar }
        if (-not $rel) {
            Diz 'Volte UMA tela no relógio (Depuração sem fio). Lá tem outro endereço, com outra porta.'
            $e = Pergunta 'Endereço IP e porta' '^\d+\.\d+\.\d+\.\d+:\d+$' '192.168.0.15:41234'
            [void](Usar-Adb connect $e); Start-Sleep 1; $rel = Achar-Relogio
        }
    }
}
if (-not $rel) { Ruim 'Não consegui conectar no relógio. Veja "Não conecta" no LEIA-ME e rode de novo.'; exit 1 }
Bom ('Relógio conectado: ' + (Usar-Adb -s $rel shell getprop ro.product.model))
Diz 'Enviando o Omnitrix (30 MB, pode levar alguns minutos pelo Wi-Fi). Deixe a tela do relógio acesa...'
$r = Usar-Adb -s $rel install -r (Join-Path $AQUI 'Omnitrix-GALVAN.apk')
if ($r -notmatch 'Success') {
    if ($r -match 'UPDATE_INCOMPATIBLE') { Ruim 'Já existe outra versão do Omnitrix GALVAN no relógio. Desinstale pelo relógio e rode de novo.' }
    elseif ($r -match 'INSUFFICIENT_STORAGE') { Ruim 'O relógio está sem espaço. Apague algum app ou música e rode de novo.' }
    elseif ($r -match 'OLDER_SDK') { Ruim 'Este relógio é antigo demais: precisa de Wear OS 3 ou mais novo.' }
    else { Ruim 'O relógio recusou:'; Diz $r }
    exit 1
}
Bom 'Omnitrix instalado no relógio!'
[void](Usar-Adb -s $rel shell am start -n com.smartwatch.omnitrix.galvan/com.smartwatch.omnitrix.MainActivity)
Titulo 'TUDO PRONTO'
Diz 'Agora abra o 2-JOGAR.bat. Ele abre o jogo e liga o relógio.'
Diz 'Dica: desligue a "Depuração sem fio" no relógio. Ela só serve para instalar e gasta bateria.'
} catch { Ruim "Deu um erro: $($_.Exception.Message)"; Diz 'Tire uma foto desta tela e veja o LEIA-ME.'; exit 1 }
