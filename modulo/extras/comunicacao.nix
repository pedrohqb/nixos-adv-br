# Comunicação (Teams, Zoom, WhatsApp e Telegram já vêm na instalação básica).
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
  config = lib.mkIf (cfg.enable && cfg.extras.comunicacao) {
    environment.systemPackages = [ pkgs.discord ];
  };
}
