# xtcp2-presentation

Conference talk (~25–30 min): a TCP refresher followed by an introduction to
[xtcp2](https://github.com/randomizedcoder/xtcp2) — continuous, namespace-aware
TCP socket telemetry for Linux.

Everything is driven by Nix: the only thing you need installed is
[Nix](https://nixos.org/download) with flakes enabled. reveal.js, fonts, the web
server, Chromium and decktape are all pinned in the flake.

## Quick start

```sh
nix run path:.#dev          # serve the working tree on http://localhost:8000
```

> **Why `path:.`?** This repository uses git's SHA-256 object format, which
> Nix's libgit2 cannot open yet, so plain `nix run .#dev` fails with
> `unknown object format 'sha256'`. `path:.` reads the directory directly
> (untracked files included).

## Targets

| Command | What it does |
|---|---|
| `nix develop path:.` | Shell with every tool and the `deck-*` helpers; prints `deck-help` |
| `nix run path:.#dev [-- PORT]` | Serve the working tree; edit `index.html`/`css/`, then refresh |
| `nix run path:.#serve [-- PORT]` | Serve the built, self-contained site |
| `nix build path:.` | Static site in `./result` — open `result/index.html` directly, works offline |
| `nix build path:.#pdf` | `result/slides.pdf`, one 16:9 page per slide |
| `nix run path:.#pdf [-- FILE]` | Copy the built PDF to `./slides.pdf` |
| `nix run path:.#contact-sheet [-- FILE]` | Every slide on one PNG, for layout review |
| `nix run path:.#qr -- URL [img/qr.svg]` | Generate a QR code SVG for the slides |
| `nix flake check path:.` | nixfmt, statix, deadnix, asset references, PDF render + font embedding |
| `nix fmt path:.` | Format every `*.nix` |

Presenting: `S` speaker view (notes + timer), `F` fullscreen, `Esc` overview,
`↓` backup slides at the end.

## Layout

```
flake.nix                 thin orchestrator (inputs + wiring only)
index.html                the reveal.js deck; speaker notes in <aside class="notes">
css/xtcp2.css             theme
tcp-monitoring-refresher.md   source text for the TCP refresher section
nix/
  default.nix             aggregator: packages, apps, devShells, checks, formatter
  versions.nix            single source of truth for pins (reveal.js hash, tools, fonts)
  assets.nix              reveal.js + bundled fonts, laid out as the site serves them
  site.nix                index.html + css/ (+ img/) + assets → static site
  pdf.nix                 decktape + Chromium render inside the build sandbox
  scripts.nix             deck-* helpers (writeShellApplication, shellcheck'd)
  devshell.nix            `nix develop`
  checks/                 one file per `nix flake check` target
```

To bump reveal.js, edit `nix/versions.nix` (instructions inline).

## TODO

- Generate the slide 7 QR code (slides + cheat sheet) with `nix run path:.#qr -- <URL>` once the permanent URL is known. Slide 24 already links to the xtcp2 repo (`img/qr-repo.svg`).
- Optional: record a terminal demo of the quick start as a live-demo fallback.
