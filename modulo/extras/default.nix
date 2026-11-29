# Programas além da instalação básica, por categoria. Cada categoria fica num
# arquivo desta pasta.
{ lib, ... }:

let
  inherit (lib) mkOption types;

  # Categoria: descrição e se vem ligada por padrão.
  categorias = {
    ia = {
      descricao = "Inteligência Artificial: Claude, ChatGPT, Antigravity, Claude Code, Codex e Antigravity CLI (agy)";
      padrao = true;
    };
    audioVideo = {
      descricao = "Áudio e Vídeo: Audacity, Kdenlive e OBS Studio";
      padrao = false;
    };
    comunicacao = {
      descricao = "Comunicação: Discord";
      padrao = false;
    };
    desenvolvimento = {
      descricao = "Desenvolvimento: Git, GitHub CLI, Node.js e Meld";
      padrao = false;
    };
    estudo = {
      descricao = "Estudo e Leitura: BibleTime";
      padrao = false;
    };
    gravacao = {
      descricao = "Gravação de Mídias: Brasero (CD, DVD e Blu-ray) e Impression (ISO em pendrive)";
      padrao = false;
    };
    imagens = {
      descricao = "Imagens e Fotografia: GIMP, Pinta e Shotwell";
      padrao = false;
    };
    internet = {
      descricao = "Internet: qBittorrent e yt-dlp";
      padrao = false;
    };
    musica = {
      descricao = "Música e Rádio: Spotify e Shortwave";
      padrao = false;
    };
    virtualizacao = {
      descricao = "Virtualização e Contêineres: virt-manager (com TPM e USB), Bottles, DistroShelf, Distrobox, Podman e Waydroid";
      padrao = false;
    };
    celular = {
      descricao = "Celular: GSConnect, que integra o celular ao GNOME, com o app KDE Connect no Android ou no iPhone (abre portas no firewall)";
      padrao = false;
    };
    terminal = {
      descricao = "Terminal: btop, fastfetch, duf, micro, tree, rsync, wget e outros, locate, nh e nvd";
      padrao = true;
    };
    jogos = {
      descricao = "Jogos: Steam, Heroic, Lutris, MangoHud e jogos livres (SuperTuxKart, 0 A.D. e outros)";
      padrao = false;
    };
    pjecalc = {
      descricao = "PJe-Calc, da Justiça do Trabalho";
      padrao = false;
    };
  };
in
{
  imports = [
    ./ia.nix
    ./audio-video.nix
    ./comunicacao.nix
    ./desenvolvimento.nix
    ./estudo.nix
    ./gravacao.nix
    ./imagens.nix
    ./internet.nix
    ./musica.nix
    ./virtualizacao.nix
    ./celular.nix
    ./terminal.nix
    ./jogos.nix
    ./pjecalc.nix
  ];

  # `extras = true;` (ou false) liga (ou desliga) todas as categorias de uma
  # vez; `extras.jogos = true;` liga uma só. As duas formas podem se somar:
  # `extras = true;` com `extras.jogos = false;` liga todas, menos os jogos.
  options.adv-br.extras = mkOption {
    type = types.coercedTo types.bool (ligado: lib.mapAttrs (_: _: lib.mkDefault ligado) categorias) (
      types.submodule {
        options = lib.mapAttrs (
          _: c:
          mkOption {
            type = types.bool;
            default = c.padrao;
            description = c.descricao;
          }
        ) categorias;
      }
    );
    default = { };
    description = "Programas além da instalação básica, por categoria.";
  };
}
