# Omnitrix + GALVAN

Transforme no relógio e veja acontecer no jogo.

O relógio só vira os aliens que **você já desbloqueou no GALVAN**. No começo são 4: Heatblast (Chama), XLR8, Four Arms (Quatro Braços) e Stinkfly (Besouro). Os outros aparecem com um cadeado. Desbloqueou um alien jogando? O relógio avisa na hora e ele já pode ser usado.

## O que você precisa

- Um relógio com **Wear OS 3 ou mais novo** (Galaxy Watch 4 em diante, Pixel Watch e outros). Testado no Galaxy Watch 8. Não funciona em Apple Watch nem em relógios sem Wear OS.
- Um PC com **Windows 10 ou 11**.
- O relógio e o PC **no mesmo Wi-Fi**.
- O **GALVAN**, grátis, em https://haezdev.itch.io/galvan (feito para a versão 0.19.4).

## Instalar (só uma vez)

### 1. Prepare o PC

1. Baixe o GALVAN, extraia o `.zip` e abra o jogo uma vez para ver se funciona. Depois feche.
2. Baixe o **`Omnitrix-GALVAN.zip`** na [página de downloads](https://github.com/tsukixp/omnitrix-galvan/releases/latest) e **extraia o `.zip` inteiro**. Não rode de dentro do zip.

### 2. Prepare o relógio

1. **Configurações > Sobre o relógio > Informações do software**. Toque **7 vezes** em "Versão do software".
2. Volte para **Configurações > Opções do desenvolvedor** e ligue **Depuração ADB**.
3. Entre em **Depuração sem fio** e ligue. Aceite a sua rede.
4. Toque em **Parear novo dispositivo**. Vai aparecer um código de 6 números. **Deixe essa tela aberta.**

Os nomes mudam um pouco de uma marca para outra.

### 3. Rode o instalador

1. Clique duas vezes em **`1-INSTALAR.bat`**.
2. Se o Windows pedir permissão, clique em **Sim**. É para o relógio conseguir falar com o PC.
3. Quando ele pedir, digite o **código de 6 números** do relógio.
4. Se ele não achar o relógio sozinho, vai pedir também o **endereço IP e porta**, que ficam na mesma tela do código (exemplo: `192.168.0.15:37123`).
5. Espere aparecer **TUDO PRONTO**.

Depois disso, desligue a "Depuração sem fio" no relógio. Ela só serve para instalar.

### Outro jeito: instalar o app pelo celular

Se o instalador não conseguir mandar o app para o relógio, dá para usar um celular Android:

1. No celular, baixe só o **`Omnitrix-GALVAN.apk`** na [página de downloads](https://github.com/tsukixp/omnitrix-galvan/releases/latest).
2. Instale no celular um app que envia APK para relógio, como o "Wear Installer 2" ou o "GeminiMan WearOS Manager", da Play Store.
3. Ligue a **Depuração sem fio** no relógio (passo 2 acima) e siga as instruções desse app para parear e enviar o APK.

Esses apps são de outras pessoas e este caminho não foi testado por nós. Mesmo assim, rode o `1-INSTALAR.bat` no PC: é ele que prepara o jogo. Quando ele pedir o código do relógio, pode fechar a janela.

## Jogar (todo dia)

1. Clique duas vezes em **`2-JOGAR.bat`**. Ele abre o jogo. Deixe a janela preta aberta.
2. No jogo, entre na sua aventura.
3. No relógio, abra o **Omnitrix GALVAN**. Vai aparecer "GALVAN CONECTADO".
4. Toque no relógio, escolha o alien girando o aro ou deslizando o dedo, e toque para transformar.
5. Para voltar a ser o Ben, toque de novo no relógio.

## O que aparece no relógio

| Aviso | O que quer dizer |
|---|---|
| **GALVAN CONECTADO** | Tudo certo, pode jogar. |
| **PC ENCONTRADO** | O PC respondeu, mas falta abrir o jogo. |
| **BLOQUEADO** | Você ainda não desbloqueou esse alien no jogo. |
| **EM BREVE** | O criador do GALVAN ainda não terminou esse alien. |
| **DNA DESBLOQUEADO!** | Você acabou de liberar um alien novo. |

## Deu errado? Veja aqui

**O Windows disse que o arquivo é perigoso.**
Aparece com qualquer programa pouco conhecido. Clique em "Mais informações" e "Executar assim mesmo". Se preferir, abra os arquivos da pasta `arquivos` no Bloco de Notas: dá para ler tudo o que eles fazem.

**O antivírus apagou um arquivo.**
O `dwmapi.dll` é o carregador de mods UE4SS, de código aberto, e alguns antivírus desconfiam dele. Restaure o arquivo ou baixe o `.zip` de novo.

**O instalador diz que não achou o GALVAN.**
Ele abre uma janela para você escolher. Aponte para o `Galvan.exe`, dentro da pasta que você extraiu.

**O instalador não acha o relógio.**
- O PC e o relógio estão no mesmo Wi-Fi? Rede de visitante costuma bloquear.
- A tela do código está aberta no relógio?
- Tem VPN ligada no PC? Desligue.

**"Não pareou".**
O código muda toda vez. Toque de novo em "Parear novo dispositivo" e use o número novo.

**Não conecta (mas pareou).**
São **duas portas diferentes**: uma na tela do código e outra na tela anterior, "Depuração sem fio". Para conectar, use a da tela anterior.

**Instalou, mas o relógio não mostra "GALVAN CONECTADO".**
1. A janela do `2-JOGAR.bat` está aberta?
2. O Wi-Fi do relógio está ligado? Alguns relógios ficam só no Bluetooth do celular.
3. Rode o `1-INSTALAR.bat` de novo e clique em **Sim** quando o Windows pedir permissão.
4. Usa outro antivírus? Libere a porta **UDP 47111** nele.
5. Alguns roteadores têm "isolamento de clientes" ou "AP isolation". Desligue essa opção.

**Conectou, mas o jogo não transforma.**
Entre na aventura primeiro. No menu do jogo ele não transforma.

**Apareceu "BLOQUEADO", mas eu tenho esse alien.**
Carregue o seu progresso no jogo e espere uns 5 segundos. O relógio atualiza sozinho.

**A forma suprema não funciona.**
Ela também precisa ser desbloqueada no jogo, e só existe no modelo Recalibrado do relógio.

**Parou depois que o GALVAN atualizou.**
Rode o `1-INSTALAR.bat` de novo. Se continuar, a versão nova do jogo ainda não é compatível.

**Posso perder meu progresso?**
Nada aqui mexe no arquivo do seu progresso nem desbloqueia nada. Mesmo assim, guarde uma cópia da pasta `%LOCALAPPDATA%\Galvan\Saved` antes.

**Como tiro tudo?**
Rode o `DESINSTALAR.bat` e desinstale o "Omnitrix GALVAN" no relógio.

## Créditos

Projeto de fã, gratuito e sem fins lucrativos. Ben 10 e Omnitrix pertencem à Cartoon Network / Warner Bros. Discovery.
GALVAN: Haez (haezdev). Omnimatrix, app original para relógio: arte usada com permissão do criador. Carregador de mods: UE4SS (licença MIT, incluída).
