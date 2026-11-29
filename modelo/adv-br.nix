# Suas escolhas no nixos-adv-br. Depois de mudar algo, aplique com:
#   sudo nixos-rebuild switch --flake /etc/nixos#adv-br
# Todas as opções estão explicadas no README:
#   https://github.com/pedrohqb/nixos-adv-br#opções
{
  adv-br = {
    enable = true;

    # Quem usa o computador: ganha acesso ao scanner, à impressora e às VMs.
    usuarios = [ "@USUARIO@" ];

    # Drivers do seu token ou cartão. Deixe só o seu, se souber qual é:
    #   "safenet"   SafeNet (eToken, Token 5110 e outros)
    #   "safesign"  SafeSign (GD Burti, StarSign e outros)
    #   "serproid"  SerproID
    #   "epass2003" ePass2003 formatado pelo programa da Feitian
    # (o OpenSC, que atende muitos cartões e tokens, já vem no Tessera)
    tokens = [
      "safenet"
      "safesign"
      "serproid"
      "epass2003"
    ];

    # Navegadores (nativos): "firefox", "chromium", "chrome", "brave", "edge".
    navegadores = [
      "firefox"
      "chromium"
      "brave"
    ];

    # Assinadores web (nativos), para o e-SAJ e outros sistemas. Tire os que
    # não usar: "webpki" (Lacuna Web PKI), "softplan" (Softplan WebSigner, do
    # e-SAJ) e "certisign" (Certisign WebSigner).
    assinadoresWeb = [
      "webpki"
      "softplan"
      "certisign"
    ];

    # PJe-Calc, da Justiça do Trabalho.
    pjecalc = false;

    # Os demais programas do gnome.Brewfile: áudio e vídeo, imagens, IA,
    # desenvolvimento, música, virtualização e utilitários.
    extras = true;
  };
}
