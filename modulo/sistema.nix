# Base: Nix, atualização automática, impressora, scanner e fontes.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;

  marcaFalha = "/var/lib/adv-br/atualizacao-falhou";
  avisar = lib.escapeShellArgs [
    "notify-send"
    "--urgency=critical"
    "--icon=software-update-urgent"
    "--app-name=Atualização do sistema"
    "A atualização do sistema falhou"
    "O computador continua funcionando como antes e uma nova tentativa será feita na próxima semana. Se o aviso se repetir, peça ajuda a quem cuida do seu computador (detalhes: journalctl -u nixos-upgrade)."
  ];
in
{
  config = lib.mkIf cfg.enable {
    nix = {
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
      };
      # Apaga versões do sistema com mais de 30 dias, uma vez por semana.
      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 30d";
      };
    };
    nixpkgs.config.allowUnfree = true;

    # Atualização semanal; a nova versão entra no próximo boot.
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

    # Aviso na tela quando a atualização semanal falha. O sistema continua o
    # mesmo de antes; o aviso aparece na hora para quem estiver usando e, até
    # uma atualização dar certo, a cada login.
    systemd.tmpfiles.rules = lib.mkIf cfg.atualizacaoAutomatica [
      "d /var/lib/adv-br 0755 root root -"
    ];
    systemd.services.nixos-upgrade = lib.mkIf cfg.atualizacaoAutomatica {
      onFailure = [ "adv-br-atualizacao-falhou.service" ];
      postStart = "rm -f ${marcaFalha}";
    };
    systemd.services.adv-br-atualizacao-falhou = lib.mkIf cfg.atualizacaoAutomatica {
      description = "Registra e avisa que a atualização do sistema falhou";
      serviceConfig.Type = "oneshot";
      path = with pkgs; [
        coreutils
        util-linux
        libnotify
      ];
      script = ''
        date '+%d/%m/%Y %H:%M' > ${marcaFalha}
        for dir in /run/user/*; do
          uid="''${dir##*/}"
          [ "$uid" -ge 1000 ] 2>/dev/null || continue
          usuario="$(id -nu "$uid")" || continue
          runuser -u "$usuario" -- env DBUS_SESSION_BUS_ADDRESS="unix:path=$dir/bus" \
            ${avisar} || true
        done
      '';
    };
    systemd.user.services.adv-br-atualizacao-falhou = lib.mkIf cfg.atualizacaoAutomatica {
      description = "Avisa, no login, que a última atualização do sistema falhou";
      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      path = [ pkgs.libnotify ];
      serviceConfig.Type = "oneshot";
      script = ''
        [ -e ${marcaFalha} ] || exit 0
        sleep 10
        ${avisar}
      '';
    };

    # Impressora e scanner, inclusive os de rede e os que funcionam sem driver.
    services.printing = {
      enable = true;
      # Drivers de impressora (os mesmos do CachyOS): Gutenprint, Brother a
      # laser e o banco do Foomatic.
      drivers = with pkgs; [
        gutenprint
        brlaser
        foomatic-db-ppds-withNonfreeDb
      ];
    };
    services.avahi = {
      enable = true;
      nssmdns4 = true;
    };
    services.ipp-usb.enable = true;

    # Impressora virtual "PDF", para qualquer programa (inclusive os em Java):
    # os arquivos vão para a pasta PDF, na pasta pessoal.
    services.printing.cups-pdf = {
      enable = true;
      instances.PDF.settings.Out = "\${HOME}/PDF";
    };

    # Firewall: o firewalld, como no Fedora e no Bluefin. Continua fechado para
    # entrada; as portas que o sistema precisa (GSConnect, por exemplo) são
    # abertas pela própria configuração. Com ele vêm as zonas por rede (casa,
    # trabalho, pública), escolhidas em cada conexão, e o programa Firewall
    # (firewall-config).
    services.firewalld = {
      enable = true;
      package = pkgs.firewalld-gui;
    };
    # Sem o ícone do firewall na barra (o firewall-applet): o programa Firewall
    # continua no menu de aplicativos.
    environment.etc."xdg/autostart/firewall-applet.desktop".text = ''
      [Desktop Entry]
      Type=Application
      Name=Firewall Applet
      Hidden=true
    '';
    # O firewalld trabalha sobre o nftables; as máquinas virtuais, o Podman e o
    # Waydroid passam a usá-lo sozinhos.
    networking.nftables.enable = true;

    # VPN pelo NetworkManager (Configurações > Rede): OpenVPN, L2TP/IPsec e
    # Cisco AnyConnect (OpenConnect). O WireGuard já vem.
    networking.networkmanager.plugins = with pkgs; [
      networkmanager-openvpn
      networkmanager-l2tp
      networkmanager-openconnect
    ];
    hardware.sane = {
      enable = true;
      extraBackends = [ pkgs.sane-airscan ];
    };

    users.users = lib.genAttrs cfg.usuarios (_: {
      extraGroups = [
        "scanner"
        "lp"
      ]
      ++ lib.optional cfg.extras "libvirtd";
    });

    # Arial, Times New Roman, Verdana etc., equivalentes do Calibri e do
    # Cambria, e as fontes do CachyOS (Noto, com emoji e ideogramas, DejaVu e
    # Open Sans).
    fonts.packages = with pkgs; [
      corefonts
      liberation_ttf
      carlito
      caladea
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      dejavu_fonts
      open-sans
    ];

    # Bluetooth e atualização de firmware (BIOS, SSD etc.).
    hardware.bluetooth.enable = lib.mkDefault true;
    services.fwupd.enable = true;

    # Dentro de uma máquina virtual (GNOME Boxes, virt-manager, Proxmox): a tela
    # acompanha o tamanho da janela, copiar e colar funciona entre a VM e o
    # computador, e as pastas compartilhadas aparecem. Fora de VM nada disso
    # roda. (No VirtualBox e no Hyper-V, o instalador do NixOS já liga o
    # equivalente; no VMware, o comando do nixos-adv-br.)
    services.qemuGuest.enable = true;
    services.spice-vdagentd.enable = true;
    systemd.services.spice-vdagentd.unitConfig.ConditionVirtualization = "vm";
    services.spice-webdavd.enable = true;
    fonts.fontDir.enable = true;
  };
}
