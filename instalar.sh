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

# Escolha dos extras, numa lista para marcar (com espaço) e confirmar (com
# Enter). Sem terminal (ou com Esc), ficam os padrões do adv-br.nix.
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
if [ -t 0 ] && [ -t 1 ]; then
  nomes=()
  itens=()
  while IFS='|' read -r nome valor descricao; do
    [ -n "${rotulos[$nome]:-}" ] || continue
    nomes+=("$nome")
    if [ "$valor" = true ]; then estado=ON; else estado=OFF; fi
    itens+=("${rotulos[$nome]}" "$descricao" "$estado")
  done < <(sed -nE 's/^      ([A-Za-z]+) = (true|false); # (.*)$/\1|\2|\3/p' "$dir/adv-br.nix")
  if escolhidos=$(whiptail --title "nixos-adv-br: programas extras" --separate-output \
    --checklist "Além da instalação básica, quais programas instalar?\nEspaço marca ou desmarca; Enter confirma. Dá para mudar depois no $dir/adv-br.nix." \
    24 110 14 "${itens[@]}" 3>&1 1>&2 2>&3); then
    for nome in "${nomes[@]}"; do
      if grep -qxF "${rotulos[$nome]}" <<<"$escolhidos"; then valor=true; else valor=false; fi
      sed -i -E "s/^(      $nome = )(true|false);/\1$valor;/" "$dir/adv-br.nix"
    done
  fi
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
