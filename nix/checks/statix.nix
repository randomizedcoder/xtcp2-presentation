# nix/checks/statix.nix
#
# `statix check` — Nix antipatterns. Findings are fixed by rewriting the
# code, never silenced with `# statix: ignore` (same policy as xtcp2).
#
{
  pkgs,
  versions,
  src,
}:

pkgs.runCommand "deck-statix" { nativeBuildInputs = [ versions.statix ]; } ''
  cp -r ${src}/. ./tree && chmod -R +w ./tree
  statix check -o errfmt ./tree
  echo "statix: clean" > $out
''
