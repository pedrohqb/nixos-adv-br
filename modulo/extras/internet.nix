# Internet (navegadores e OneDrive já vêm na instalação básica).
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.adv-br;
in
{
  config = lib.mkIf (cfg.enable && cfg.extras.internet) {
    environment.systemPackages = with pkgs; [
      qbittorrent
      # Com o Node.js no lugar do Deno, para os vídeos do YouTube: o Deno 2.9.8
      # do nixos-26.05 não compila e não está no cache.
      (yt-dlp.override { jsRuntime = nodejs; })
    ];
  };
}
