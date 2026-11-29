# Criado pelo nixos-adv-br (https://github.com/pedrohqb/nixos-adv-br).
# Junta a configuração do instalador (configuration.nix) com a do nixos-adv-br.
# As suas escolhas ficam em adv-br.nix.
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixos-adv-br = {
      url = "github:pedrohqb/nixos-adv-br/estavel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, nixos-adv-br, ... }:
    let
      sistema = nixpkgs.lib.nixosSystem {
        modules = [
          ./configuration.nix
          nixos-adv-br.nixosModules.default
          ./adv-br.nix
        ];
      };
    in
    {
      # "adv-br" é o nome fixo, usado pela atualização automática; o outro é o
      # nome do computador na instalação, que o nixos-rebuild usa sem #nome.
      nixosConfigurations = {
        adv-br = sistema;
      }
      // {
        "@HOST@" = sistema;
      };
    };
}
