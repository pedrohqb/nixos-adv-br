# Assinadores web: Lacuna Web PKI, Softplan WebSigner (e-SAJ) e Certisign
# WebSigner. São temporários: o e-SAJ deve ser descontinuado.
#
# Cada um tem duas partes: a extensão do navegador, que fala com o site, e um
# programa, que a extensão abre por "native messaging". O programa vem das
# extensões do Tessera no FlatPark (io.github.pedrohqb.Tessera.Signer.*,
# instaladas em certificado.nix): o FlatPark acompanha as versões dos
# fornecedores toda semana, e o Flatpak baixa o pacote do fornecedor na
# instalação, confere o sha256 e o desempacota em extra/. Assim, uma versão
# nova de um fornecedor não quebra a montagem do sistema.
#
# Os navegadores são nativos: aqui fica só o ambiente FHS que roda esse
# programa direto da pasta do Flatpak (os da Lacuna são um único arquivo .NET,
# que não pode ser alterado com patchelf).
#
# Os programas carregam libaetpkss.so.3 (a opção "Dispositivos SafeSign AET"
# do plugin, ou "SafeSign" no da Certisign). Aqui esse nome é o
# p11-kit-proxy.so do sistema, que enxerga os tokens servidos pelo Tessera.
{ pkgs, lib }:

let
  # Onde o Flatpak do sistema deixa cada extensão (`active` aponta para a
  # versão atual).
  extensao = nome: "/var/lib/flatpak/runtime/io.github.pedrohqb.Tessera.Signer.${nome}/x86_64/stable/active/files/extra";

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
      pasta,
    }:
    pkgs.buildFHSEnv {
      name = "adv-br-${nome}";
      targetPkgs = p: bibliotecas p ++ [ aetpkss ];
      runScript = pkgs.writeShellScript "adv-br-${nome}-iniciar" ''
        if [ ! -e ${pasta}/${programa} ]; then
          echo "adv-br: ${nome} ainda não instalado (extensão do Tessera no FlatPark)" >&2
          exit 1
        fi
        export LD_LIBRARY_PATH=/usr/lib''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}
        cd ${pasta}
        exec ./${programa} "$@"
      '';
    };

  # Os três assinadores: a extensão do Tessera, o nome do "native messaging
  # host", o programa e as extensões de navegador autorizadas (as mesmas do
  # signer.toml do Tessera).
  assinadores = {
    webpki = {
      flatpak = "io.github.pedrohqb.Tessera.Signer.WebPKI";
      nome = "webpki";
      host = "com.lacunasoftware.webpki";
      descricao = "Lacuna Web PKI";
      programa = ambiente {
        nome = "webpki";
        pasta = extensao "WebPKI";
        programa = "webpki";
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
      flatpak = "io.github.pedrohqb.Tessera.Signer.SoftplanWebSigner";
      nome = "softplan-websigner";
      host = "br.com.softplan.webpki";
      descricao = "Softplan WebSigner";
      programa = ambiente {
        nome = "softplan-websigner";
        pasta = extensao "SoftplanWebSigner";
        programa = "websigner";
        aetpkss = aetpkssProxy;
      };
      chrome = [ "bbafmabaelnnkondpfpjmdklbmfnbmol" ];
      firefox = [
        "websigner@softplan.com.br"
        "websigner@softplan_com_br"
      ];
    };
    certisign = {
      flatpak = "io.github.pedrohqb.Tessera.Signer.CertisignWebSigner";
      nome = "certisign-websigner";
      host = "br.com.certisign.websigner";
      descricao = "Certisign WebSigner";
      programa = ambiente {
        nome = "certisign-websigner";
        # Roda da pasta que tem res/, com os diálogos (ver apply_extra.sh do
        # Tessera).
        pasta = extensao "CertisignWebSigner";
        programa = "cswebsigner";
        aetpkss = aetpkssSemConfianca;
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
