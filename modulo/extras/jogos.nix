# Jogos: lojas e launchers (Steam, Heroic, Lutris), ferramentas de desempenho
# (MangoHud, GOverlay, ProtonPlus, gamescope, GameMode) e jogos livres. Tudo
# nativo.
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
  config = lib.mkIf (cfg.enable && cfg.extras.jogos) {
    # Steam, com o gamescope e o GameMode (desempenho durante o jogo). Liga
    # também as bibliotecas de vídeo de 32 bits.
    programs.steam.enable = true;
    programs.gamescope.enable = true;
    programs.gamemode.enable = true;

    environment.systemPackages = with pkgs; [
      # Lojas e launchers: Epic, GOG e Amazon (Heroic); demais (Lutris)
      heroic
      lutris
      # Desempenho na tela (MangoHud e o configurador GOverlay) e versões do
      # Proton (ProtonPlus)
      mangohud
      goverlay
      protonplus

      # Corrida
      extremetuxracer
      supertuxkart
      # Esporte
      kdePackages.kolf
      # Estratégia e Simulação (Augustus e OpenRCT2 exigem os arquivos dos
      # jogos originais, Caesar III e RollerCoaster Tycoon 2)
      zeroad
      augustus
      openrct2
      # Plataforma
      supertux
      mari0
      # Tiro
      xonotic
    ];
  };
}
