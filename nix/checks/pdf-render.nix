# nix/checks/pdf-render.nix
#
# The deck renders headlessly, every slide becomes a page, and the bundled
# fonts are the ones actually used (pdffonts lists embedded fonts — a
# DejaVu-only PDF means @font-face broke and the venue would see fallbacks).
#
{
  pkgs,
  versions,
  pdf,
}:

pkgs.runCommand "deck-pdf-render" { nativeBuildInputs = [ versions.poppler-utils ]; } ''
  pages=$(pdfinfo ${pdf}/slides.pdf | sed -n 's/^Pages: *//p')
  echo "pages: $pages"
  if [ "$pages" -lt 20 ]; then
    echo "pdf-render: only $pages pages — slides failed to render" >&2
    exit 1
  fi
  # Unique font names, without the per-page subset prefix (ABCDEF+Name).
  fonts=$(pdffonts ${pdf}/slides.pdf | awk 'NR > 2 { sub(/^[A-Z]+\+/, "", $1); print $1 }' | sort -u)
  echo "fonts: $fonts"
  for f in Inter JetBrainsMono; do
    if ! grep -q "$f" <<<"$fonts"; then
      echo "pdf-render: font $f not embedded — check @font-face in css/" >&2
      exit 1
    fi
  done
  echo "pdf-render: $pages pages, bundled fonts embedded" > $out
''
