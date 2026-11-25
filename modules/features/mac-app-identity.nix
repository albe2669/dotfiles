{inputs, ...}: {
  category = "System software";
  name = "mac-app-identity";

  homeManager = _: {
    imports = [inputs.nix-mac-app-identity.homeManagerModules.default];
  };
}
