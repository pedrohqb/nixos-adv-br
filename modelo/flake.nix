# Criado pelo nixos-adv-br (https://github.com/pedrohqb/nixos-adv-br).
# Junta a configuração do instalador (configuration.nix) com a do nixos-adv-br.
# As suas escolhas ficam em adv-br.nix.
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixos-adv-br = {
      url = "github:pedrohqb/nixos-adv-br";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, nixos-adv-br, ... }:
    {
      nixosConfigurations."@HOST@" = nixpkgs.lib.nixosSystem {
        modules = [
          ./configuration.nix
          nixos-adv-br.nixosModules.default
          ./adv-br.nix
        ];
      };
    };
}
