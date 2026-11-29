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
in
{
  config = lib.mkIf cfg.enable {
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
        settings."org/gnome/shell".enabled-extensions = map (e: e.extensionUuid) extensoes;
      }
    ];
  };
}
