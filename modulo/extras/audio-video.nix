# Áudio e Vídeo.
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
  config = lib.mkIf (cfg.enable && cfg.extras.audioVideo) {
    environment.systemPackages = with pkgs; [
      audacity
      kdePackages.kdenlive
      obs-studio
    ];
  };
}
