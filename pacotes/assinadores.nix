# Assinadores web, nativos: Lacuna Web PKI, Softplan WebSigner (e-SAJ) e
# Certisign WebSigner. São temporários: o e-SAJ deve ser descontinuado.
#
# Cada um tem duas partes: a extensão do navegador, que fala com o site, e um
# programa, que a extensão abre por "native messaging". Aqui fica o programa,
# baixado do fornecedor (com o sha256 fixado, os mesmos do Tessera e do
# distrobox-adv-br) e rodado num ambiente FHS: os da Lacuna são um único
# arquivo .NET, que não pode ser alterado com patchelf.
#
# Os programas carregam libaetpkss.so.3 (a opção "Dispositivos SafeSign AET"
# do plugin, ou "SafeSign" no da Certisign). Aqui esse nome é o
# p11-kit-proxy.so do sistema, que enxerga os tokens servidos pelo Tessera.
{ pkgs, lib }:

let
  # A Lacuna e a Softplan só mantêm o pacote mais recente na mesma URL: quando
  # sai versão nova, o sha256 muda e é preciso atualizar aqui (o Tessera avisa
  # por issue semanal, em docs/signers.md).
  fontes = {
    webpki = pkgs.fetchurl {
      name = "webpki.deb";
      url = "https://get.webpkiplugin.com/Downloads/2.17.0/setup-deb-64";
      hash = "sha256-zyhGQbs3ht6m8wA/vLXAv4uDzJqzeXWqh/9ozcQqwvQ=";
    };
    softplan = pkgs.fetchurl {
      name = "websigner.deb";
      # O endereço do próprio CloudFront: websigner.softplan.com.br manda uma
      # cadeia de certificados incompleta.
      url = "https://d1qzl0w4epswjx.cloudfront.net/Downloads/2.15.0/webpki-chrome-64-deb";
      hash = "sha256-BPpB6WLZHk1zN/RwdHlDe/Zg8ZBX+sY4KftGeE7ggok=";
    };
    certisign = pkgs.fetchurl {
      name = "cswebsigner.deb";
      url = "https://get.websignerplugin.com/Downloads/2.17.7/setup-deb-64";
      hash = "sha256-BJgfBz9hrH6GYuwS89ab4cuAkBMYNpNaER751bASq/s=";
    };
  };

  # libaetpkss.so.3 -> p11-kit-proxy.so (Web PKI e Softplan).
  aetpkssProxy = pkgs.runCommand "adv-br-libaetpkss" { } ''
    mkdir -p $out/lib
    ln -s ${pkgs.p11-kit}/lib/p11-kit-proxy.so $out/lib/libaetpkss.so.3
  '';

  # O programa da Certisign trava (SIGSEGV) ao listar o "token" do repositório
  # de confiança do p11-kit. O hide-trust.c do Tessera esconde esses slots.
  aetpkssSemConfianca = pkgs.stdenv.mkDerivation {
    pname = "adv-br-hide-trust";
    version = "0.4.8";
    src = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/pedrohqb/tessera/0e15ca442dd4bcabc834f37fb4a799879686a05e/flatpak/extensions/CertisignWebSigner/hide-trust.c";
      hash = "sha256-QS5ubLIqEVuIV87flXhW+Va0RGR5FL5WIq8H866KnLk=";
    };
    dontUnpack = true;
    nativeBuildInputs = [ pkgs.pkg-config ];
    buildInputs = [ pkgs.p11-kit ];
    buildPhase = ''
      cp $src hide-trust.c
      substituteInPlace hide-trust.c \
        --replace-fail /usr/lib/x86_64-linux-gnu/pkcs11/p11-kit-client.so ${pkgs.p11-kit}/lib/p11-kit-proxy.so
      $CC -shared -fPIC -O2 -Wall -o libaetpkss.so.3 hide-trust.c $(pkg-config --cflags p11-kit-1)
    '';
    installPhase = "install -Dm755 libaetpkss.so.3 -t $out/lib";
  };

  # O conteúdo do pacote do fornecedor, sem alterar os binários.
  desempacotar =
    nome: fonte: extra:
    pkgs.stdenvNoCC.mkDerivation {
      name = "adv-br-${nome}-programa";
      src = fonte;
      nativeBuildInputs = [ pkgs.dpkg ];
      dontUnpack = true;
      dontFixup = true;
      installPhase = ''
        dpkg-deb -x $src deb
        mkdir -p $out
        cp -r deb/opt/. $out/
        ${extra}
      '';
    };

  # Bibliotecas de que os programas precisam: .NET e Avalonia (Lacuna) e
  # GTK 3 (Certisign).
  bibliotecas =
    p: with p; [
      stdenv.cc.cc.lib
      zlib
      icu
      openssl
      curl
      libxml2
      fontconfig
      freetype
      expat
      glib
      gtk3
      libx11
      libice
      libsm
      libxrandr
      libxcursor
      libxi
      libxext
      libxrender
    ];

  ambiente =
    {
      nome,
      programa,
      aetpkss,
      pasta ? null,
    }:
    pkgs.buildFHSEnv {
      name = "adv-br-${nome}";
      targetPkgs = p: bibliotecas p ++ [ aetpkss ];
      runScript = pkgs.writeShellScript "adv-br-${nome}-iniciar" ''
        export LD_LIBRARY_PATH=/usr/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
        ${lib.optionalString (pasta != null) "cd ${pasta}"}
        exec ${programa} "$@"
      '';
    };

  webpki = desempacotar "webpki" fontes.webpki "";
  softplan = desempacotar "softplan" fontes.softplan "";

  # Como no Tessera: o programa abre os diálogos em
  # /opt/certisign-websigner/res/<nome>.glade; cada caminho é trocado, no
  # próprio binário, por res/<nome>.glade (mais curto) e o programa roda da
  # pasta que tem res/.
  certisign = desempacotar "certisign" fontes.certisign ''
    cd $out/certisign-websigner
    old='/opt/certisign-websigner/res/[a-z_0-9]+\.glade'
    grep -obUaE "$old" cswebsigner | while IFS=: read -r offset path; do
      printf 'res/%s\000' "''${path##*/}" | dd of=cswebsigner bs=1 seek="$offset" conv=notrunc 2>/dev/null
    done
    if grep -qaE "$old" cswebsigner; then
      echo "um caminho de diálogo ficou sem trocar" >&2
      exit 1
    fi
  '';

  # Os três assinadores: o nome do "native messaging host", o programa e as
  # extensões autorizadas (as mesmas do signer.toml do Tessera).
  assinadores = {
    webpki = {
      nome = "webpki";
      host = "com.lacunasoftware.webpki";
      descricao = "Lacuna Web PKI";
      programa = ambiente {
        nome = "webpki";
        programa = "${webpki}/lacuna-webpki/webpki";
        aetpkss = aetpkssProxy;
      };
      chrome = [
        "dcngeagmmhegagicpcmpinaoklddcgon"
        "nedeegdmhlnmboboahchfpkmdnnemapd"
      ];
      firefox = [
        "webpki@lacunasoftware.com"
        "webpki-beta@lacunasoftware.com"
      ];
    };
    softplan = {
      nome = "softplan-websigner";
      host = "br.com.softplan.webpki";
      descricao = "Softplan WebSigner";
      programa = ambiente {
        nome = "softplan-websigner";
        programa = "${softplan}/softplan-websigner/websigner";
        aetpkss = aetpkssProxy;
      };
      chrome = [ "bbafmabaelnnkondpfpjmdklbmfnbmol" ];
      firefox = [
        "websigner@softplan.com.br"
        "websigner@softplan_com_br"
      ];
    };
    certisign = {
      nome = "certisign-websigner";
      host = "br.com.certisign.websigner";
      descricao = "Certisign WebSigner";
      programa = ambiente {
        nome = "certisign-websigner";
        programa = "./cswebsigner";
        aetpkss = aetpkssSemConfianca;
        pasta = "${certisign}/certisign-websigner";
      };
      chrome = [ "acfifjfajpekbmhmjppnmmjgmhjkildl" ];
      firefox = [ "websigner@certisign.com.br" ];
    };
  };

  caminho = a: "${a.programa}/bin/adv-br-${a.nome}";

  # Os manifestos de native messaging: um formato para o Firefox e outro para
  # os navegadores derivados do Chromium.
  manifestoFirefox =
    a:
    builtins.toJSON {
      name = a.host;
      description = a.descricao;
      path = caminho a;
      type = "stdio";
      allowed_extensions = a.firefox;
    };
  manifestoChromium =
    a:
    builtins.toJSON {
      name = a.host;
      description = a.descricao;
      path = caminho a;
      type = "stdio";
      allowed_origins = map (id: "chrome-extension://${id}/") a.chrome;
    };
in
{
  inherit assinadores;

  # Pacote com os manifestos, no formato que o NixOS espera:
  # lib/mozilla/native-messaging-hosts (Firefox) e
  # share/adv-br/chromium (para os links na pasta pessoal).
  manifestos =
    nomes:
    pkgs.runCommand "adv-br-assinadores-manifestos" { } (
      ''
        mkdir -p $out/lib/mozilla/native-messaging-hosts $out/share/adv-br/chromium
      ''
      + lib.concatMapStrings (
        n:
        let
          a = assinadores.${n};
        in
        ''
          cat > $out/lib/mozilla/native-messaging-hosts/${a.host}.json <<'EOF'
          ${manifestoFirefox a}
          EOF
          cat > $out/share/adv-br/chromium/${a.host}.json <<'EOF'
          ${manifestoChromium a}
          EOF
        ''
      ) nomes
    );
}
