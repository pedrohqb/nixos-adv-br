# Gravação de Mídias: discos e pendrives (o Impression substitui o Ventoy e o
# ISO Image Writer do CachyOS).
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
  config = lib.mkIf (cfg.enable && cfg.extras.gravacao) {
    environment.systemPackages = with pkgs; [
      brasero
      impression
    ];
  };
}
