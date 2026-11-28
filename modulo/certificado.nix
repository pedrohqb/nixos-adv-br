# Certificado digital: leitor de cartão, Tessera (drivers e assinadores web),
# PJeOffice Pro, PJe-Calc e os navegadores em Flatpak, onde o token funciona.
{ config, lib, ... }:

let
  cfg = config.adv-br;

  drivers = {
    safenet = "SafeNet";
    safesign = "SafeSign";
    serproid = "SerproID";
    epass2003 = "ePass2003";
  };

  navegadores = {
    firefox = "org.mozilla.firefox";
    chromium = "org.chromium.Chromium";
    chrome = "com.google.Chrome";
    brave = "com.brave.Browser";
    edge = "com.microsoft.Edge";
  };

  flatpark = appId: {
    inherit appId;
    origin = "flatpark";
  };
in
{
  config = lib.mkIf cfg.enable {
    services.pcscd.enable = true;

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
      ++ lib.optionals cfg.assinadoresWeb [
        (flatpark "io.github.pedrohqb.Tessera.Signer.WebPKI")
        (flatpark "io.github.pedrohqb.Tessera.Signer.SoftplanWebSigner")
        (flatpark "io.github.pedrohqb.Tessera.Signer.CertisignWebSigner")
      ]
      ++ map (n: navegadores.${n}) cfg.navegadores
      ++ lib.optional cfg.pjecalc (flatpark "br.jus.trt8.PJeCalc");
    };

    # O instalador ativa o Firefox nativo; com o Firefox em Flatpak (onde funcionam
    # o token e os assinadores), ele sai, para não haver dois Firefox no menu.
    programs.firefox.enable = lib.mkIf (lib.elem "firefox" cfg.navegadores) (lib.mkForce false);
  };
}
