# nix/scripts.nix
#
# Helper commands. Each is a writeShellApplication, so its bash is
# shellcheck'd at build time and its tools are pinned in runtimeInputs — the
# host needs nothing but Nix. They are on PATH in `nix develop` and exposed
# as `nix run .#<app>` by nix/default.nix.
#
{
  pkgs,
  versions,
  assets,
  site,
  pdf,
}:

let
  # Commands that act on the working tree must start from the repo root.
  requireRoot = ''
    if [ ! -f index.html ] || [ ! -d css ]; then
      echo "run this from the presentation repo root (index.html not found)" >&2
      exit 2
    fi
  '';
in
{
  # Serve the working tree with reveal.js and fonts overlaid from the store.
  # index.html and css/ are symlinks into the checkout, so an edit shows up
  # on browser refresh — no rebuild, and no vendor/ directory in git.
  deck-dev = pkgs.writeShellApplication {
    name = "deck-dev";
    runtimeInputs = [
      versions.python3
      pkgs.coreutils
    ];
    text = ''
      ${requireRoot}
      port="''${1:-8000}"
      root="$(pwd)"
      tmp="$(mktemp -d)"
      trap 'rm -rf "$tmp"' EXIT
      ln -s "$root/index.html" "$tmp/index.html"
      ln -s "$root/css" "$tmp/css"
      if [ -d "$root/img" ]; then ln -s "$root/img" "$tmp/img"; fi
      ln -s ${assets}/vendor "$tmp/vendor"
      ln -s ${assets}/fonts "$tmp/fonts"
      echo "Serving working tree on http://localhost:$port  (S = speaker view)"
      python3 -m http.server "$port" --bind 127.0.0.1 --directory "$tmp"
    '';
  };

  # Serve the built deck exactly as it was committed/staged.
  deck-serve = pkgs.writeShellApplication {
    name = "deck-serve";
    runtimeInputs = [ versions.python3 ];
    text = ''
      port="''${1:-8000}"
      echo "Serving ${site} on http://localhost:$port  (S = speaker view)"
      python3 -m http.server "$port" --bind 127.0.0.1 --directory ${site}
    '';
  };

  # Copy the Nix-built PDF next to the sources.
  deck-pdf = pkgs.writeShellApplication {
    name = "deck-pdf";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      out="''${1:-slides.pdf}"
      install -m 0644 ${pdf}/slides.pdf "$out"
      echo "wrote $out"
    '';
  };

  # Every slide on one PNG: the quickest way to spot overflow or clipping.
  deck-contact-sheet = pkgs.writeShellApplication {
    name = "deck-contact-sheet";
    runtimeInputs = [
      versions.poppler-utils
      versions.imagemagick
      pkgs.coreutils
    ];
    text = ''
      out="''${1:-contact-sheet.png}"
      tmp="$(mktemp -d)"
      trap 'rm -rf "$tmp"' EXIT
      pdftoppm -r 40 -png ${pdf}/slides.pdf "$tmp/pg"
      magick montage "$tmp"/pg-*.png -tile 5x -geometry +4+4 -background '#333' "$out"
      echo "wrote $out"
    '';
  };

  # QR code for the slides that point at the repo / slides URL.
  deck-qr = pkgs.writeShellApplication {
    name = "deck-qr";
    runtimeInputs = [
      versions.qrencode
      pkgs.coreutils
    ];
    text = ''
      ${requireRoot}
      if [ "$#" -lt 1 ]; then
        echo "usage: deck-qr URL [img/qr.svg]" >&2
        exit 2
      fi
      out="''${2:-img/qr.svg}"
      mkdir -p "$(dirname "$out")"
      qrencode -t SVG -m 2 --foreground=0f1419 --background=ffffff -o "$out" "$1"
      echo "wrote $out"
    '';
  };

  # Shell-entry banner.
  deck-help = pkgs.writeShellApplication {
    name = "deck-help";
    runtimeInputs = [ pkgs.coreutils ];
    text = ''
      cat <<'HELP'

      xtcp2 presentation shell
      ========================
      Author:
        deck-dev [PORT]               Serve the working tree; edit, then refresh
        deck-qr URL [img/qr.svg]      Generate a QR code SVG

      Build (this repo is SHA-256 git, so flake refs are `path:.`):
        nix build path:.              Static site in ./result (open index.html)
        nix build path:.#pdf          result/slides.pdf
        deck-serve [PORT]             Serve the built site
        deck-pdf [FILE]               Copy the built PDF to ./slides.pdf
        deck-contact-sheet [FILE]     All slides on one PNG for layout review

      Check:
        nix flake check path:.        nixfmt, statix, deadnix, asset refs, PDF render
        nix fmt path:.                Format every *.nix

      Presenting: S speaker view · F fullscreen · Esc overview · ↓ backup slides

      HELP
    '';
  };
}
