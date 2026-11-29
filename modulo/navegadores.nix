# Navegadores nativos e os assinadores web (Web PKI, Softplan WebSigner e
# Certisign WebSigner), também nativos: ver pacotes/assinadores.nix.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;
  assinadores = import ../pacotes/assinadores.nix { inherit pkgs lib; };
  manifestos = assinadores.manifestos cfg.assinadoresWeb;

  pacotes = {
    chromium = pkgs.chromium;
    chrome = pkgs.google-chrome;
    brave = pkgs.brave;
    edge = pkgs.microsoft-edge;
  };

  # Onde cada navegador derivado do Chromium procura os manifestos de native
  # messaging na pasta pessoal.
  pastas = {
    chromium = ".config/chromium/NativeMessagingHosts";
    chrome = ".config/google-chrome/NativeMessagingHosts";
    brave = ".config/BraveSoftware/Brave-Browser/NativeMessagingHosts";
    edge = ".config/microsoft-edge/NativeMessagingHosts";
  };

  chromiums = lib.filter (n: n != "firefox") cfg.navegadores;
in
{
  config = lib.mkIf cfg.enable {
    # O Firefox segue a lista `navegadores`, mesmo que o instalador gráfico o
    # tenha ligado no configuration.nix (por isso a prioridade maior).
    programs.firefox.enable = lib.mkOverride 90 (lib.elem "firefox" cfg.navegadores);
    programs.firefox.nativeMessagingHosts.packages = lib.optional (
      lib.elem "firefox" cfg.navegadores && cfg.assinadoresWeb != [ ]
    ) manifestos;

    environment.systemPackages = map (n: pacotes.${n}) chromiums;

    # Os manifestos dos derivados do Chromium vão na pasta pessoal de cada
    # usuário, como links (criados no login).
    systemd.user.tmpfiles.rules = lib.concatMap (
      n:
      [ "d %h/${pastas.${n}} 0755 - - -" ]
      ++ map (
        a:
        let
          host = assinadores.assinadores.${a}.host;
        in
        "L+ %h/${pastas.${n}}/${host}.json - - - - ${manifestos}/share/adv-br/chromium/${host}.json"
      ) cfg.assinadoresWeb
    ) chromiums;
  };
}
