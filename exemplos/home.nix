# Exemplo de configuração pessoal (Home Manager) para o nixos-adv-br.
#
# O nixos-adv-br cuida do sistema; este arquivo cuida da SUA conta: e-mail,
# assinatura, navegador, doca, pastas, nuvem e preferências do GNOME.
# Como usar: veja "Configuração pessoal (opcional)" no README.
#
# Troque os dados do bloco `eu` e apague o que não quiser. Tudo o que é
# senha, código de verificação ou QR code continua sendo feito por você, no
# próprio programa, na primeira vez: nada de senha neste arquivo.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  # ── Seus dados ────────────────────────────────────────────────────────────
  eu = {
    usuario = "fulano"; # o seu usuário no computador
    nome = "Fulano de Tal";
    email = "fulano@escritorio.com.br";
    oab = "OAB/SP nº 000.000";
    escritorio = "Escritório Exemplo Advogados";
    telefone = "+55 11 0000-0000";
    site = "https://www.escritorio.com.br";

    # Onde está o seu e-mail profissional:
    #   "microsoft365"  Microsoft 365 / Outlook / Exchange Online (pelo Evolution)
    #   "google"        Google Workspace ou Gmail (pelas Contas on-line do GNOME)
    #   null            nenhum: configure à mão
    contaEmail = "microsoft365";

    # Navegador do dia a dia (precisa estar em `navegadores` no adv-br.nix):
    # "chromium", "firefox", "chrome", "brave" ou "edge".
    navegador = "chromium";
  };

  home = "/home/${eu.usuario}";

  desktopNavegador = {
    chromium = "chromium-browser.desktop";
    firefox = "firefox.desktop";
    chrome = "google-chrome.desktop";
    brave = "brave-browser.desktop";
    edge = "microsoft-edge.desktop";
  };

  # Favoritos de tribunais e serviços (exemplo de São Paulo; troque pelos seus).
  favoritos = [
    {
      name = "e-SAJ TJSP";
      url = "https://esaj.tjsp.jus.br/esaj/portal.do";
    }
    {
      name = "eproc TJSP 1º grau";
      url = "https://eproc1g.tjsp.jus.br/eproc/";
    }
    {
      name = "eproc TJSP Execução Fiscal e Fazenda";
      url = "https://eproc1g-ef.tjsp.jus.br/eproc/";
    }
    {
      name = "Comunica (DJEN)";
      url = "https://comunica.pje.jus.br/";
    }
    {
      name = "Domicílio Judicial Eletrônico";
      url = "https://domicilio-eletronico.pdpj.jus.br/";
    }
    {
      name = "STJ";
      url = "https://www.stj.jus.br/";
    }
    {
      name = "STF";
      url = "https://portal.stf.jus.br/";
    }
  ];

  # Assinatura de e-mail (HTML), usada pelo Evolution.
  assinatura = ''
    <p style="font-family: sans-serif; font-size: 10pt;">
    <b>${eu.nome}</b><br>
    ${eu.oab}<br>
    ${eu.escritorio}<br>
    ${eu.telefone} · <a href="${eu.site}">${lib.removePrefix "https://" eu.site}</a>
    </p>
  '';

  # ── Conta Microsoft 365 no Evolution ──────────────────────────────────────
  # São os mesmos arquivos que o assistente do Evolution cria. Eles só são
  # copiados se ainda não existirem: depois disso, o Evolution é quem manda e
  # você pode mudar tudo por ele. Na primeira abertura, o Evolution abre a
  # tela de login da Microsoft (com a verificação em duas etapas).
  ews = rec {
    colecao = "adv-br-m365";
    conta = "adv-br-m365-correio";
    identidade = "adv-br-m365-identidade";
    envio = "adv-br-m365-envio";
    assinaturaUid = "adv-br-assinatura";
    autenticacao = ''
      [Authentication]
      Host=outlook.office365.com
      Method=Office365
      Port=443
      User=${eu.email}

      [Security]
      Method=none

      [Ews Backend]
      Email=${eu.email}
      Hosturl=https://outlook.office365.com/EWS/Exchange.asmx
    '';
    fontes = {
      "${colecao}.source" = ''
        [Data Source]
        DisplayName=${eu.escritorio} (Microsoft 365)
        Enabled=true
        Parent=

        [Collection]
        BackendName=ews
        Identity=${eu.email}
        CalendarEnabled=true
        ContactsEnabled=true
        MailEnabled=true

        ${autenticacao}
      '';
      "${conta}.source" = ''
        [Data Source]
        DisplayName=${eu.email}
        Enabled=true
        Parent=${colecao}

        [Mail Account]
        BackendName=ews
        IdentityUid=${identidade}
        NeedsInitialSetup=true

        [Offline]
        StaySynchronized=true

        ${autenticacao}
      '';
      "${identidade}.source" = ''
        [Data Source]
        DisplayName=${eu.email}
        Enabled=true
        Parent=${colecao}

        [Mail Identity]
        Address=${eu.email}
        Name=${eu.nome}
        Organization=${eu.escritorio}
        SignatureUid=${assinaturaUid}

        [Mail Submission]
        TransportUid=${envio}
        RepliesToOriginFolder=false

        [Mail Composition]
        ReplyStyle=quoted
        SignImip=true
      '';
      "${envio}.source" = ''
        [Data Source]
        DisplayName=${eu.email}
        Enabled=true
        Parent=${colecao}

        [Mail Transport]
        BackendName=ews

        ${autenticacao}
      '';
    };
  };

  # Assinatura do Evolution: a descrição e o arquivo com o texto.
  fonteAssinatura = ''
    [Data Source]
    DisplayName=${eu.nome}
    Enabled=true
    Parent=

    [Mail Signature]
    MimeType=text/html
  '';

  # ── Conta Google nas Contas on-line do GNOME ──────────────────────────────
  # O GNOME mostra a conta pedindo para entrar; o Evolution, a Agenda e os
  # Contatos passam a usá-la sozinhos.
  contaGoogle = ''
    [Account account_adv_br_google]
    Provider=google
    Identity=${eu.email}
    PresentationIdentity=${eu.email}
    MailEnabled=true
    CalendarEnabled=true
    ContactsEnabled=true
    FilesEnabled=true
  '';

  # Copia um arquivo para a pasta pessoal só se ele ainda não existir (para o
  # programa poder alterá-lo depois).
  copiarSeNaoExistir = destino: conteudo: ''
    if [ ! -e "${destino}" ]; then
      run mkdir -p "$(dirname "${destino}")"
      run install -m 600 ${pkgs.writeText (baseNameOf destino) conteudo} "${destino}"
    fi
  '';
