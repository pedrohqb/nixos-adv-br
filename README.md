# nixos-adv-br

Estação de trabalho **NixOS para advogados**: o sistema pronto para o dia a dia da advocacia no Brasil, com certificado digital (token ou cartão), PJe, e-SAJ e os programas de escritório.

Você instala o NixOS pelo instalador gráfico, como qualquer sistema, e depois roda **um comando**. O resto vem sozinho e se mantém atualizado.

## O que vem

- **GNOME completo**, com todos os aplicativos padrão: Arquivos, Editor de Texto, Papers (PDF), Calendário, Contatos, Digitalizador de Documentos, Calculadora, Clima e os demais.
- **Certificado digital**
  - [Tessera](https://github.com/pedrohqb/tessera), o hub de tokens e cartões, com os drivers SafeNet, SafeSign, SerproID e ePass2003. O OpenSC, que atende muitos outros tokens e cartões, já vem embutido.
  - Os assinadores web **Web PKI**, **Softplan WebSigner** e **Certisign WebSigner**, usados no e-SAJ e em outros sistemas.
  - **PJeOffice Pro**, para o PJe, e, opcionalmente, o **PJe-Calc**.
  - O serviço de leitura de cartão (pcscd).
- **Navegadores** Firefox, Chromium e Brave, em Flatpak, que é onde o token e os assinadores funcionam. O Google Chrome e o Edge são opcionais.
- **Escritório**: LibreOffice, com verificação ortográfica em português, ONLYOFFICE, que abre os `.docx` com a mesma cara do Word, e Joplin, para notas. Vêm também as fontes Arial, Times New Roman e Verdana, e equivalentes do Calibri e do Cambria.
- **PDF**: PDF Arranger e PDFsam, para juntar, separar e reordenar páginas; OCRmyPDF, que torna pesquisável o PDF escaneado (português e inglês); e pdfgrep, para busca.
- **E-mail e comunicação**: Evolution com Exchange e Microsoft 365, Microsoft Teams, Zoom, WhatsApp (ZapZap) e Telegram.
- **KeePassXC**, para senhas, e o cliente do **OneDrive**.
- **Impressora e scanner**, inclusive os de rede e os que funcionam sem driver.
- **Atualização automática** semanal do sistema e dos programas. A nova versão entra no boot seguinte e não interrompe o trabalho. Se algo der errado, basta escolher a versão anterior no menu de boot.
- **Extras** (os demais programas do [`gnome.Brewfile`](https://github.com/pedrohqb/brewfile), que dá para desligar):
  - **áudio e vídeo:** Audacity, Kdenlive e OBS Studio;
  - **imagens:** GIMP, Pinta, Shotwell e GraphicsMagick;
  - **inteligência artificial:** Claude, ChatGPT, Antigravity, Claude Code e Codex;
  - **desenvolvimento:** Git, GitHub CLI, Node.js e Meld;
  - **música e internet:** Spotify, Shortwave, qBittorrent e yt-dlp;
  - **comunicação e leitura:** Discord, BibleTime e Brasero;
  - **sistema:** Extension Manager, Mission Center, Warehouse, Flatseal e Gear Lever;
  - **virtualização:** virt-manager, Bottles e DistroShelf (Distrobox com Podman).

Os programas são **nativos** (do nixpkgs) sempre que possível. Em Flatpak, só vai o que não existe no nixpkgs (Tessera, PJeOffice Pro, PJe-Calc, Claude e ChatGPT) e os navegadores, por causa do token.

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
sudo nix --extra-experimental-features "nix-command flakes" run github:pedrohqb/nixos-adv-br
```

Ele pede a sua senha e leva um bom tempo na primeira vez, porque baixa os programas. Quando terminar, reinicie.

Os programas em Flatpak (navegadores, Tessera e PJeOffice Pro) são instalados em segundo plano depois do boot, assim que houver internet. Pode levar alguns minutos até aparecerem no menu.

### 3. Configure o seu token

Abra o **Tessera** e siga as instruções. Ele mostra o token conectado e ajusta os navegadores e o PJeOffice Pro.

## Opções

As suas escolhas ficam em `/etc/nixos/adv-br.nix`. Para mudar algo, abra o arquivo:

```
sudo nano /etc/nixos/adv-br.nix
```

Salve e aplique:

```
sudo nixos-rebuild switch --flake /etc/nixos
```

| Opção | O que faz | Padrão |
|---|---|---|
| `tokens` | drivers do seu token: `"safenet"`, `"safesign"`, `"serproid"`, `"epass2003"` | todos |
| `navegadores` | `"firefox"`, `"chromium"`, `"chrome"`, `"brave"`, `"edge"` | Firefox, Chromium e Brave |
| `assinadoresWeb` | Web PKI e WebSigners (e-SAJ e outros) | sim |
| `pjecalc` | PJe-Calc, da Justiça do Trabalho | não |
| `extras` | os demais programas do `gnome.Brewfile` (veja acima) | sim |
| `atualizacaoAutomatica` | atualização semanal do sistema | sim |
| `usuarios` | quem tem acesso ao scanner, à impressora e às máquinas virtuais | o seu usuário |

Por exemplo, para deixar só o driver do seu token SafeNet e acrescentar o PJe-Calc:

```nix
tokens = [ "safenet" ];
pjecalc = true;
```

Outros programas vão no `/etc/nixos/configuration.nix`, em `environment.systemPackages`. Os nomes estão em <https://search.nixos.org/packages>.

## Perguntas frequentes

**O Firefox que veio com o instalador sumiu.** É de propósito. Ele foi trocado pelo Firefox em Flatpak, que é onde o token e os assinadores funcionam. Os favoritos e senhas do antigo não passam sozinhos: exporte e importe, ou entre com a sua conta Firefox.

**Uma atualização deu problema.** Reinicie e, no menu de boot, escolha a versão anterior. Para voltar de vez a ela: `sudo nixos-rebuild switch --rollback`.

**Quero atualizar agora, sem esperar a semana.** Rode:
```
sudo nixos-rebuild switch --flake /etc/nixos --update-input nixpkgs --update-input nixos-adv-br
```

**Quero desfazer a instalação.** Rode `sudo rm /etc/nixos/flake.nix /etc/nixos/flake.lock /etc/nixos/adv-br.nix` e depois `sudo nixos-rebuild switch`. O sistema volta a ser o do instalador.

## Para quem já usa NixOS com flakes

Acrescente a entrada e o módulo ao seu `flake.nix`:

```nix
inputs.nixos-adv-br = {
  url = "github:pedrohqb/nixos-adv-br";
  inputs.nixpkgs.follows = "nixpkgs";
};
# ...
modules = [
  nixos-adv-br.nixosModules.default
  { adv-br.enable = true; adv-br.usuarios = [ "seu-usuario" ]; }
];
```

As opções estão em [`modulo/default.nix`](modulo/default.nix), e o que cada parte instala, nos outros arquivos de [`modulo/`](modulo). Com `atualizacaoAutomatica`, o sistema se atualiza a partir de `/etc/nixos`. Se o seu flake estiver em outro lugar, desligue essa opção.

## Projetos relacionados

- [Tessera](https://github.com/pedrohqb/tessera): hub de tokens e cartões para Flatpak.
- [distrobox-adv-br](https://github.com/pedrohqb/distrobox-adv-br): ambiente em contêiner para programas jurídicos brasileiros, em qualquer distribuição.
- [FlatPark](https://flatpark.org/): onde estão o Tessera, o PJeOffice Pro e o PJe-Calc em Flatpak.

## Licença

[CC0-1.0](LICENSE): domínio público.
