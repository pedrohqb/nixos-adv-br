# Papéis de parede: a coleção de https://gitlab.com/dwt1/wallpapers, baixada
# por cada computador em segundo plano (e atualizada toda semana), com um
# deles, escolhido ao acaso na primeira vez, como papel de parede padrão.
# Todos aparecem em Configurações > Aparência.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;

  pasta = "/var/lib/adv-br/papeis-de-parede";
  repositorio = "https://gitlab.com/dwt1/wallpapers.git";
in
{
  config = lib.mkIf cfg.enable {
    systemd.services.adv-br-papeis-de-parede = {
      description = "Baixa e atualiza os papéis de parede";
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      path = with pkgs; [
        coreutils
        findutils
        git
        gnused
      ];
      serviceConfig = {
        Type = "oneshot";
        Nice = 19;
        IOSchedulingClass = "idle";
        # Sem internet, tenta de novo mais tarde.
        Restart = "on-failure";
        RestartSec = "15min";
      };
      script = ''
        mkdir -p ${pasta}
        cd ${pasta} || exit 1

        if [ -d repo/.git ]; then
          git -C repo fetch --depth 1 origin
          git -C repo reset --hard FETCH_HEAD
          git -C repo clean -fdq
        else
          rm -rf repo repo.tmp
          git clone --depth 1 ${repositorio} repo.tmp
          mv repo.tmp repo
        fi

        imagens=$(find "$PWD/repo" -maxdepth 1 -type f \
          \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' \) | sort)

        # O padrão: um ao acaso, escolhido uma vez (ou de novo, se o escolhido
        # sumir do repositório).
        if [ ! -e atual ]; then
          ln -sfn "$(printf '%s\n' "$imagens" | shuf -n 1)" atual
        fi

        # A lista para Configurações > Aparência.
        mkdir -p share/gnome-background-properties
        {
          echo '<?xml version="1.0" encoding="UTF-8"?>'
          echo '<!DOCTYPE wallpapers SYSTEM "gnome-wp-list.dtd">'
          echo '<wallpapers>'
          printf '%s\n' "$imagens" | while IFS= read -r f; do
            nome=$(basename "$f" | sed 's/\.[^.]*$//; s/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
            arquivo=$(printf '%s' "$f" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')
            echo "  <wallpaper deleted=\"false\"><name>$nome</name><filename>$arquivo</filename><options>zoom</options></wallpaper>"
          done
          echo '</wallpapers>'
        } > share/gnome-background-properties/adv-br.xml.tmp
        mv share/gnome-background-properties/adv-br.xml.tmp share/gnome-background-properties/adv-br.xml
      '';
    };

    # Em segundo plano: um minuto depois do boot e, depois, uma vez por semana.
    systemd.timers.adv-br-papeis-de-parede = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "1min";
        OnUnitActiveSec = "1w";
        Persistent = true;
      };
    };

    environment.sessionVariables.XDG_DATA_DIRS = [ "${pasta}/share" ];

    # O papel de parede padrão (cada usuário pode trocar em Configurações).
    programs.dconf.profiles.user.databases = [
      {
        settings = {
          "org/gnome/desktop/background" = {
            picture-uri = "file://${pasta}/atual";
            picture-uri-dark = "file://${pasta}/atual";
            picture-options = "zoom";
          };
          "org/gnome/desktop/screensaver".picture-uri = "file://${pasta}/atual";
        };
      }
    ];
  };
}
