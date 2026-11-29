# Música e Rádio.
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
  config = lib.mkIf (cfg.enable && cfg.extras.musica) {
    environment.systemPackages = with pkgs; [
      shortwave
      spotify
    ];
  };
}
