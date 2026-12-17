# nix/checks/default.nix
#
# Every `nix flake check` target. Each is its own attribute so a failure
# names the check that broke.
#
{
  pkgs,
  src,
  versions,
  site,
  pdf,
}:

{
  nix-fmt = import ./nix-fmt.nix {
    inherit pkgs versions;
    inherit src;
  };
  statix = import ./statix.nix {
    inherit pkgs versions;
    inherit src;
  };
  deadnix = import ./deadnix.nix {
    inherit pkgs versions;
    inherit src;
  };
  asset-refs = import ./asset-refs.nix { inherit pkgs versions site; };
  pdf-render = import ./pdf-render.nix { inherit pkgs versions pdf; };
}
