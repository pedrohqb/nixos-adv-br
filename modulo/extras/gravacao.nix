# Gravação de Mídias: discos (Brasero) e imagens ISO em pendrive (Impression).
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
