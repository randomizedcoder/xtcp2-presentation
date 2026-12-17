#
# flake.nix — xtcp2-presentation
#
# Thin orchestrator, in the style of the xtcp2 flake. Every concern lives under
# ./nix/ and is wired up by ./nix/default.nix. Only Nix is needed on the host:
# reveal.js, fonts, the web server, Chromium and decktape all come from here.
#
# This repo uses git's SHA-256 object format, which Nix's libgit2 cannot open,
# so address the flake as `path:.` rather than `.`.
#
# Quick references:
#   nix develop path:.                # shell with every tool; run `deck-help`
#   nix run path:.#dev                # serve the working tree (edit, then refresh)
#   nix run path:.#serve              # serve the built, self-contained deck
#   nix build path:.                  # the deck as a static site in ./result
#   nix build path:.#pdf              # result/slides.pdf, one 16:9 page per slide
#   nix run path:.#pdf                # build the PDF and copy it to ./slides.pdf
#   nix run path:.#contact-sheet      # one PNG of every slide, for layout review
#   nix flake check path:.            # formatting, Nix lint, asset refs, PDF render
#
{
  description = "xtcp2 conference presentation (reveal.js)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    {
      nixpkgs,
      flake-utils,
      ...
    }:
    # Chromium (PDF export) is Linux-only in nixpkgs.
    flake-utils.lib.eachSystem [ "x86_64-linux" "aarch64-linux" ] (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        aggregator = import ./nix {
          inherit pkgs;
          inherit (nixpkgs) lib;
          src = ./.;
        };
      in
      {
        inherit (aggregator)
          packages
          devShells
          checks
          apps
          formatter
          ;
      }
    );
}
