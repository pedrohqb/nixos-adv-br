# Inteligência Artificial: os aplicativos (Claude, ChatGPT e Antigravity, em
# Flatpak, do FlatPark, como no gnome.Brewfile) e os agentes de terminal
# (Claude Code, Codex e o Antigravity CLI).
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;

  flatpark = appId: {
    inherit appId;
    origin = "flatpark";
  };
in
{
  config = lib.mkIf (cfg.enable && cfg.extras.ia) {
    environment.systemPackages = with pkgs; [
      claude-code
      codex
    ];

    # Não existem no nixpkgs. O `antigravity` do nixpkgs é outro programa: o
    # Antigravity IDE (no estilo do VS Code), não o Antigravity 2.0, a central
    # de agentes do gnome.Brewfile. Vêm por último na fila dos Flatpaks: se um
    # deles falhar, não atrapalha o Tessera nem os drivers.
    services.flatpak.packages = lib.mkAfter [
      (flatpark "com.anthropic.ClaudeDesktop")
      (flatpark "com.openai.ChatGPT")
      (flatpark "com.google.Antigravity")
    ];

    # Antigravity CLI (agy), pelo instalador oficial da Google, como no
    # gnome.Brewfile: na primeira sessão de cada usuário, se ainda não houver
    # ~/.local/bin/agy. O instalador confere o sha512 do programa, e o próprio
    # agy se atualiza (`agy update`). O nix-ld deixa rodar o programa feito
    # para outras distribuições; ~/.local/bin entra no PATH.
    programs.nix-ld.enable = true;
    environment.localBinInPath = true;
    systemd.user.services.adv-br-antigravity-cli = {
      description = "Instala o Antigravity CLI (agy) pelo instalador da Google";
      wantedBy = [ "default.target" ];
      after = [ "network-online.target" ];
      unitConfig = {
        ConditionUser = "!@system";
        ConditionPathExists = "!%h/.local/bin/agy";
      };
      path = with pkgs; [
        bash
        coreutils
        curl
        gnugrep
        gnused
        gnutar
        gzip
        which
      ];
      serviceConfig = {
        Type = "oneshot";
        # Sem internet, tenta de novo mais tarde.
        Restart = "on-failure";
        RestartSec = "15min";
      };
      script = ''
        set -o pipefail
        # As demais ferramentas que o instalador procura (ldd, uname...).
        export PATH="$PATH:/run/current-system/sw/bin"
        curl -fsSL https://antigravity.google/cli/install.sh | bash -s -- --skip-path --skip-aliases
      '';
    };
  };
}
