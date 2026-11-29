# Papéis de parede da coleção https://gitlab.com/dwt1/wallpapers, com um deles
# escolhido ao acaso (a partir da revisão) como padrão, e a lista para
# Configurações > Aparência. As imagens ficam onde o Nix baixou o repositório
# (links, sem cópia).
{ pkgs, lib }:

let
  rev = "021753b2aef4a8625f444d7e2e0f99406a95cd45";
in
pkgs.stdenvNoCC.mkDerivation {
  pname = "adv-br-papeis-de-parede";
  version = "0-unstable-2025-03-05";

  src = pkgs.fetchFromGitLab {
    owner = "dwt1";
    repo = "wallpapers";
    inherit rev;
    hash = "sha256-mr+DRleAeG7afvHGap5FhBy0PTdngClWCBKrWYYTpXo=";
  };

  dontUnpack = true;
  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    pasta=$out/share/backgrounds/adv-br
    mkdir -p $pasta $out/share/gnome-background-properties

    find $src -type f \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) | sort > lista
    total=$(wc -l < lista)
    [ "$total" -gt 0 ]

    xml=$out/share/gnome-background-properties/adv-br.xml
    {
      echo '<?xml version="1.0" encoding="UTF-8"?>'
      echo '<!DOCTYPE wallpapers SYSTEM "gnome-wp-list.dtd">'
      echo '<wallpapers>'
    } > $xml
    while IFS= read -r f; do
      # Nome do link: o caminho dentro do repositório, sem barras.
      nome=$(printf '%s' "''${f#$src/}" | tr '/' '-')
      ln -s "$f" "$pasta/$nome"
      titulo=$(printf '%s' "''${nome%.*}" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
      arquivo=$(printf '%s' "$pasta/$nome" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
      echo "  <wallpaper deleted=\"false\"><name>$titulo</name><filename>$arquivo</filename><options>zoom</options></wallpaper>" >> $xml
    done < lista
    echo '</wallpapers>' >> $xml

    # O padrão, "ao acaso": a posição vem dos primeiros dígitos da revisão.
    n=$(( 0x${builtins.substring 0 8 rev} % total + 1 ))
    ln -s "$(sed -n "''${n}p" lista)" $pasta/padrao

    runHook postInstall
  '';

  meta = {
    description = "Papéis de parede da coleção dwt1/wallpapers";
    homepage = "https://gitlab.com/dwt1/wallpapers";
    platforms = lib.platforms.all;
  };
}
