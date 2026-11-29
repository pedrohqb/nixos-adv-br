# nixos-adv-br: estação de trabalho NixOS para advogados.
# Aqui ficam as opções; o que cada parte instala está nos outros arquivos.
{ config, lib, ... }:

let
  inherit (lib) mkOption mkEnableOption types;
in
{
  imports = [
    ./sistema.nix
    ./gnome.nix
    ./certificado.nix
    ./navegadores.nix
    ./programas.nix
    ./idioma.nix
    ./papel-de-parede.nix
    ./extras
  ];

  options.adv-br = {
    enable = mkEnableOption "a estação de trabalho para advogados";

    usuarios = mkOption {
      type = types.listOf types.str;
      default = [ ];
      example = [ "maria" ];
      description = "Usuários com acesso ao scanner, à impressora e às máquinas virtuais.";
    };

    tokens = mkOption {
      type = types.listOf (
        types.enum [
          "safenet"
          "safesign"
          "serproid"
          "epass2003"
          "remoteid"
        ]
      );
      default = [
        "safenet"
        "safesign"
        "serproid"
        "epass2003"
      ];
      description = "Drivers de token do Tessera a instalar (\"remoteid\": certificado em nuvem da Certisign, experimental).";
    };

    navegadores = mkOption {
      type = types.listOf (
        types.enum [
          "firefox"
          "chromium"
          "chrome"
          "brave"
          "edge"
        ]
      );
      default = [
        "firefox"
        "chromium"
        "brave"
      ];
      description = "Navegadores nativos, com os assinadores web.";
    };

    assinadoresWeb = mkOption {
      type = types.listOf (
        types.enum [
          "webpki"
          "softplan"
          "certisign"
        ]
      );
      default = [
        "webpki"
        "softplan"
        "certisign"
      ];
      description = "Assinadores web nativos: Lacuna Web PKI, Softplan WebSigner (e-SAJ) e Certisign WebSigner.";
    };

    # Antiga; hoje é `extras.pjecalc`.
    pjecalc = mkOption {
      type = types.nullOr types.bool;
      default = null;
      visible = false;
    };

    atualizacaoAutomatica = mkOption {
      type = types.bool;
      default = true;
      description = "Atualiza o sistema uma vez por semana; a nova versão entra no próximo boot.";
    };
  };

  # A antiga opção `pjecalc` continua valendo, com um aviso.
  config = lib.mkIf (config.adv-br.pjecalc != null) {
    adv-br.extras.pjecalc = lib.mkOverride 90 config.adv-br.pjecalc;
    warnings = [ "adv-br.pjecalc mudou para adv-br.extras.pjecalc; troque no /etc/nixos/adv-br.nix." ];
  };
}
