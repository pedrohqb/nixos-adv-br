# Imagens e Fotografia.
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
  config = lib.mkIf (cfg.enable && cfg.extras.imagens) {
    environment.systemPackages = with pkgs; [
      gimp
      pinta
      shotwell
    ];
  };
}
