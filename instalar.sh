# Acrescenta o nixos-adv-br a um NixOS recém-instalado pelo instalador gráfico.
# Uso: sudo nix --extra-experimental-features "nix-command flakes" run github:pedrohqb/nixos-adv-br

dir=/etc/nixos

if [ "$(id -u)" -ne 0 ]; then
  echo "Rode com sudo:"
  echo '  sudo nix --extra-experimental-features "nix-command flakes" run github:pedrohqb/nixos-adv-br'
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

# No VMware, as ferramentas de convidado (tela, área de transferência, pastas).
# Nas VMs do QEMU (GNOME Boxes, virt-manager) o nixos-adv-br já cuida disso;
# no VirtualBox e no Hyper-V, o instalador do NixOS.
if [ "$(systemd-detect-virt 2>/dev/null)" = vmware ]; then
  sed -i '$i\  virtualisation.vmware.guest.enable = true;' "$dir/adv-br.nix"
fi

echo "==> Aplicando a configuração (pode levar um bom tempo na primeira vez)"
# --refresh: busca a versão atual do nixos-adv-br no GitHub, não a guardada
# em cache pelo Nix (que vale por uma hora).
if ! nixos-rebuild switch --refresh --flake "$dir#$host"; then
  echo
  echo "A aplicação falhou. Nada mudou no sistema em uso."
  echo "Para desfazer e tentar de novo: sudo rm $dir/flake.nix $dir/flake.lock $dir/adv-br.nix"
  exit 1
fi

echo
echo "Pronto! Reinicie o computador."
echo "Os programas em Flatpak (navegadores, Tessera, PJeOffice Pro) são instalados"
echo "em segundo plano, assim que houver internet; podem levar alguns minutos."
echo "Suas escolhas ficam em $dir/adv-br.nix."
