# nixos-adv-br

> [!WARNING]
> **Projeto descontinuado e arquivado (novembro de 2026).** Para uma estação de trabalho de advogado no Linux, o caminho recomendado é um sistema atômico pronto, como o [Bluefin](https://projectbluefin.io) ou o Fedora Silverblue, com o [Tessera](https://github.com/pedrohqb/tessera) e os programas jurídicos em Flatpak, do [FlatPark](https://github.com/flatpark/flatpark). Este repositório fica como referência, só para leitura.

Estação de trabalho **NixOS para advogados**: o sistema pronto para o dia a dia da advocacia no Brasil, com certificado digital (token ou cartão), PJe, e-SAJ e os programas de escritório.

Você instala o NixOS pelo instalador gráfico, como qualquer sistema, e depois roda **um comando**. O resto vem sozinho e se mantém atualizado.

## O que vem

- **GNOME completo**, com todos os aplicativos padrão: Arquivos, Editor de Texto, Papers (PDF), Calendário, Contatos, Digitalizador de Documentos, Calculadora, Clima, Mapas e os demais. A tela de aplicativos fica sem pastas, com tudo em ordem alfabética, e o modo escuro vem ligado, também nos programas em Qt (os do KDE e outros), que ganham a cara do GNOME.
- **Boot gráfico** com Plymouth, que também pede a senha do disco criptografado.
- **Extensões do GNOME** já ligadas: Dash to Dock (dock fixa), Blur my Shell (desfoque no painel e na visão geral), AppIndicator (ícones de Teams, Telegram, KeePassXC e outros na barra de cima, para continuarem rodando com a janela fechada), Alphabetical App Grid (aplicativos em ordem alfabética) e Weather O'Clock (o tempo ao lado do relógio; escolha a cidade no aplicativo Clima). Cada uma pode ser desligada no aplicativo Extensões.
- **Doca** já arrumada: Firefox, Evolution, WhatsApp (ZapZap), Spotify, KeePassXC, Claude, ChatGPT, Antigravity, Arquivos e Terminal (o que não estiver instalado não aparece). **Programas padrão** por tipo de arquivo (PDF no Papers, `.docx` no Writer, links no navegador), botões de minimizar e maximizar nas janelas e **Encerrar sessão** sempre no menu de desligar.
- **Papéis de parede** da coleção [dwt1/wallpapers](https://gitlab.com/dwt1/wallpapers), todos instalados, com um deles como padrão; os demais ficam em Configurações > Aparência.
- **Terminal Ptyxis**, além do Console, com o atalho **Ctrl+Alt+T**: abre direto nos contêineres do Distrobox e do Podman.
- **Gradia**, para capturas de tela com recorte, setas e destaques: **Ctrl+Print** tira a captura e já a abre nele (a tecla Print continua com a captura do GNOME).
- **Certificado digital**
  - [Tessera](https://github.com/pedrohqb/tessera), o hub de tokens e cartões, com os drivers SafeNet, SafeSign, SerproID e ePass2003. O OpenSC, que atende muitos outros tokens e cartões, já vem embutido.
  - Os assinadores web **Web PKI**, **Softplan WebSigner** e **Certisign WebSigner**, usados no e-SAJ e em outros sistemas, já ligados aos navegadores. Os programas vêm das extensões do Tessera no FlatPark, que acompanham as versões dos fornecedores.
  - **PJeOffice Pro**, para o PJe, e, opcionalmente, o **PJe-Calc**.
  - O serviço de leitura de cartão (pcscd).
- **Navegadores** Firefox, Chromium e Brave, nativos. O Google Chrome e o Edge são opcionais.
- **Escritório**: LibreOffice, com verificação ortográfica em português, ONLYOFFICE, que abre os `.docx` com a mesma cara do Word, e Joplin, para notas. Vêm também as fontes Arial, Times New Roman e Verdana, e equivalentes do Calibri e do Cambria.
- **PDF**: PDF Arranger e PDFsam, para juntar, separar e reordenar páginas; OCRmyPDF, que torna pesquisável o PDF escaneado (português e inglês); e pdfgrep, para busca.
- **E-mail e comunicação**: Evolution com Exchange e Microsoft 365, Microsoft Teams, Zoom, WhatsApp (ZapZap) e Telegram.
- **KeePassXC**, para senhas, o cliente do **OneDrive**, o **Backups** do GNOME (cópia de segurança dos arquivos), o Gerenciador de arquivos compactados (zip, rar, 7z) e o Discos.
- **Sistema e manutenção**: Extension Manager (extensões do GNOME), Mission Center (monitor do sistema), Warehouse (Flatpaks), Gear Lever (AppImages) e pavucontrol (som por aplicativo); no terminal, GraphicsMagick, rdfind, ripgrep e sysbench.
- **Impressora e scanner**, inclusive os de rede e os que funcionam sem driver, com os drivers HP, Epson (inclusive EcoTank), Brother a laser, Gutenprint e Foomatic.
- **Impressora virtual "PDF"**, que salva na pasta PDF da pasta pessoal: serve para qualquer programa, inclusive os em Java.
- **Firewall firewalld**: fechado para entrada, com o programa Firewall para ajustes.
- **VPN** OpenVPN, L2TP/IPsec, Cisco AnyConnect (OpenConnect) e WireGuard, configuradas em Configurações > Rede.
- **Fontes** Noto (com emoji), DejaVu, Open Sans e equivalentes do Book Antiqua, Palatino, Bookman e Century Gothic, além das do Word. **Bluetooth**, **atualização de firmware** (BIOS, SSD e outros) e memória comprimida (zram).
- **Atualização automática** semanal do sistema e dos programas. A nova versão entra no boot seguinte e não interrompe o trabalho. Se uma atualização falhar, aparece um aviso na tela, e o sistema continua o mesmo. Se algo der errado depois, basta escolher a versão anterior no menu de boot.
- **Pronto para máquina virtual**: as ferramentas de convidado do GNOME Boxes e do virt-manager (QEMU), do VirtualBox, do VMware e do Hyper-V já vêm ligadas, para a tela acompanhar o tamanho da janela, copiar e colar entre a VM e o computador e usar pastas compartilhadas. No QEMU, use o vídeo **Virtio** (o padrão do GNOME Boxes).
- **Extras**, por categoria, escolhidos numa janela durante a instalação (e depois no `adv-br.nix`; veja [Opções](#opções)):
  - **inteligência artificial** (ligada): Claude, ChatGPT, Antigravity (a central de agentes do Google), Claude Code, Codex e o Antigravity CLI (`agy`, instalado pelo instalador da Google na primeira sessão e atualizado pelo próprio `agy update`);
  - **áudio e vídeo:** Audacity, Kdenlive e OBS Studio;
  - **comunicação:** Discord;
  - **desenvolvimento:** Git, GitHub CLI, Node.js e Meld;
  - **estudo e leitura:** BibleTime;
  - **gravação de mídias:** Brasero (CD, DVD e Blu-ray) e Impression (ISO em pendrive);
  - **imagens e fotografia:** GIMP, Pinta e Shotwell;
  - **internet:** qBittorrent e yt-dlp;
  - **música e rádio:** Spotify e Shortwave;
  - **virtualização e contêineres:** virt-manager (com o TPM do Windows 11 e o token passando para dentro da VM pelo USB), Bottles, DistroShelf e Distrobox (com Podman) e Waydroid, para apps de Android (rode `sudo waydroid init` uma vez);
  - **celular:** GSConnect, que integra o celular ao GNOME (notificações, arquivos, área de transferência), com o app KDE Connect no Android ou no iPhone;
  - **PJe-Calc**, da Justiça do Trabalho;
  - **terminal** (ligada), com as ferramentas de uso diário: btop, fastfetch, duf, micro, tree, pv, rsync, wget, unzip, unrar, lsusb, lspci e dig, mais `locate`, `nh` (`nh os switch` aplica o sistema com saída legível), `nvd` (mostra o que mudou entre duas versões) e pastas de rede NFS. Para um comando de diagnóstico que não vem instalado, `nix shell nixpkgs#hdparm` (por exemplo) o traz na hora;
  - **jogos:** Steam (com gamescope e GameMode), Heroic, Lutris, MangoHud, GOverlay e ProtonPlus; SuperTuxKart, Extreme Tux Racer, Kolf, 0 A.D., Augustus, OpenRCT2, SuperTux e Xonotic.

Os programas são **nativos** (do nixpkgs) sempre que possível. Em Flatpak só vai o que não existe no nixpkgs: o Tessera, com os drivers dos tokens e os programas dos assinadores web, o PJeOffice Pro, o PJe-Calc, o Flatseal (permissões dos Flatpaks) e, com `extras.ia`, o Claude, o ChatGPT e o Antigravity.

## Instalação

### 1. Instale o NixOS

1. Baixe a **ISO gráfica** do NixOS 26.05 em <https://nixos.org/download/> e grave num pendrive. O [Ventoy](https://www.ventoy.net/) ou o [Fedora Media Writer](https://fedoraproject.org/workstation/download) servem.
2. Dê boot pelo pendrive e siga o instalador:
   - Idioma e teclado: português do Brasil e ABNT2 (ou o teclado que você usa).
   - Área de trabalho: **GNOME**.
   - Marque **"Permitir software não livre"** (*Allow unfree software*).
   - Para criptografar o disco, o que é recomendado em notebook, marque **"Criptografar o sistema"** na tela de partições.
3. Reinicie e entre com o seu usuário.

### 2. Rode o comando

Conecte-se à internet, abra o **Console** (o terminal do GNOME) e rode:

```
sudo nix --extra-experimental-features "nix-command flakes" run --refresh github:pedrohqb/nixos-adv-br/estavel
```

Ele pede a sua senha e abre uma janela com os programas extras (inteligência artificial, jogos, máquinas virtuais etc.): marque os que quiser e clique em **Instalar**. Depois, leva um bom tempo na primeira vez, porque baixa os programas. Quando terminar, reinicie.

Os programas em Flatpak (Tessera e PJeOffice Pro, entre outros) são instalados em segundo plano depois do boot, assim que houver internet. Pode levar alguns minutos até aparecerem no menu.

### 3. Configure o seu token

Abra o **Tessera** e siga as instruções. Ele mostra o token conectado e, na aba de **apps nativos**, liga o token aos navegadores, ao LibreOffice e ao Evolution, com um botão para cada um. O PJeOffice Pro fica na aba de Flatpaks.

### 4. Assinadores web (e-SAJ e outros)

Os programas dos assinadores já estão instalados e ligados aos navegadores. Falta só a extensão de cada um, no navegador:

1. Entre no site (o e-SAJ, por exemplo). Quando ele pedir, instale a extensão da loja do navegador e reinicie o navegador.
2. Na primeira vez, abra as configurações da extensão (Web PKI ou WebSigner), aba "Cripto Dispositivos", e marque **"Dispositivos SafeSign AET"**. No Certisign WebSigner, a opção é **"SafeSign"**. É por ela que o assinador enxerga os tokens do Tessera, de qualquer marca. Isso se faz uma vez em cada navegador.

## Opções

As suas escolhas ficam em `/etc/nixos/adv-br.nix`. Para mudar algo, abra o arquivo:

```
sudo nano /etc/nixos/adv-br.nix
```

Salve e aplique:

```
sudo nixos-rebuild switch --flake /etc/nixos#adv-br
```

| Opção | O que faz | Padrão |
|---|---|---|
| `tokens` | drivers do seu token: `"safenet"`, `"safesign"`, `"serproid"`, `"epass2003"` e `"remoteid"` (certificado em nuvem da Certisign, experimental) | todos, menos o RemoteID |
| `navegadores` | nativos: `"firefox"`, `"chromium"`, `"chrome"`, `"brave"`, `"edge"` | Firefox, Chromium e Brave |
| `assinadoresWeb` | `"webpki"` (Lacuna Web PKI), `"softplan"` (Softplan WebSigner, do e-SAJ), `"certisign"` (Certisign WebSigner) | os três |
| `extras` | programas além da instalação básica, por categoria: `ia`, `terminal`, `pjecalc`, `audioVideo`, `comunicacao`, `desenvolvimento`, `estudo`, `gravacao`, `imagens`, `internet`, `musica`, `virtualizacao`, `celular` e `jogos` (veja acima); `extras = true;` liga todas | `ia` e `terminal` |
| `atualizacaoAutomatica` | atualização semanal do sistema | sim |
| `usuarios` | quem tem acesso ao scanner, à impressora e às máquinas virtuais | o seu usuário |

Por exemplo, para deixar só o driver do seu token SafeNet e acrescentar o PJe-Calc:

```nix
tokens = [ "safenet" ];
extras.pjecalc = true;
```

Ou, para ligar os jogos e as máquinas virtuais:

```nix
extras.jogos = true;
extras.virtualizacao = true;
```

### Programas adicionais

No fim do `adv-br.nix` há duas listas prontas para outros programas: `environment.systemPackages`, para os nativos (procure o nome em <https://search.nixos.org/packages>), e `services.flatpak.packages`, para os do Flathub (pelo nome que aparece no fim do endereço da página do programa em <https://flathub.org>). Por exemplo:

```nix
environment.systemPackages = with pkgs; [ vlc inkscape ];
services.flatpak.packages = [ "org.videolan.VLC" ];
```

Outros programas vão no `/etc/nixos/configuration.nix`, em `environment.systemPackages`. Os nomes estão em <https://search.nixos.org/packages>.

## Configuração pessoal (opcional)

O nixos-adv-br cuida do sistema. Para deixar também a **sua conta** pronta — e-mail e agenda no Evolution, assinatura com a OAB, favoritos dos tribunais no navegador, extensões dos assinadores e do KeePassXC, doca, OneDrive, Joplin e preferências do GNOME —, há um exemplo com o [Home Manager](https://github.com/nix-community/home-manager) em [`exemplos/`](exemplos):

1. Copie [`exemplos/home.nix`](exemplos/home.nix) para `/etc/nixos/home.nix` e troque os dados do bloco `eu` (nome, e-mail, OAB, usuário). Apague o que não quiser.
2. Acrescente ao seu `/etc/nixos/flake.nix` as três partes marcadas com `(+)` em [`exemplos/flake.nix`](exemplos/flake.nix), com o seu usuário no lugar de `fulano`.
3. Aplique: `sudo nixos-rebuild switch --flake /etc/nixos#adv-br`.

Senhas, códigos de verificação e QR codes continuam sendo feitos por você, no próprio programa, na primeira vez: o Evolution abre o login da Microsoft; a conta Google aparece em Configurações > Contas on-line pedindo para entrar; o OneDrive pede `onedrive` no Console uma vez. As contas de e-mail e os atalhos de pastas só são criados se ainda não existirem; depois disso, você muda tudo pelo próprio programa.

## Perguntas frequentes

**O assinador diz que o programa não está instalado.** Logo depois da instalação, espere os Flatpaks terminarem de baixar (o programa do assinador vem com eles). Depois, feche o navegador por completo e abra de novo: ele só lê os assinadores ao iniciar. Se ainda assim não funcionar, confira se o assinador está em `assinadoresWeb` e se o navegador está em `navegadores`, no `/etc/nixos/adv-br.nix`.

**Saiu versão nova de um assinador.** Não é preciso fazer nada: o FlatPark acompanha os fornecedores toda semana, e a atualização automática dos Flatpaks traz a versão nova.

**Uma atualização deu problema.** Reinicie e, no menu de boot, escolha a versão anterior. Para voltar de vez a ela: `sudo nixos-rebuild switch --rollback`.

**Quero atualizar agora, sem esperar a semana.** Rode:
```
sudo nix flake update --flake /etc/nixos
sudo nixos-rebuild switch --flake /etc/nixos#adv-br
```

**Quero desfazer a instalação.** Rode `sudo rm /etc/nixos/flake.nix /etc/nixos/flake.lock /etc/nixos/adv-br.nix` e depois `sudo nixos-rebuild switch`. O sistema volta a ser o do instalador. Ficam para trás os programas em Flatpak (remova-os no Warehouse ou com `flatpak uninstall --all`) e o link `/usr/lib/p11-kit-proxy.so`.

## Para quem já usa NixOS com flakes

Acrescente a entrada e o módulo ao seu `flake.nix`:

```nix
inputs.nixos-adv-br = {
  url = "github:pedrohqb/nixos-adv-br/estavel";
  inputs.nixpkgs.follows = "nixpkgs";
};
# ...
modules = [
  nixos-adv-br.nixosModules.default
  { adv-br.enable = true; adv-br.usuarios = [ "seu-usuario" ]; }
];
```

As opções estão em [`modulo/default.nix`](modulo/default.nix), e o que cada parte instala, nos outros arquivos de [`modulo/`](modulo). Com `atualizacaoAutomatica`, o sistema se atualiza a partir de `/etc/nixos`. Se o seu flake estiver em outro lugar, desligue essa opção.

## Desenvolvimento

O trabalho é feito no ramo `main`. A cada mudança, o GitHub Actions avalia o projeto como num NixOS recém-instalado, em várias combinações de opções ([`testes/avaliar.sh`](testes/avaliar.sh)); se tudo der certo, o ramo `estavel` avança. É o `estavel` que os computadores usam na instalação e na atualização semanal.

A [história do projeto](docs/historia.md) conta de onde vieram as escolhas.

## Projetos relacionados

- [Tessera](https://github.com/pedrohqb/tessera): hub de tokens e cartões para Flatpak.
- [FlatPark](https://flatpark.org/): onde estão o Tessera, o PJeOffice Pro e o PJe-Calc em Flatpak.

## Licença

[CC0-1.0](LICENSE): domínio público.
