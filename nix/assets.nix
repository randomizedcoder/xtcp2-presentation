# nix/assets.nix
#
# Third-party assets the deck loads: reveal.js (dist + notes/highlight
# plugins) and the two bundled fonts. Laid out exactly as the site serves
# them, so both the built site and the `dev` server can drop this tree in
# beside index.html.
#
#   vendor/reveal.js/{dist,plugin/notes,plugin/highlight,LICENSE}
#   fonts/{InterVariable.ttf,JetBrainsMono-Regular.otf,JetBrainsMono-Bold.otf}
#
{ pkgs, versions }:

let
  inherit (versions) revealJs;
  tarball = pkgs.fetchurl {
    url = "https://registry.npmjs.org/reveal.js/-/reveal.js-${revealJs.version}.tgz";
    inherit (revealJs) hash;
  };
in
pkgs.runCommand "deck-assets-reveal-${revealJs.version}" { } ''
  tar -xzf ${tarball}
  mkdir -p $out/vendor/reveal.js/plugin $out/fonts
  cp -r package/dist package/LICENSE $out/vendor/reveal.js/
  cp -r package/plugin/notes package/plugin/highlight $out/vendor/reveal.js/plugin/

  cp ${versions.inter}/share/fonts/truetype/InterVariable.ttf $out/fonts/
  cp ${versions.jetbrains-mono}/share/fonts/opentype/JetBrainsMono-Regular.otf $out/fonts/
  cp ${versions.jetbrains-mono}/share/fonts/opentype/JetBrainsMono-Bold.otf $out/fonts/
''