in
{
  home.username = eu.usuario;
  home.homeDirectory = home;
  home.stateVersion = "26.05";

  # ── Contas de e-mail, agenda e contatos ───────────────────────────────────
  home.activation.contas = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    lib.concatStrings (
      lib.optionals (eu.contaEmail == "microsoft365") (
        lib.mapAttrsToList (
          arquivo: conteudo: copiarSeNaoExistir "${home}/.config/evolution/sources/${arquivo}" conteudo
        ) ews.fontes
        ++ [
          (copiarSeNaoExistir "${home}/.config/evolution/sources/${ews.assinaturaUid}.source" fonteAssinatura)
          (copiarSeNaoExistir "${home}/.local/share/evolution/signatures/${ews.assinaturaUid}" assinatura)
        ]
      )
      ++ lib.optional (eu.contaEmail == "google") (
        copiarSeNaoExistir "${home}/.config/goa-1.0/accounts.conf" contaGoogle
      )
    )
  );

  # ── GNOME: doca, relógio, janelas, energia, privacidade ───────────────────
  dconf.settings = {
    # Doca, da esquerda para a direita.
    "org/gnome/shell".favorite-apps = [
      desktopNavegador.${eu.navegador}
      "org.gnome.Evolution.desktop"
      "com.rtosta.zapzap.desktop"
      "org.keepassxc.KeePassXC.desktop"
      "com.anthropic.ClaudeDesktop.desktop"
      "com.openai.ChatGPT.desktop"
      "org.gnome.Nautilus.desktop"
      "org.gnome.Ptyxis.desktop"
      # Troque, acrescente ou tire à vontade, por exemplo:
      "teams-for-linux.desktop"
      "writer.desktop"
      "org.gnome.Papers.desktop"
      "io.github.pedrohqb.Tessera.desktop"
      "br.jus.cnj.PJeOfficePro.desktop"
    ];

    "org/gnome/shell/extensions/dash-to-dock" = {
      dock-position = "BOTTOM";
      dock-fixed = true;
      extend-height = false;
      dash-max-icon-size = 40;
      click-action = "minimize-or-previews";
      show-trash = true;
      show-mounts = true;
    };

    # Relógio com dia da semana e 24 horas; bateria em porcentagem.
    "org/gnome/desktop/interface" = {
      clock-format = "24h";
      clock-show-weekday = true;
      show-battery-percentage = true;
    };

    # Botões de minimizar, maximizar e fechar nas janelas, como no Windows.
    "org/gnome/desktop/wm/preferences".button-layout = "appmenu:minimize,maximize,close";

    # Teclado ABNT2 (troque se o seu for outro).
    "org/gnome/desktop/input-sources".sources = [
      (lib.hm.gvariant.mkTuple [
        "xkb"
        "br"
      ])
    ];

    # Toque no touchpad conta como clique.
    "org/gnome/desktop/peripherals/touchpad".tap-to-click = true;

    # Luz noturna no fim do dia.
    "org/gnome/settings-daemon/plugins/color".night-light-enabled = true;

    # Tela apaga em 10 minutos e bloqueia na hora (sigilo profissional).
    "org/gnome/desktop/session".idle-delay = lib.hm.gvariant.mkUint32 600;
    "org/gnome/desktop/screensaver" = {
      lock-enabled = true;
      lock-delay = lib.hm.gvariant.mkUint32 0;
    };

    # Lixeira e arquivos temporários com mais de 30 dias são apagados.
    "org/gnome/desktop/privacy" = {
      remove-old-trash-files = true;
      remove-old-temp-files = true;
      old-files-age = lib.hm.gvariant.mkUint32 30;
    };

    # Arquivos em lista, com as pastas primeiro.
    "org/gnome/nautilus/preferences".default-folder-viewer = "list-view";
    "org/gtk/gtk4/settings/file-chooser".sort-directories-first = true;
    "org/gtk/settings/file-chooser".sort-directories-first = true;
  };

  # ── Programas padrão ──────────────────────────────────────────────────────
  # O nixos-adv-br já escolhe o navegador, o leitor de PDF, o LibreOffice e o
  # Evolution como padrão. Para mudar, use Configurações > Aplicativos >
  # Aplicativos padrão (não use xdg.mimeApps aqui: ele trava essa tela).

  # ── Pastas ────────────────────────────────────────────────────────────────
  # Atalhos na barra lateral do Arquivos e das janelas de abrir e salvar
  # (copiados só na primeira vez, para você poder acrescentar outros).
  home.activation.pastas = lib.hm.dag.entryAfter [ "writeBoundary" ] (
    ''
      run mkdir -p "${home}/Documentos/Processos" "${home}/OneDrive" "${home}/PDF"
    ''
    + copiarSeNaoExistir "${home}/.config/gtk-3.0/bookmarks" ''
      file://${home}/OneDrive OneDrive
      file://${home}/PDF PDFs impressos
      file://${home}/Documentos/Processos Processos
    ''
  );

  # ── OneDrive ──────────────────────────────────────────────────────────────
  # Na primeira vez, rode `onedrive` no Console e siga o link para entrar na
  # conta Microsoft. Depois disso, a sincronização roda sozinha.
  programs.onedrive = {
    enable = true;
    package = null; # já vem no sistema
    settings = {
      sync_dir = "~/OneDrive";
      skip_dotfiles = "true";
      skip_file = "~*|.~*|*.tmp|*.partial|*.swp|.directory";
    };
  };
  systemd.user.services.onedrive = {
    Unit = {
      Description = "Sincronização do OneDrive";
      After = [ "network-online.target" ];
      # Só depois de entrar na conta pela primeira vez.
      ConditionPathExists = "%h/.config/onedrive/refresh_token";
    };
    Service = {
      ExecStart = "${pkgs.onedrive}/bin/onedrive --monitor";
      Restart = "on-failure";
      RestartSec = 30;
    };
    Install.WantedBy = [ "default.target" ];
  };

  # ── Firefox ───────────────────────────────────────────────────────────────
  # Entrar na conta Firefox (para sincronizar) é feito no próprio Firefox.
  programs.firefox = {
    enable = true;
    package = null; # já vem no sistema
    # A pasta tradicional do Firefox, que funciona em qualquer versão.
    configPath = ".mozilla/firefox";
    profiles.padrao = {
      id = 0;
      isDefault = true;
      settings = {
        "browser.startup.page" = 3; # reabre as abas da última vez
        "browser.download.useDownloadDir" = false; # pergunta onde salvar
        "intl.accept_languages" = "pt-BR, pt, en-US, en";
        "signon.rememberSignons" = false; # senhas ficam no KeePassXC
        "browser.toolbars.bookmarks.visibility" = "always";
      };
      bookmarks = {
        force = true;
        settings = [
          {
            name = "Tribunais";
            toolbar = true;
            bookmarks = favoritos;
          }
        ];
      };
    };
  };

  # ── Chromium (e Brave, se usar) ───────────────────────────────────────────
  # Instala sozinhas as extensões dos assinadores e do KeePassXC.
  programs.chromium = {
    enable = true;
    package = null; # já vem no sistema
    extensions = [
      { id = "dcngeagmmhegagicpcmpinaoklddcgon"; } # Web PKI (Lacuna)
      { id = "bbafmabaelnnkondpfpjmdklbmfnbmol"; } # WebSigner (Softplan, e-SAJ)
      { id = "acfifjfajpekbmhmjppnmmjgmhjkildl"; } # WebSigner (Certisign)
      { id = "oboonakemofpalcgghocfoadofidjkkk"; } # KeePassXC-Browser
    ];
  };
  programs.brave = {
    enable = true;
    package = null;
    inherit (config.programs.chromium) extensions;
  };

  # ── KeePassXC (senhas) ────────────────────────────────────────────────────
  # Abre junto com o GNOME, na barra.
  xdg.autostart = {
    enable = true;
    entries = [ "${pkgs.keepassxc}/share/applications/org.keepassxc.KeePassXC.desktop" ];
  };
  programs.keepassxc = {
    enable = true;
    package = null; # já vem no sistema
    settings = {
      Browser.Enabled = true; # preenche senhas no navegador
      GUI = {
        ShowTrayIcon = true;
        MinimizeToTray = true;
        MinimizeOnClose = true;
      };
      Security = {
        LockDatabaseIdle = true;
        LockDatabaseIdleSeconds = 600;
        LockDatabaseScreenLock = true;
      };
    };
  };

  # ── Joplin (anotações), sincronizado pelo OneDrive ────────────────────────
  programs.joplin-desktop = {
    enable = true;
    sync = {
      target = "onedrive";
      interval = "10m";
    };
  };

  # ── Git (para quem usa os programas de desenvolvimento) ───────────────────
  programs.git = {
    enable = true;
    settings.user = {
      name = eu.nome;
      email = eu.email;
    };
  };

  # Teams, ZapZap (WhatsApp), Telegram e Zoom não têm o que configurar aqui:
  # o login é feito no próprio programa, por senha ou QR code.
}
