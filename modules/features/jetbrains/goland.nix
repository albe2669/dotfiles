{
  pkgs-unstable,
  inputs,
  config,
  ...
}: let
  lib = import ./lib.nix {
    inherit pkgs-unstable inputs;
    isDarwin = config.opts.variables.isDarwin;
  };
  ide = lib.createIde "goland" [];
  # Goland's patched derivation is adhoc-signed, so TCC binds its grants to a
  # cdhash that changes every rebuild. stabilizeApp re-signs it under a
  # stable identifier.
  goland =
    if config ? lib.appIdentity.stabilizeApp
    then config.lib.appIdentity.stabilizeApp ide
    else ide;
in {
  home.packages = [
    goland
  ];
}
