# GNOME com os aplicativos padrão (Arquivos, Papers, Calendário, Digitalizador
# de Documentos etc.), mesmo que o instalador tenha sido usado com outra área
# de trabalho.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;

  papeis = import ../pacotes/papeis-de-parede.nix { inherit pkgs lib; };

  extensoes = with pkgs.gnomeExtensions; [
    weather-oclock # Weather O'Clock: o tempo ao lado do relógio (cidade escolhida no app Clima)
    blur-my-shell # Blur my Shell: desfoque no painel e na visão geral
    dash-to-dock # Dash to Dock: dock fixa
    appindicator # AppIndicator: ícones na barra de cima (Teams, Telegram, KeePassXC...)
    alphabetical-app-grid # Alphabetical App Grid: aplicativos em ordem alfabética
  ];

  # Arquivo .desktop de cada navegador.
  desktopNavegador = {
    chromium = "chromium-browser.desktop";
    firefox = "firefox.desktop";
    chrome = "google-chrome.desktop";
    brave = "brave-browser.desktop";
    edge = "microsoft-edge.desktop";
  };
  # O navegador padrão: o Chromium, se estiver na lista; senão, o primeiro.
  navegador =
    if lib.elem "chromium" cfg.navegadores then
      desktopNavegador.chromium
    else if cfg.navegadores != [ ] then
      desktopNavegador.${lib.head cfg.navegadores}
    else
      desktopNavegador.firefox;

  # Programas padrão por tipo de arquivo (cada usuário pode mudar em
  # Configurações > Aplicativos > Aplicativos padrão).
  padroes = {
    "x-scheme-handler/http" = navegador;
    "x-scheme-handler/https" = navegador;
    "text/html" = navegador;
    "application/xhtml+xml" = navegador;
    "application/pdf" = "org.gnome.Papers.desktop";
    "application/vnd.openxmlformats-officedocument.wordprocessingml.document" = "writer.desktop";
    "application/msword" = "writer.desktop";
    "application/rtf" = "writer.desktop";
    "application/vnd.oasis.opendocument.text" = "writer.desktop";
    "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet" = "calc.desktop";
    "application/vnd.ms-excel" = "calc.desktop";
    "application/vnd.oasis.opendocument.spreadsheet" = "calc.desktop";
    "text/csv" = "calc.desktop";
    "application/vnd.openxmlformats-officedocument.presentationml.presentation" = "impress.desktop";
    "application/vnd.ms-powerpoint" = "impress.desktop";
    "application/vnd.oasis.opendocument.presentation" = "impress.desktop";
    "x-scheme-handler/mailto" = "org.gnome.Evolution.desktop";
    "text/calendar" = "org.gnome.Calendar.desktop";
  };

  # Doca, da esquerda para a direita. O que não estiver instalado (Spotify sem
  # `extras.musica`, por exemplo) simplesmente não aparece.
  doca = [
    (if lib.elem "firefox" cfg.navegadores then desktopNavegador.firefox else navegador)
    "org.gnome.Evolution.desktop"
    "com.rtosta.zapzap.desktop"
    "spotify.desktop"
    "org.keepassxc.KeePassXC.desktop"
    "com.anthropic.ClaudeDesktop.desktop"
    "com.openai.ChatGPT.desktop"
    "com.google.Antigravity.desktop"
    "org.gnome.Nautilus.desktop"
    "org.gnome.Ptyxis.desktop"
  ];
