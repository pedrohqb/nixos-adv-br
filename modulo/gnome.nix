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

    # Aplicativos padrão do GNOME que saem:
    environment.gnome.excludePackages = with pkgs; [
      # o Console, trocado pelo Ptyxis, que abre direto nos contêineres do
      # Distrobox e do Podman;
      gnome-console
      # o GNOME Web, que não funciona com os tokens nem com os assinadores;
      epiphany
      # o Monitor do Sistema, que repete o Mission Center.
      gnome-system-monitor
    ];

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

    # Integração dos Flatpaks com o tema e as fontes do sistema.
    xdg.portal.enable = true;

    # Extensões instaladas e já ligadas, como padrão do sistema: cada usuário
    # pode desligar no aplicativo Extensões.
    # A doca e as extensões vêm do banco do sistema acima, mas uma doca que a
    # conta já tinha salva (de antes do nixos-adv-br) vale mais que ele: no
    # primeiro login depois da instalação, a doca salva é apagada, uma vez só.
    # Depois disso, o que o usuário mudar na doca fica.
    systemd.user.services.adv-br-doca = {
      description = "Aplica a doca do nixos-adv-br uma vez";
      wantedBy = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      unitConfig = {
        ConditionUser = "!@system";
        ConditionPathExists = "!%h/.local/state/adv-br/doca";
      };
      serviceConfig.Type = "oneshot";
      script = ''
        ${pkgs.dconf}/bin/dconf reset /org/gnome/shell/favorite-apps
        mkdir -p "$HOME/.local/state/adv-br"
        touch "$HOME/.local/state/adv-br/doca"
      '';
    };

    environment.systemPackages = extensoes ++ [
      pkgs.ptyxis
      # O aplicativo Extensões vem dentro do próprio GNOME Shell: fica fora do
      # menu, porque o Extension Manager faz o mesmo e mais.
      (lib.hiPrio (
        pkgs.writeTextDir "share/applications/org.gnome.Extensions.desktop" ''
          [Desktop Entry]
          Type=Application
          Name=Extensions
          Exec=gnome-extensions-app
          NoDisplay=true
        ''
      ))
    ];
    # Regras do gnome-settings-daemon, recomendadas para os ícones na barra.
    services.udev.packages = [ pkgs.gnome-settings-daemon ];
    programs.dconf.profiles.user.databases = [
      {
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
