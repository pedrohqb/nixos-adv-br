# A instalação básica: escritório, PDF, e-mail, comunicação, senhas, nuvem,
# cópia de segurança e manutenção do sistema. Programas nativos do nixpkgs
# sempre que existem; em Flatpak só o que não existe lá. Os demais, por
# categoria, em extras/.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;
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

        # Sistema e manutenção: extensões do GNOME, monitor do sistema,
        # Flatpaks e AppImages, e o controle de som por aplicativo
        gnome-extension-manager
        mission-center
        warehouse
        gearlever
        pavucontrol
        # Linha de comando: imagens em lote, arquivos duplicados, busca de
        # texto em pastas e teste de desempenho
        graphicsmagick
        rdfind
        ripgrep
        sysbench
      ];

    # Evolution com suporte a Exchange e Microsoft 365 (EWS).
    programs.evolution = {
      enable = true;
      plugins = [ pkgs.evolution-ews ];
    };

    # Discos (o Gerenciador de arquivos compactados está na lista acima).
    programs.gnome-disks.enable = true;
  };
}
