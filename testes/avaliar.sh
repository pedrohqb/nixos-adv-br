#!/usr/bin/env bash
# Avalia o nixos-adv-br como num NixOS recém-instalado pelo instalador gráfico
# (testes/instalador), em várias combinações de opções, e o exemplo de
# configuração pessoal. Só avalia (não baixa nem monta os programas): pega erro
# de código, de opção e de pacote que não existe.
#
# Uso, da raiz do repositório: testes/avaliar.sh
# Com cópias locais das entradas: NIXPKGS=... NIX_FLATPAK=... HOME_MANAGER=...
set -euo pipefail

raiz=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

entradas=(--override-input nixos-adv-br "path:$raiz")
if [ -n "${NIXPKGS:-}" ]; then
  entradas+=(--override-input nixpkgs "path:$NIXPKGS")
fi
if [ -n "${NIX_FLATPAK:-}" ]; then
  entradas+=(--override-input nixos-adv-br/nix-flatpak "path:$NIX_FLATPAK")
fi
entradasPessoal=("${entradas[@]}")
if [ -n "${HOME_MANAGER:-}" ]; then
  entradasPessoal+=(--override-input home-manager "path:$HOME_MANAGER")
fi
nix=(nix --extra-experimental-features "nix-command flakes")

# O /etc/nixos que o instalador do nixos-adv-br monta.
mkdir "$tmp/sistema"
cp "$raiz"/testes/instalador/*.nix "$tmp/sistema/"
sed 's/@HOST@/nixos/' "$raiz/modelo/flake.nix" >"$tmp/sistema/flake.nix"
sed 's/@USUARIO@/maria/' "$raiz/modelo/adv-br.nix" >"$tmp/sistema/adv-br.nix"

avaliar() { # nome módulo-extra
  printf '%-40s' "$1"
  "${nix[@]}" eval --raw "${entradas[@]}" \
    "$tmp/sistema#nixosConfigurations.adv-br" \
    --apply "s: (s.extendModules { modules = [ ($2) ]; }).config.system.build.toplevel.drvPath" \
    >/dev/null
  echo ok
}

avaliar "padrão" '{ }'
avaliar "todos os extras" '{ lib, ... }: { adv-br.extras = lib.mkForce true; }'
avaliar "nenhum extra, mínimo" '{ lib, ... }: {
  adv-br.extras = lib.mkForce false;
  adv-br.tokens = lib.mkForce [ ];
  adv-br.assinadoresWeb = lib.mkForce [ ];
  adv-br.navegadores = lib.mkForce [ "chromium" ];
}'
avaliar "outros navegadores, PJe-Calc" '{ lib, ... }: {
  adv-br.navegadores = lib.mkForce [ "firefox" "chrome" "edge" ];
  adv-br.tokens = lib.mkForce [ "remoteid" ];
  adv-br.extras.pjecalc = lib.mkForce true;
  adv-br.atualizacaoAutomatica = lib.mkForce false;
}'
avaliar "opção antiga pjecalc, extras = true" '{
  imports = [
    { adv-br.extras = true; }
    { adv-br.extras.jogos = false; }
  ];
  adv-br.pjecalc = true;
}'
avaliar "o nome do computador" '{ }' # (o mesmo sistema, pelo outro nome)
"${nix[@]}" eval --raw "${entradas[@]}" "$tmp/sistema#nixosConfigurations.nixos.config.system.build.toplevel.drvPath" >/dev/null

# O exemplo de configuração pessoal (Home Manager).
mkdir "$tmp/pessoal"
cp "$tmp"/sistema/{configuration,hardware-configuration,adv-br}.nix "$tmp/pessoal/"
sed 's/users\.fulano/users.maria/' "$raiz/exemplos/flake.nix" >"$tmp/pessoal/flake.nix"
sed 's/usuario = "fulano"/usuario = "maria"/' "$raiz/exemplos/home.nix" >"$tmp/pessoal/home.nix"
printf '%-40s' "exemplo de configuração pessoal"
"${nix[@]}" eval --raw "${entradasPessoal[@]}" \
  "$tmp/pessoal#nixosConfigurations.adv-br.config.home-manager.users.maria.home-files.drvPath" >/dev/null
"${nix[@]}" eval --raw "${entradasPessoal[@]}" \
  "$tmp/pessoal#nixosConfigurations.adv-br.config.system.build.toplevel.drvPath" >/dev/null
echo ok

# O instalador.
bash -n "$raiz/instalar.sh"
echo "Tudo certo."
