# GNOME com os aplicativos padrão (Arquivos, Papers, Calendário, Digitalizador
# de Documentos etc.), mesmo que o instalador tenha sido usado com outra área
# de trabalho.
{ config, lib, ... }:

let
  cfg = config.adv-br;
in
{
  config = lib.mkIf cfg.enable {
    services.displayManager.gdm.enable = lib.mkDefault true;
    services.desktopManager.gnome.enable = lib.mkDefault true;
    services.gnome.core-apps.enable = lib.mkDefault true;

    # Integração dos Flatpaks com o tema e as fontes do sistema.
    xdg.portal.enable = true;
  };
}
