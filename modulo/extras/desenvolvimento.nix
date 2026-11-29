# Desenvolvimento.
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
  config = lib.mkIf (cfg.enable && cfg.extras.desenvolvimento) {
    environment.systemPackages = with pkgs; [
      gh
      git
      meld
      nodejs
    ];
  };
}
