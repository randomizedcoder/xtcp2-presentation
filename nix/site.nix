# nix/site.nix
#
# The deck as a self-contained static site: the authored files from the repo
# plus nix/assets.nix. Open result/index.html directly, or serve it.
#
# Only index.html, css/ and img/ are taken from the repo, so editing the README or
# the Nix tree does not rebuild the site (or re-render the PDF).
#
{
  pkgs,
  lib,
  src,
  assets,
}:

let
  deckSrc = lib.fileset.toSource {
    root = src;
    fileset = lib.fileset.unions [
      (src + "/index.html")
      (src + "/css")
      (lib.fileset.maybeMissing (src + "/img"))
    ];
  };
in
pkgs.runCommand "xtcp2-deck-site" { } ''
  mkdir -p $out
  cp -r ${deckSrc}/. $out/
  cp -r ${assets}/. $out/
  chmod -R u+w $out
''
