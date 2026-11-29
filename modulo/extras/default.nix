# Programas além da instalação básica, por categoria, como no gnome.Brewfile
# (https://github.com/pedrohqb/brewfile), mais Celular, Terminal e Jogos (do
# jogos.Brewfile e do CachyOS). Cada categoria fica num arquivo desta pasta.
{ lib, ... }:

let
  inherit (lib) mkOption types;

  # Categoria: descrição e se vem ligada por padrão.
  categorias = {
    ia = {
      descricao = "Inteligência Artificial: Claude, ChatGPT, Antigravity, Claude Code, Codex e Antigravity CLI (agy)";
      padrao = true;
    };
    sistema = {
      descricao = "Sistema e Manutenção: Extension Manager, Mission Center, Warehouse, Gear Lever, pavucontrol, GraphicsMagick, rdfind, ripgrep e sysbench";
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
      descricao = "Celular: GSConnect, que integra o celular Android ao GNOME (abre portas no firewall)";
      padrao = false;
    };
    terminal = {
      descricao = "Terminal, como no CachyOS: btop, fastfetch, duf, micro, tree, rsync, wget e outros, locate, nh e nvd";
      padrao = false;
    };
    jogos = {
      descricao = "Jogos: Steam, Heroic, Lutris, MangoHud e os jogos do jogos.Brewfile e do CachyOS";
      padrao = false;
    };
  };
in
{
  imports = [
    ./ia.nix
    ./sistema.nix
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
  ];

  # `extras = true;` (ou false) liga (ou desliga) todas as categorias de uma
  # vez; `extras.jogos = true;` liga uma só.
  options.adv-br.extras = mkOption {
    type = types.coercedTo types.bool (ligado: lib.mapAttrs (_: _: ligado) categorias) (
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
