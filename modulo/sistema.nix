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
      # Instalações e atualizações em segundo plano não disputam o computador
      # com quem está trabalhando.
      daemonCPUSchedPolicy = lib.mkDefault "idle";
      daemonIOSchedClass = lib.mkDefault "idle";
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
      flake = "/etc/nixos#adv-br";
      # Com flake, não há canal a atualizar.
      upgrade = false;
      operation = "boot";
      dates = "weekly";
      persistent = true;
      randomizedDelaySec = "45min";
    };

    # Aviso na tela quando a atualização semanal falha. O sistema continua o
    # mesmo de antes; o aviso aparece na hora para quem estiver usando e, até
    # uma atualização dar certo, a cada login.
    systemd.tmpfiles.rules = lib.mkIf cfg.atualizacaoAutomatica [
      "d /var/lib/adv-br 0755 root root -"
    ];
    systemd.services.nixos-upgrade = lib.mkIf cfg.atualizacaoAutomatica {
      onFailure = [ "adv-br-atualizacao-falhou.service" ];
      # Antes de montar a nova versão, atualiza no flake.lock o NixOS e o
      # nixos-adv-br (os demais, como o Home Manager, também, se houver).
      preStart = "${config.nix.package}/bin/nix flake update --flake /etc/nixos";
      postStart = "rm -f ${marcaFalha}";
      # Sem internet, a atualização fica para a próxima vez, sem aviso de falha.
      serviceConfig.ExecCondition = "${pkgs.networkmanager}/bin/nm-online -q -t 60";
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
      unitConfig.ConditionUser = "!@system";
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
      enable = lib.mkDefault true;
      # Drivers de impressora: Gutenprint, Brother a laser, o banco do Foomatic,
      # HP e Epson (inclusive as EcoTank).
      drivers = with pkgs; [
        gutenprint
        brlaser
        foomatic-db-ppds-withNonfreeDb
        hplip
        epson-escpr
        epson-escpr2
      ];
    };
    services.avahi = {
      enable = lib.mkDefault true;
      nssmdns4 = true;
    };
    services.ipp-usb.enable = lib.mkDefault true;

    # Impressora virtual "PDF", para qualquer programa (inclusive os em Java):
    # os arquivos vão para a pasta PDF, na pasta pessoal.
    services.printing.cups-pdf = {
      enable = lib.mkDefault true;
      instances.PDF.settings.Out = "\${HOME}/PDF";
    };

    # Firewall: o firewalld. Continua fechado para
    # entrada; as portas que o sistema precisa (GSConnect, por exemplo) são
    # abertas pela própria configuração, na zona padrão. O programa Firewall
    # (firewall-config) permite ajustes, mas mudar uma rede de zona fecha essas
    # portas nela.
    services.firewalld = {
      enable = lib.mkDefault true;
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
    networking.nftables.enable = lib.mkDefault true;

    # VPN pelo NetworkManager (Configurações > Rede): OpenVPN, L2TP/IPsec e
    # Cisco AnyConnect (OpenConnect). O WireGuard já vem.
    networking.networkmanager.plugins = with pkgs; [
      networkmanager-openvpn
      networkmanager-l2tp
      networkmanager-openconnect
    ];
    hardware.sane = {
      enable = lib.mkDefault true;
      extraBackends = [ pkgs.sane-airscan ];
    };

    users.users = lib.genAttrs cfg.usuarios (_: {
      extraGroups = [
        "scanner"
        "lp"
      ];
    });

    # Arial, Times New Roman, Verdana etc., equivalentes do Calibri e do
    # Cambria, Noto (com emoji e ideogramas), DejaVu e Open Sans.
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
      # Equivalentes do Book Antiqua, Palatino, Bookman e Century Gothic.
      gyre-fonts
    ];

    # Bluetooth e atualização de firmware (BIOS, SSD etc.).
    hardware.bluetooth.enable = lib.mkDefault true;
    services.fwupd.enable = lib.mkDefault true;

    # Memória comprimida (zram).
    zramSwap.enable = lib.mkDefault true;

    # Vídeo acelerado nos processadores Intel (videochamadas gastam menos
    # bateria).
    hardware.graphics.extraPackages = lib.optional pkgs.stdenv.hostPlatform.isx86_64 pkgs.intel-media-driver;

    # Programas em Electron (Teams, Joplin, Discord) direto no Wayland.
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    # Até 10 versões no menu de boot, para não lotar a partição de boot
    # (pequena quando dividida com o Windows).
    boot.loader.systemd-boot.configurationLimit = lib.mkDefault 10;

    # Dentro de uma máquina virtual (GNOME Boxes, virt-manager, Proxmox): a tela
    # acompanha o tamanho da janela, copiar e colar funciona entre a VM e o
    # computador, e as pastas compartilhadas aparecem. Fora de VM nada disso
    # roda. (No VirtualBox e no Hyper-V, o instalador do NixOS já liga o
    # equivalente; no VMware, o comando do nixos-adv-br.)
    services.qemuGuest.enable = lib.mkDefault true;
    services.spice-vdagentd.enable = lib.mkDefault true;
    systemd.services.spice-vdagentd.unitConfig.ConditionPathExists = "/dev/virtio-ports/com.redhat.spice.0";
    services.spice-webdavd.enable = lib.mkDefault true;
    # O agente do SPICE na sessão (que ajusta a tela ao tamanho da janela e
    # leva a área de transferência) vem com uma entrada de início automático
    # que o GNOME atual ignora. Ele sobe aqui como serviço da sessão, só na VM.
    systemd.user.services.spice-vdagent = lib.mkIf config.services.spice-vdagentd.enable {
      description = "Agente do SPICE na sessão";
      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      unitConfig.ConditionPathExists = "/dev/virtio-ports/com.redhat.spice.0";
      serviceConfig = {
        ExecStart = "${pkgs.spice-vdagent}/bin/spice-vdagent -x";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
    environment.etc."xdg/autostart/spice-vdagent.desktop" = lib.mkIf config.services.spice-vdagentd.enable {
      text = ''
        [Desktop Entry]
        Type=Application
        Name=Spice vdagent
        Hidden=true
      '';
    };
    fonts.fontDir.enable = true;
  };
}