in
{
  config = lib.mkIf cfg.enable {
    xdg.mime.defaultApplications = lib.mapAttrs (_: lib.mkDefault) padroes;

    services.displayManager.gdm.enable = lib.mkDefault true;
    services.desktopManager.gnome.enable = lib.mkDefault true;
    services.gnome.core-apps.enable = lib.mkDefault true;


    # Boot gráfico com Plymouth; com o disco criptografado, a senha também é
    # pedida nele.
    boot = {
      plymouth.enable = lib.mkDefault true;
      consoleLogLevel = lib.mkDefault 3;
      initrd.verbose = lib.mkDefault false;
      kernelParams = [
        "quiet"
        "udev.log_level=3"
      ];
    };

    # Programas em Qt (os do KDE e outros) com a cara do GNOME, no modo
    # escuro: o tema Adwaita para Qt 5 e Qt 6 e a integração com as
    # configurações do GNOME (fontes, ícones, diálogos).
    qt = {
      enable = true;
      platformTheme = "gnome";
      style = "adwaita-dark";
    };

    # Integração dos Flatpaks com o tema e as fontes do sistema.
    xdg.portal.enable = true;

    # Extensões instaladas e já ligadas, como padrão do sistema: cada usuário
    # pode desligar no aplicativo Extensões.
    # A doca e as pastas da tela de aplicativos vêm do banco do sistema acima,
    # mas o que a conta já tinha salvo (de antes do nixos-adv-br) vale mais que
    # ele: no primeiro login depois da instalação, isso é apagado, uma vez só.
    # Depois disso, o que o usuário mudar fica.
    systemd.user.services.adv-br-doca = {
      description = "Aplica a doca e a tela de aplicativos do nixos-adv-br uma vez";
      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      unitConfig = {
        ConditionUser = "!@system";
        ConditionPathExists = "!%h/.local/state/adv-br/doca-3";
      };
      serviceConfig.Type = "oneshot";
      script = ''
        ${pkgs.dconf}/bin/dconf reset /org/gnome/shell/favorite-apps
        ${pkgs.dconf}/bin/dconf reset -f /org/gnome/desktop/app-folders/
        ${pkgs.dconf}/bin/dconf reset /org/gnome/shell/app-picker-layout
        mkdir -p "$HOME/.local/state/adv-br"
        touch "$HOME/.local/state/adv-br/doca-3"
      '';
    };

    environment.systemPackages = extensoes ++ [
      pkgs.ptyxis
      # Os papéis de parede, para aparecerem em Configurações > Aparência
      papeis
      # Capturas de tela com recorte, setas, destaques e fundo (Ctrl+Print)
      pkgs.gradia
    ];
    # Regras do gnome-settings-daemon, recomendadas para os ícones na barra.
    services.udev.packages = [ pkgs.gnome-settings-daemon ];
    programs.dconf.profiles.user.databases = [
      {
        # Todos os aplicativos soltos na tela de aplicativos, sem pastas.
      # Modo escuro.
      settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";
      # Papel de parede padrão (os demais ficam em Configurações > Aparência).
      settings."org/gnome/desktop/background" = {
        picture-uri = "file://${papeis}/share/backgrounds/adv-br/padrao";
        picture-uri-dark = "file://${papeis}/share/backgrounds/adv-br/padrao";
        picture-options = "zoom";
      };
      settings."org/gnome/desktop/screensaver".picture-uri = "file://${papeis}/share/backgrounds/adv-br/padrao";
      # Atalhos: Ctrl+Alt+T abre o terminal; Ctrl+Print tira uma captura de
      # tela e a abre no Gradia, para recortar, marcar e destacar.
      settings."org/gnome/settings-daemon/plugins/media-keys".custom-keybindings = [
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/adv-br-terminal/"
        "/org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/adv-br-gradia/"
      ];
      settings."org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/adv-br-terminal" = {
        name = "Terminal";
        command = "ptyxis --new-window";
        binding = "<Control><Alt>t";
      };
      settings."org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/adv-br-gradia" = {
        name = "Captura de tela no Gradia";
        command = "gradia --screenshot=INTERACTIVE";
        binding = "<Control>Print";
      };
      # Com a lista de pastas vazia, o GNOME Shell recria as pastas padrão
      # (Sistema, Utilitários) e as grava na conta; com uma pasta vazia na
      # lista, ele não recria nada e não a mostra (pasta sem aplicativo fica
      # escondida).
      settings."org/gnome/desktop/app-folders".folder-children = [ "adv-br" ];
      settings."org/gnome/desktop/app-folders/folders/adv-br" = {
        name = "adv-br";
        translate = false;
      };
      settings."org/gnome/shell" = {
          # Com `extras.celular`, também o GSConnect.
          enabled-extensions =
            map (e: e.extensionUuid) extensoes
            ++ lib.optional cfg.extras.celular pkgs.gnomeExtensions.gsconnect.extensionUuid;
          favorite-apps = doca;
          # "Encerrar sessão" sempre no menu de desligar, como em qualquer
          # GNOME com mais de um usuário (com um só, o GNOME o esconde).
          always-show-log-out = true;
        };
        # Botões de minimizar, maximizar e fechar, como no Windows.
        settings."org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";
      }
    ];
  };
}
