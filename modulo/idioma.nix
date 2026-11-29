# Português do Brasil nos programas. O idioma do sistema é o escolhido no
# instalador gráfico; aqui garantimos que os programas que não seguem o sistema
# sozinhos tenham o português disponível e o usem.
{
  config,
  lib,
  ...
}:

let
  cfg = config.adv-br;
in
{
  config = lib.mkIf cfg.enable {
    # O português sempre disponível, mesmo que o sistema tenha sido instalado
    # em outro idioma: assim dá para trocar em Configurações > Sistema >
    # Região e idioma.
    i18n.extraLocales = [ "pt_BR.UTF-8/UTF-8" ];

    # Firefox: pacote de idioma pt-BR, interface no idioma do sistema e
    # verificação ortográfica com os dicionários instalados (pt-BR incluído).
    # Sem travar: cada usuário pode mudar nas configurações do Firefox.
    programs.firefox = {
      languagePacks = [ "pt-BR" ];
      policies.Preferences = {
        "intl.locale.requested" = {
          Value = "";
          Status = "default";
        };
        "spellchecker.dictionary_path" = {
          Value = "/run/current-system/sw/share/hunspell";
          Status = "default";
        };
      };
    };

    # Flatpak: traduções em português (e inglês) de todos os aplicativos.
    # Sem isso, o Flatpak decide pelo idioma de quem instala, que aqui é o
    # serviço do sistema, e pode baixar só o inglês.
    systemd.services.flatpak-managed-install.preStart = ''
      ${config.services.flatpak.package}/bin/flatpak config --system --set languages "pt;en"
    '';
  };
}
