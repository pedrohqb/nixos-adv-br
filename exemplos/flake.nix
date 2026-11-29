# Exemplo de /etc/nixos/flake.nix com a configuração pessoal (Home Manager).
# É o flake que o nixos-adv-br cria, com três acréscimos, marcados com (+).
# Veja "Configuração pessoal (opcional)" no README.
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixos-adv-br = {
      url = "github:pedrohqb/nixos-adv-br/estavel";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # (+) O Home Manager, da mesma versão do NixOS.
    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixos-adv-br,
      home-manager, # (+)
      ...
    }:
    let
      sistema = nixpkgs.lib.nixosSystem {
        modules = [
          ./configuration.nix
          nixos-adv-br.nixosModules.default
          ./adv-br.nix

          # (+) A sua configuração pessoal, em /etc/nixos/home.nix.
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            # Se já existir um arquivo que o Home Manager queira criar, ele
            # guarda o antigo com o final .antes, em vez de parar com erro.
            home-manager.backupFileExtension = "antes";
            # Troque "fulano" pelo seu usuário (o mesmo do home.nix).
            home-manager.users.fulano = import ./home.nix;
          }
        ];
      };
    in
    {
      # Troque "nixos" pelo nome do computador que já está no seu flake.nix.
      nixosConfigurations = {
        adv-br = sistema;
      }
      // {
        "nixos" = sistema;
      };
    };
}
