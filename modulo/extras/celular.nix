# Celular integrado ao GNOME: notificações, arquivos e área de transferência
# (o KDE Connect do CachyOS, pelo GSConnect). O módulo abre as portas
# 1714-1764 no firewall; a extensão é ligada no gnome.nix.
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
