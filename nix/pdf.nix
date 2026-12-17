# nix/pdf.nix
#
# Renders the deck to a 16:9 PDF, one page per slide (backup slides
# included), with decktape driving the pinned Chromium inside the build
# sandbox. Reveal is loaded from file://, so no web server is needed.
#
# Fonts come from the site itself (@font-face), so the fontconfig set here
# only matters for glyph fallback.
#
{
  pkgs,
  versions,
  site,
}:

pkgs.runCommand "xtcp2-deck-pdf"
  {
    nativeBuildInputs = [
      versions.decktape
      versions.chromium
    ];
    FONTCONFIG_FILE = pkgs.makeFontsConf {
      fontDirectories = [
        versions.inter
        versions.jetbrains-mono
        pkgs.dejavu_fonts
      ];
    };
  }
  ''
    export HOME=$TMPDIR
    mkdir -p $out
    decktape reveal \
      --chrome-path ${versions.chromium}/bin/chromium \
      --chrome-arg=--no-sandbox \
      --chrome-arg=--disable-gpu \
      --size 1600x900 \
      "file://${site}/index.html" \
      $out/slides.pdf
  ''
