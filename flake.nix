{
  description = "NixOS para advogados: estação de trabalho com certificado digital, PJe e e-SAJ";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nix-flatpak.url = "github:gmodena/nix-flatpak/?ref=latest";
  };

  outputs =
    {
      self,
      nixpkgs,
      nix-flatpak,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      # O módulo, para importar numa configuração NixOS.
      nixosModules.default = {
        imports = [
          nix-flatpak.nixosModules.nix-flatpak
          ./modulo
        ];
      };

      # O comando de instalação:
      #   sudo nix --extra-experimental-features "nix-command flakes" run --refresh github:pedrohqb/nixos-adv-br/estavel
      packages.${system}.default = pkgs.writeShellApplication {
        name = "adv-br-instalar";
        runtimeInputs = [
          pkgs.coreutils
          pkgs.gnused
          pkgs.gnugrep
          pkgs.zenity
          pkgs.dialog
          pkgs.ncurses
          pkgs.util-linux
          pkgs.findutils
          pkgs.getent
        ];
        text = builtins.readFile ./instalar.sh;
        # O modelo vai junto, para o comando copiar para /etc/nixos.
        runtimeEnv.ADV_BR_MODELO = "${./modelo}";
      };

      apps.${system}.default = {
        type = "app";
        program = "${self.packages.${system}.default}/bin/adv-br-instalar";
      };
    };
}
