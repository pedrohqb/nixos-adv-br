# nixos-adv-br: estação de trabalho NixOS para advogados.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;
  inherit (lib) mkOption mkEnableOption types;

  # Drivers de token do Tessera (extensões no FlatPark).
  drivers = {
    safenet = "SafeNet";
    safesign = "SafeSign";
    serproid = "SerproID";
    epass2003 = "ePass2003";
  };

  # Navegadores em Flatpak: é neles que os assinadores web do Tessera funcionam.
  navegadores = {
    firefox = "org.mozilla.firefox";
    chrome = "com.google.Chrome";
    brave = "com.brave.Browser";
    edge = "com.microsoft.Edge";
  };

  flatpark = appId: {
    inherit appId;
    origin = "flatpark";
  };
in
{
  options.adv-br = {
    enable = mkEnableOption "a estação de trabalho para advogados";

    usuarios = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "maria" ];
      description = "Usuários que ganham acesso ao scanner e à impressora.";
    };

    tokens = mkOption {
      type = types.listOf (types.enum (builtins.attrNames drivers));
      default = builtins.attrNames drivers;
      description = "Drivers de token do Tessera a instalar.";
    };

    navegadores = mkOption {
      type = types.listOf (types.enum (builtins.attrNames navegadores));
      default = [
        "firefox"
        "chrome"
      ];
      description = "Navegadores em Flatpak, com os assinadores web do Tessera.";
    };

    assinadoresWeb = mkOption {
      type = types.bool;
      default = true;
      description = "Web PKI, Softplan WebSigner e Certisign WebSigner (e-SAJ e outros).";
    };

    pjecalc = mkEnableOption "o PJe-Calc, da Justiça do Trabalho";

    exchange = mkOption {
      type = types.bool;
      default = true;
      description = "Evolution com suporte a Exchange e Microsoft 365 (EWS).";
    };

    comunicacao = mkOption {
      type = types.bool;
      default = true;
      description = "Microsoft Teams, Zoom e WhatsApp (ZapZap).";
    };

    atualizacaoAutomatica = mkOption {
      type = types.bool;
      default = true;
      description = "Atualiza o sistema uma vez por semana; a nova versão entra no próximo boot.";
    };
  };

  config = lib.mkIf cfg.enable {
    ############################################################################
    # Nix: flakes, limpeza e atualização automática
    ############################################################################
    nix = {
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
      };
      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 30d";
      };
    };
    nixpkgs.config.allowUnfree = true;

    system.autoUpgrade = lib.mkIf cfg.atualizacaoAutomatica {
      enable = true;
      flake = "/etc/nixos";
      flags = [
        "--update-input"
        "nixpkgs"
        "--update-input"
        "nixos-adv-br"
      ];
      operation = "boot";
      dates = "weekly";
      persistent = true;
    };

    ############################################################################
    # Certificado digital: leitor de cartão, Tessera, assinadores e PJeOffice Pro
    ############################################################################
    services.pcscd.enable = true;

    services.flatpak = {
      enable = true;
      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
        {
          name = "flatpark";
          location = "https://dl.flatpark.org/flatpark.flatpakrepo";
        }
      ];
      update.auto = {
        enable = true;
        onCalendar = "weekly";
      };
      packages =
        [
          (flatpark "io.github.pedrohqb.Tessera")
          (flatpark "br.jus.cnj.PJeOfficePro")
          "com.github.tchx84.Flatseal"
        ]
        ++ map (t: flatpark "io.github.pedrohqb.Tessera.Driver.${drivers.${t}}") cfg.tokens
        ++ lib.optionals cfg.assinadoresWeb [
          (flatpark "io.github.pedrohqb.Tessera.Signer.WebPKI")
          (flatpark "io.github.pedrohqb.Tessera.Signer.SoftplanWebSigner")
          (flatpark "io.github.pedrohqb.Tessera.Signer.CertisignWebSigner")
        ]
        ++ map (n: navegadores.${n}) cfg.navegadores
        ++ lib.optional cfg.pjecalc (flatpark "br.jus.trt8.PJeCalc");
    };

    ############################################################################
    # Programas
    ############################################################################
    environment.systemPackages =
      with pkgs;
      [
        # Escritório, com verificação ortográfica em português
        libreoffice-fresh
        hunspellDicts.pt_BR
        hyphenDicts.pt_BR
        onlyoffice-desktopeditors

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

        # Senhas
        keepassxc
      ]
      ++ lib.optionals cfg.comunicacao [
        teams-for-linux
        zoom-us
        zapzap
      ];

    # O instalador ativa o Firefox nativo; com o Firefox em Flatpak (onde funcionam
    # o token e os assinadores), ele sai, para não haver dois Firefox no menu.
    programs.firefox.enable = lib.mkIf (lib.elem "firefox" cfg.navegadores) (lib.mkForce false);

    programs.evolution = lib.mkIf cfg.exchange {
      enable = true;
      plugins = [ pkgs.evolution-ews ];
    };

    ############################################################################
    # Impressora e scanner (inclusive os de rede, sem driver)
    ############################################################################
    services.printing.enable = true;
    services.avahi = {
      enable = true;
      nssmdns4 = true;
    };
    services.ipp-usb.enable = true;
    hardware.sane = {
      enable = true;
      extraBackends = [ pkgs.sane-airscan ];
    };
    users.users = lib.genAttrs cfg.usuarios (_: {
      extraGroups = [
        "scanner"
        "lp"
      ];
    });

    ############################################################################
    # Fontes compatíveis com documentos do Word
    ############################################################################
    # Arial, Times New Roman, Verdana etc., e equivalentes do Calibri e do Cambria.
    fonts.packages = with pkgs; [
      corefonts
      liberation_ttf
      carlito
      caladea
    ];
    fonts.fontDir.enable = true;
  };
}
