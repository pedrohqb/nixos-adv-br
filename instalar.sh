# Acrescenta o nixos-adv-br a um NixOS recém-instalado pelo instalador gráfico.
# Uso: sudo nix --extra-experimental-features "nix-command flakes" run --refresh github:pedrohqb/nixos-adv-br/estavel

dir=/etc/nixos

if [ "$(id -u)" -ne 0 ]; then
  echo "Rode com sudo:"
  echo '  sudo nix --extra-experimental-features "nix-command flakes" run --refresh github:pedrohqb/nixos-adv-br/estavel'
  exit 1
fi

if [ ! -f "$dir/configuration.nix" ]; then
  echo "Não achei $dir/configuration.nix. Instale primeiro o NixOS pelo instalador gráfico."
  exit 1
fi

if [ -e "$dir/flake.nix" ]; then
  echo "O $dir já tem um flake.nix: o nixos-adv-br já foi instalado, ou o sistema já usa flakes."
  echo "Para aplicar mudanças: sudo nixos-rebuild switch --flake $dir"
  exit 1
fi

# O nixos-adv-br é feito para o GNOME; outra área de trabalho escolhida no
# instalador (KDE Plasma, Xfce...) entra em conflito com ele.
if grep -v '^[[:space:]]*#' "$dir/configuration.nix" |
  grep -Eq 'desktopManager\.(plasma6|plasma5|xfce|cinnamon|mate|lxqt|budgie|pantheon|deepin|enlightenment|cosmic)\.enable|displayManager\.(sddm|lightdm|cosmic-greeter)\.enable'; then
  echo "O $dir/configuration.nix tem outra área de trabalho que não o GNOME."
  echo "Reinstale o NixOS escolhendo o GNOME no instalador gráfico."
  exit 1
fi

host="$(cat /proc/sys/kernel/hostname)"
usuario="${SUDO_USER:-}"
if [ -z "$usuario" ] || [ "$usuario" = root ]; then
  echo "Rode a partir do seu usuário, com sudo (não como root)."
  exit 1
fi

echo "==> Criando $dir/flake.nix e $dir/adv-br.nix (máquina: $host, usuário: $usuario)"
sed "s/@HOST@/$host/" "$ADV_BR_MODELO/flake.nix" > "$dir/flake.nix"
sed "s/@USUARIO@/$usuario/" "$ADV_BR_MODELO/adv-br.nix" > "$dir/adv-br.nix"
chmod 644 "$dir/flake.nix" "$dir/adv-br.nix"

# Escolha dos extras. Numa janela do GNOME (zenity), aberta na sessão de quem
# rodou o sudo; sem ela, numa lista no próprio terminal (dialog). Cancelar
# interrompe a instalação sem mudar nada; sem nenhuma das duas, ficam os
# padrões do adv-br.nix.
declare -A rotulos=(
  [ia]="Inteligência artificial"
  [terminal]="Terminal"
  [pjecalc]="PJe-Calc"
  [audioVideo]="Áudio e vídeo"
  [comunicacao]="Comunicação"
  [desenvolvimento]="Desenvolvimento"
  [estudo]="Estudo e leitura"
  [gravacao]="Gravação de mídias"
  [imagens]="Imagens e fotografia"
  [internet]="Internet"
  [musica]="Música e rádio"
  [virtualizacao]="Virtualização"
  [celular]="Celular"
  [jogos]="Jogos"
)
nomes=()
valores=()
descricoes=()
while IFS='|' read -r nome valor descricao; do
  [ -n "${rotulos[$nome]:-}" ] || continue
  nomes+=("$nome")
  valores+=("$valor")
  descricoes+=("$descricao")
done < <(sed -nE 's/^      ([A-Za-z]+) = (true|false); # (.*)$/\1|\2|\3/p' "$dir/adv-br.nix")

titulo="nixos-adv-br: programas extras"
pergunta="Além da instalação básica, quais programas instalar? Dá para mudar depois no $dir/adv-br.nix."
escolhidos=""
escolheu=false
cancelou=false
erros="$(mktemp)"

