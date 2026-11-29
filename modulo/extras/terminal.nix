# Terminal: os equivalentes do CachyOS (https://github.com/pedrohqb/package-
# list),
# só os de uso diário. Os de diagnóstico (hdparm, dmidecode, smartctl,
# vainfo...) ficam para quando precisar: `nix shell nixpkgs#hdparm`.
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
  config = lib.mkIf (cfg.enable && cfg.extras.terminal) {
    environment.systemPackages = with pkgs; [
      # Monitoramento
      btop
      duf
      fastfetch
      # Editor (o nano já vem no NixOS)
      micro
      # Arquivos
      pv
      rsync
      tree
      unrar
      unzip
      wget
      # Identificar um token ou outro dispositivo (lsusb, lspci)
      pciutils
      usbutils
      # Rede (dig, nslookup)
      dnsutils
      # Próprio do NixOS: o que mudou entre duas versões do sistema
      nvd
    ];

    # Busca de arquivos (locate), com o índice atualizado todo dia.
    services.locate.enable = true;

    # nh: aplica e limpa o sistema com saída legível (`nh os switch`).
    programs.nh = {
      enable = true;
      flake = "/etc/nixos";
    };

    # Pastas de rede NFS (no Arquivos, pastas SMB do Windows já funcionam).
    boot.supportedFilesystems = [ "nfs" ];
  };
}
