# Celular integrado ao GNOME pelo GSConnect, com o app KDE Connect no Android
# ou no iPhone: notificações, arquivos e área de transferência. O módulo abre
# as portas 1714-1764 no firewall; a extensão é ligada no gnome.nix.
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
  config = lib.mkIf (cfg.enable && cfg.extras.celular) {
    programs.kdeconnect = {
      enable = true;
      package = pkgs.gnomeExtensions.gsconnect;
    };
  };
}
