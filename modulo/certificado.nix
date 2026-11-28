# Certificado digital: leitor de cartão, Tessera (o hub de tokens, com os
# drivers), PJeOffice Pro e PJe-Calc. Os navegadores e os assinadores web são
# nativos (navegadores.nix); o Tessera os atende pela aba de apps nativos.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;

  drivers = {
    safenet = "SafeNet";
    safesign = "SafeSign";
    serproid = "SerproID";
    epass2003 = "ePass2003";
  };

  flatpark = appId: {
    inherit appId;
    origin = "flatpark";
  };
in
{
  config = lib.mkIf cfg.enable {
    services.pcscd.enable = true;

    # O Tessera entrega os tokens aos outros programas pelo servidor do p11-kit
    # do sistema. O p11-kit do NixOS vem sem as unidades do systemd (e sem a
    # ativação por socket), então o servidor sobe aqui como serviço do usuário,
    # como o Tessera faz no Debian; é ele que os apps em Flatpak usam.
    environment.systemPackages = [ pkgs.p11-kit ];
    systemd.user.services.p11-kit-server = {
      description = "p11-kit server";
      documentation = [ "man:p11-kit(8)" ];
      wantedBy = [ "default.target" ];
      serviceConfig = {
        ExecStartPre = "${pkgs.coreutils}/bin/mkdir -p -m 700 %t/p11-kit";
        ExecStart = "${pkgs.p11-kit.bin}/bin/p11-kit server -f -n %t/p11-kit/pkcs11 pkcs11:";
        Restart = "on-failure";
      };
    };

    # Os apps nativos (navegadores, LibreOffice, Evolution, Papers e os
    # assinadores web) recebem os tokens pelo
    # p11-kit-proxy.so, que o Tessera procura em /usr/lib, onde ele fica no
    # Arch e em outras distribuições. No NixOS ele não existe ali: o link resolve.
    systemd.tmpfiles.rules = [
      "L+ /usr/lib/p11-kit-proxy.so - - - - ${pkgs.p11-kit}/lib/p11-kit-proxy.so"
    ];

    services.flatpak = {
      enable = true;
      remotes = [
        {
          name = "flathub";
          location = "https://dl.flathub.org/repo/flathub.flatpakrepo";
        }
        {
          name = "flatpark";
          location = "https://dl.flatpark.org/flatpark.flatpakrepo";
        }
      ];
      update.auto = {
        enable = true;
        onCalendar = "weekly";
      };
      packages = [
        (flatpark "io.github.pedrohqb.Tessera")
        (flatpark "br.jus.cnj.PJeOfficePro")
        "com.github.tchx84.Flatseal"
      ]
      ++ map (t: flatpark "io.github.pedrohqb.Tessera.Driver.${drivers.${t}}") cfg.tokens
      ++ lib.optional cfg.pjecalc (flatpark "br.jus.trt8.PJeCalc");
    };
  };
}
