# nix/checks/asset-refs.nix
#
# Every local reference in the built site resolves: src/href attributes in
# index.html and url(...) in the stylesheets. A missing file here would be a
# blank slide or a fallback font at the venue, where there may be no network
# to hide it. External http(s) references fail the check too — the deck must
# work offline.
#
{
  pkgs,
  versions,
  site,
}:

pkgs.runCommand "deck-asset-refs" { nativeBuildInputs = [ versions.python3 ]; } ''
  python3 -I ${./asset_refs.py} ${site}
  echo "asset-refs: all local references resolve" > $out
''
