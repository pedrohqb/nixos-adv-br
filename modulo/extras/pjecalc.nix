# PJe-Calc, da Justiça do Trabalho (Flatpak do FlatPark).
{
  config,
  lib,
  ...
}:

let
  cfg = config.adv-br;
in
{
  config = lib.mkIf (cfg.enable && cfg.extras.pjecalc) {
    services.flatpak.packages = [
      {
        appId = "br.jus.trt8.PJeCalc";
        origin = "flatpark";
      }
    ];
  };
}
