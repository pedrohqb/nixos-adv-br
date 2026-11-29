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
      "org.gnome.Epiphany.desktop";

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

  # Doca, da esquerda para a direita.
  doca = [
    navegador
    "org.gnome.Nautilus.desktop"
    "org.gnome.Evolution.desktop"
    "org.gnome.Calendar.desktop"
    "writer.desktop"
    "calc.desktop"
    "org.gnome.Papers.desktop"
    "io.github.pedrohqb.Tessera.desktop"
    "br.jus.cnj.PJeOfficePro.desktop"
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

    # Integração dos Flatpaks com o tema e as fontes do sistema.
    xdg.portal.enable = true;

    # Extensões instaladas e já ligadas, como padrão do sistema: cada usuário
    # pode desligar no aplicativo Extensões.
    environment.systemPackages = extensoes;
    # Regras do gnome-settings-daemon, recomendadas para os ícones na barra.
    services.udev.packages = [ pkgs.gnome-settings-daemon ];
    programs.dconf.profiles.user.databases = [
      {
        settings."org/gnome/shell" = {
          # Com `extras`, também o GSConnect (o celular integrado ao GNOME).
          enabled-extensions =
            map (e: e.extensionUuid) extensoes
            ++ lib.optional cfg.extras pkgs.gnomeExtensions.gsconnect.extensionUuid;
          favorite-apps = doca;
        };
        # Botões de minimizar, maximizar e fechar, como no Bluefin e no Windows.
        settings."org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";
      }
    ];
  };
}
