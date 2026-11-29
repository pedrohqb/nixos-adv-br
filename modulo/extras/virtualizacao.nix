# Virtualização e Contêineres: máquinas virtuais, programas do Windows,
# contêineres e apps de Android.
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
  config = lib.mkIf (cfg.enable && cfg.extras.virtualizacao) {
    environment.systemPackages = with pkgs; [
      bottles
      distroshelf
      distrobox
      # adb, para os apps de Android
      android-tools
    ];

    # Máquinas virtuais, com o TPM emulado que o Windows 11 exige.
    virtualisation.libvirtd = {
      enable = true;
      qemu.swtpm.enable = true;
    };
    programs.virt-manager.enable = true;
    # Passar um dispositivo USB (o token, por exemplo) para dentro da VM.
    virtualisation.spiceUSBRedirection.enable = true;
    users.users = lib.genAttrs cfg.usuarios (_: {
      extraGroups = [ "libvirtd" ];
    });

    # Contêineres (DistroShelf e Distrobox).
    virtualisation.podman.enable = true;

    # Apps de Android. Depois da instalação, uma vez:
    #   sudo waydroid init          (ou: sudo waydroid init -s GAPPS, com a Play Store)
    virtualisation.waydroid.enable = true;
  };
}
