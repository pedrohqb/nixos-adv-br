# Sistema e Manutenção, mais os utilitários de linha de comando do
# gnome.Brewfile (o Flatseal já vem na instalação básica).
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
  config = lib.mkIf (cfg.enable && cfg.extras.sistema) {
    environment.systemPackages = with pkgs; [
      gearlever
      gnome-extension-manager
      mission-center
      warehouse
      # Áudio: controle por aplicativo e por saída
      pavucontrol
      # Utilitários de linha de comando
      graphicsmagick
      rdfind
      ripgrep
      sysbench
    ];
  };
}
