# nix/devshell.nix
#
# `nix develop` lands here: every tool the deck needs, plus the helpers from
# nix/scripts.nix on PATH. No magic env vars; the shellHook only prints help.
#
{
  pkgs,
  versions,
  scripts,
}:

pkgs.mkShell {
  name = "xtcp2-presentation";

  packages = (builtins.attrValues scripts) ++ [
    versions.python3
    versions.chromium
    versions.decktape
    versions.poppler-utils
    versions.imagemagick
    versions.qrencode
    versions.nixfmt
    versions.statix
    versions.deadnix
    pkgs.git
  ];

  shellHook = ''
    deck-help
  '';
}
