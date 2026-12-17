# nix/default.nix
#
# Aggregator. Returns the per-system attribute set consumed by flake.nix.
#
{
  pkgs,
  lib,
  src,
}:

let
  versions = import ./versions.nix { inherit pkgs; };
  assets = import ./assets.nix { inherit pkgs versions; };
  site = import ./site.nix {
    inherit
      pkgs
      lib
      src
      assets
      ;
  };
  pdf = import ./pdf.nix { inherit pkgs versions site; };
  scripts = import ./scripts.nix {
    inherit
      pkgs
      versions
      assets
      site
      pdf
      ;
  };

  app = drv: {
    type = "app";
    program = lib.getExe drv;
    meta.description = drv.name;
  };
in
{
  packages = {
    default = site;
    inherit site pdf assets;
  }
  // scripts;

  apps = {
    default = app scripts.deck-dev;
    dev = app scripts.deck-dev;
    serve = app scripts.deck-serve;
    pdf = app scripts.deck-pdf;
    contact-sheet = app scripts.deck-contact-sheet;
    qr = app scripts.deck-qr;
  };

  devShells.default = import ./devshell.nix { inherit pkgs versions scripts; };

  checks = import ./checks {
    inherit
      pkgs
      src
      versions
      site
      pdf
      ;
  };

  formatter = versions.nixfmt;
}
