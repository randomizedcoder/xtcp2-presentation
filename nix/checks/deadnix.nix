# nix/checks/deadnix.nix
#
# `deadnix --fail` — unused Nix bindings and arguments.
#
{
  pkgs,
  versions,
  src,
}:

pkgs.runCommand "deck-deadnix" { nativeBuildInputs = [ versions.deadnix ]; } ''
  deadnix --fail ${src}
  echo "deadnix: clean" > $out
''
