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
        hunspellDicts.en_US
        hyphenDicts.pt_BR
        onlyoffice-desktopeditors
        joplin-desktop

        # PDF: juntar, separar, reordenar, OCR e busca
        pdfarranger
        pdfsam-basic
        ocrmypdf
        tesseract
        pdfgrep

        # Comunicação (o Evolution está mais abaixo)
        teams-for-linux
        zoom-us
        zapzap
        telegram-desktop

        # Senhas
        keepassxc

        # Arquivos compactados (zip, rar, 7z)
        file-roller

        # Miniaturas de vídeo no Arquivos (gravações de audiência, por exemplo)
        ffmpegthumbnailer

        # Nuvem (o OneDriveGUI configura e acompanha o OneDrive pela tela)
        onedrive
        onedrivegui

        # Cópia de segurança dos arquivos (Backups do GNOME)
        deja-dup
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

        # Inteligência Artificial (o Antigravity CLI, que não está no nixpkgs,
        # vem pelo instalador da Google: ver adv-br-antigravity-cli abaixo)
        antigravity
        claude-code
        codex

        # Internet
        qbittorrent
        # Com o Node.js (que já está abaixo) no lugar do Deno, para os vídeos do
        # YouTube: o Deno 2.9.8 do nixos-26.05 não compila e não está no cache.
        (yt-dlp.override { jsRuntime = nodejs; })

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
        distrobox

        # Equivalentes do CachyOS (https://github.com/pedrohqb/package-list), só
        # os de uso diário. Os de diagnóstico (hdparm, dmidecode, smartctl,
        # vainfo...) ficam para quando precisar: `nix shell nixpkgs#hdparm`.
        # Monitoramento
        btop
        duf
        fastfetch
        # Editor (o nano já vem no NixOS)
        micro
        # Arquivos
        pv
        rsync
        tree
        unrar
        unzip
        wget
        # Identificar um token ou outro dispositivo (lsusb, lspci)
        pciutils
        usbutils
        # Áudio: controle por aplicativo e por saída
        pavucontrol
        # Rede (dig, nslookup)
        dnsutils
        # Gravar ISO em pendrive (no lugar do Ventoy e do ISO Image Writer)
        impression
        # Android (o Waydroid está mais abaixo)
        android-tools
        # Próprio do NixOS: o que mudou entre duas versões do sistema
        nvd
      ];

    # Evolution com suporte a Exchange e Microsoft 365 (EWS).
    programs.evolution = {
      enable = true;
      plugins = [ pkgs.evolution-ews ];
    };

    # Máquinas virtuais e contêineres (DistroShelf/Distrobox).
    virtualisation.libvirtd = lib.mkIf cfg.extras {
      enable = true;
      # TPM emulado, que o Windows 11 exige.
      qemu.swtpm.enable = true;
    };
    programs.virt-manager.enable = cfg.extras;
    # Passar um dispositivo USB (o token, por exemplo) para dentro da VM.
    virtualisation.spiceUSBRedirection.enable = cfg.extras;
    virtualisation.podman.enable = cfg.extras;

    # Apps de Android. Depois da instalação, uma vez:
    #   sudo waydroid init          (ou: sudo waydroid init -s GAPPS, com a Play Store)
    virtualisation.waydroid.enable = cfg.extras;

    # Celular integrado ao GNOME (o KDE Connect do CachyOS, pelo GSConnect).
    programs.kdeconnect = lib.mkIf cfg.extras {
      enable = true;
      package = pkgs.gnomeExtensions.gsconnect;
    };

    # Pastas de rede NFS (no Arquivos, pastas SMB do Windows já funcionam).
    boot.supportedFilesystems = lib.mkIf cfg.extras [ "nfs" ];

    # Antigravity CLI (agy), pelo instalador oficial da Google, como no
    # gnome.Brewfile: na primeira sessão de cada usuário, se ainda não houver
    # ~/.local/bin/agy. O instalador confere o sha512 do programa, e o próprio
    # agy se atualiza (`agy update`). O nix-ld deixa rodar o programa feito
    # para outras distribuições; ~/.local/bin entra no PATH.
    programs.nix-ld.enable = lib.mkIf cfg.extras true;
    environment.localBinInPath = lib.mkIf cfg.extras true;
    systemd.user.services.adv-br-antigravity-cli = lib.mkIf cfg.extras {
      description = "Instala o Antigravity CLI (agy) pelo instalador da Google";
      wantedBy = [ "default.target" ];
      after = [ "network-online.target" ];
      unitConfig = {
        ConditionUser = "!@system";
        ConditionPathExists = "!%h/.local/bin/agy";
      };
      path = with pkgs; [
        bash
        coreutils
        curl
        gnugrep
        gnused
        gnutar
        gzip
        which
      ];
      serviceConfig = {
        Type = "oneshot";
        # Sem internet, tenta de novo mais tarde.
        Restart = "on-failure";
        RestartSec = "15min";
      };
      script = ''
        set -o pipefail
        # As demais ferramentas que o instalador procura (ldd, uname...).
        export PATH="$PATH:/run/current-system/sw/bin"
        curl -fsSL https://antigravity.google/cli/install.sh | bash -s -- --skip-path --skip-aliases
      '';
    };

    # Busca de arquivos (locate), com o índice atualizado todo dia.
    services.locate.enable = cfg.extras;

    # nh: aplica e limpa o sistema com saída legível (`nh os switch`).
    programs.nh = lib.mkIf cfg.extras {
      enable = true;
      flake = "/etc/nixos";
    };

    # Discos (o Gerenciador de arquivos compactados está na lista acima).
    programs.gnome-disks.enable = true;

    # Não existem no nixpkgs: o Claude, e o ChatGPT para Linux.
    services.flatpak.packages = lib.mkAfter (lib.optionals cfg.extras [
      (flatpark "com.anthropic.ClaudeDesktop")
      (flatpark "com.openai.ChatGPT")
    ]);
  };
}