# A sessão gráfica de quem rodou o sudo.
uid="$(id -u "$usuario")"
wayland="$(find "/run/user/$uid" -maxdepth 1 -name 'wayland-*' ! -name '*.lock' -print -quit 2>/dev/null || true)"
if [ -n "$wayland" ]; then
  linhas=()
  for k in "${!nomes[@]}"; do
    if [ "${valores[$k]}" = true ]; then marcado=TRUE; else marcado=FALSE; fi
    linhas+=("$marcado" "${rotulos[${nomes[$k]}]}" "${descricoes[$k]}")
  done
  resultado=0
  escolhidos=$(runuser -u "$usuario" -- env XDG_RUNTIME_DIR="/run/user/$uid" \
    WAYLAND_DISPLAY="${wayland##*/}" DBUS_SESSION_BUS_ADDRESS="unix:path=/run/user/$uid/bus" \
    HOME="$(getent passwd "$usuario" | cut -d: -f6)" ZENITY_CANCEL=7 ZENITY_ESC=7 \
    zenity --list --checklist --title="$titulo" --text="$pergunta" \
    --width=900 --height=620 --separator=$'\n' \
    --ok-label="Instalar" --cancel-label="Cancelar" \
    --column="Instalar" --column="Categoria" --column="Programas" "${linhas[@]}" 2>"$erros") || resultado=$?
  if [ "$resultado" -eq 0 ]; then
    escolheu=true
  elif [ "$resultado" -eq 7 ]; then
    # Cancelar, Esc ou fechar a janela.
    cancelou=true
  else
    # A janela não abriu: segue com a lista no terminal.
    echo "(A janela não abriu: $(grep -v -i 'gtk-message' "$erros" | head -n 1). Segue a lista no terminal.)"
  fi
fi
if [ "$escolheu" = false ] && [ "$cancelou" = false ] && [ -t 0 ] && [ -t 1 ]; then
  colunas=$(tput cols 2>/dev/null || echo 80)
  altura=$(tput lines 2>/dev/null || echo 24)
  itens=()
  for k in "${!nomes[@]}"; do
    if [ "${valores[$k]}" = true ]; then estado=on; else estado=off; fi
    itens+=("${rotulos[${nomes[$k]}]}" "${descricoes[$k]}" "$estado")
  done
  resultado=0
  escolhidos=$(dialog --stdout --separate-output --title "$titulo" \
    --ok-label "Instalar" --cancel-label "Cancelar" \
    --checklist "$pergunta\nEspaço marca ou desmarca; Enter confirma." \
    $((altura - 2)) $((colunas - 4)) $((altura - 10)) "${itens[@]}") || resultado=$?
  clear
  if [ "$resultado" -eq 0 ]; then
    escolheu=true
  else
    cancelou=true
  fi
fi
rm -f "$erros"

if [ "$cancelou" = true ]; then
  rm -f "$dir/flake.nix" "$dir/adv-br.nix"
  echo "Instalação cancelada. Nada mudou no sistema."
  exit 1
fi

if [ "$escolheu" = true ]; then
  for nome in "${nomes[@]}"; do
    if grep -qxF "${rotulos[$nome]}" <<<"$escolhidos"; then valor=true; else valor=false; fi
    sed -i -E "s/^(      $nome = )(true|false);/\1$valor;/" "$dir/adv-br.nix"
  done
fi

# No VMware, as ferramentas de convidado (tela, área de transferência, pastas).
# Nas VMs do QEMU (GNOME Boxes, virt-manager) o nixos-adv-br já cuida disso;
# no VirtualBox e no Hyper-V, o instalador do NixOS.
if [ "$(systemd-detect-virt 2>/dev/null)" = vmware ]; then
  sed -i '$i\  virtualisation.vmware.guest.enable = true;' "$dir/adv-br.nix"
fi

echo "==> Aplicando a configuração (pode levar um bom tempo na primeira vez)"
# --refresh: busca a versão atual do nixos-adv-br no GitHub, não a guardada
# em cache pelo Nix (que vale por uma hora).
resultado=0
nixos-rebuild switch --refresh --flake "$dir#adv-br" || resultado=$?
if [ "$resultado" -eq 4 ]; then
  # A configuração entrou, mas algum serviço não subiu na hora (em geral, a
  # instalação dos Flatpaks, que continua em segundo plano).
  echo
  echo "A configuração foi aplicada, mas algum serviço não iniciou."
  echo "Os programas em Flatpak continuam sendo instalados em segundo plano."
  echo "Reinicie o computador. Para ver o que houve: systemctl --failed"
elif [ "$resultado" -ne 0 ]; then
  echo
  echo "A aplicação falhou. Nada mudou no sistema em uso."
  echo "Para desfazer e tentar de novo: sudo rm $dir/flake.nix $dir/flake.lock $dir/adv-br.nix"
  exit 1
fi

echo
echo "Pronto! Reinicie o computador."
echo "Os programas em Flatpak (Tessera, PJeOffice Pro e outros) são instalados"
echo "em segundo plano, assim que houver internet; podem levar alguns minutos."
echo "Suas escolhas ficam em $dir/adv-br.nix."
