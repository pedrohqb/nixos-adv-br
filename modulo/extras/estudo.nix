# Estudo e Leitura.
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
  config = lib.mkIf (cfg.enable && cfg.extras.estudo) {
    environment.systemPackages = [ pkgs.bibletime ];
  };
}
