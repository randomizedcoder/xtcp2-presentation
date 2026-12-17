# nix/versions.nix
#
# Pinned versions for the presentation flake.
#
# Single source of truth — every other module reads from here. Changing a
# version here propagates to the site, the PDF, the dev shell and the checks.
#
{ pkgs }:

{
  # reveal.js, from the npm registry tarball. To bump: change version, then
  #   nix store prefetch-file https://registry.npmjs.org/reveal.js/-/reveal.js-<v>.tgz
  # and paste the hash.
  revealJs = {
    version = "5.1.0";
    hash = "sha256-UkyvhH6YAzWVlD2ZRyXdNX0gx9B60Yr7qpMvFTXmNuc=";
  };

  # Fonts bundled into the site, so the deck renders identically on the
  # presenter's laptop, the venue machine and in the PDF. Both are SIL OFL.
  inherit (pkgs) inter jetbrains-mono;

  # Serving and export.
  inherit (pkgs) python3 chromium decktape;

  # Review helpers.
  inherit (pkgs) poppler-utils imagemagick qrencode;

  # Nix lint/format, as in xtcp2.
  inherit (pkgs) deadnix statix nixfmt;
}
