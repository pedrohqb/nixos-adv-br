# Programas do gnome.Brewfile (https://github.com/pedrohqb/brewfile): nativos do
# nixpkgs sempre que existem; em Flatpak só o que não existe lá.
# Os de escritório, PDF, e-mail, comunicação e senhas vêm sempre; os demais,
# com a opção `extras`.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;

  flatpark = appId: {
    inherit appId;
    origin = "flatpark";
  };
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages =
      with pkgs;
      [
        # Escritório, com verificação ortográfica em português
        libreoffice-fresh
        hunspellDicts.pt_BR
        hyphenDicts.pt_BR
        onlyoffice-desktopeditors
        joplin-desktop

        # PDF: juntar, separar, reordenar, OCR e busca
        pdfarranger
        pdfsam-basic
        ocrmypdf
        (tesseract.override {
          enableLanguages = [
            "por"
            "eng"
          ];
        })
        pdfgrep

        # Comunicação (o Evolution está mais abaixo)
        teams-for-linux
        zoom-us
        zapzap
        telegram-desktop

        # Senhas
        keepassxc

        # Nuvem
        onedrive
      ]
      ++ lib.optionals cfg.extras [
        # Áudio e Vídeo
        audacity
        kdePackages.kdenlive
        obs-studio

        # Comunicação
        discord

        # Desenvolvimento
        gh
        git
        meld
        nodejs

        # Estudo e Leitura
        bibletime

        # Gravação de Mídias
        brasero

        # Imagens e Fotografia
        gimp
        graphicsmagick
        pinta
        shotwell

        # Inteligência Artificial (o Antigravity CLI ainda não está no nixpkgs)
        antigravity
        claude-code
        codex

        # Internet
        qbittorrent
        yt-dlp

        # Música e Rádio
        shortwave
        spotify

        # Sistema e Manutenção
        gearlever
        gnome-extension-manager
        mission-center
        rdfind
        ripgrep
        sysbench
        warehouse

        # Virtualização (virt-manager e Podman estão mais abaixo)
        bottles
        distroshelf
      ];

    # Evolution com suporte a Exchange e Microsoft 365 (EWS).
    programs.evolution = {
      enable = true;
      plugins = [ pkgs.evolution-ews ];
    };

    # Máquinas virtuais e contêineres (DistroShelf/Distrobox).
    virtualisation.libvirtd.enable = cfg.extras;
    programs.virt-manager.enable = cfg.extras;
    virtualisation.podman.enable = cfg.extras;

    # Não existem no nixpkgs: o Claude, e o ChatGPT para Linux.
    services.flatpak.packages = lib.optionals cfg.extras [
      (flatpark "com.anthropic.ClaudeDesktop")
      (flatpark "com.openai.ChatGPT")
    ];
  };
}
