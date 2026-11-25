{
  category = "Tools";
  name = "work";
  software = [
    "bruno"
    "bruno-cli"
    "slack"
  ];
  homeManager = {
    config,
    lib,
    pkgs,
    pkgs-unstable,
    ...
  }: let
    # Bruno is adhoc-signed, so TCC binds its grants to a cdhash that changes
    # every rebuild. stabilizeApp re-signs it under a stable identifier.
    bruno =
      if config ? lib.appIdentity.stabilizeApp
      then config.lib.appIdentity.stabilizeApp pkgs-unstable.bruno
      else pkgs-unstable.bruno;

    linear =
      if config ? lib.appIdentity.stabilizeApp
      then config.lib.appIdentity.stabilizeApp pkgs-unstable.linear
      else pkgs-unstable.linear;
  in {
    home.packages = [
      bruno
      linear
      pkgs-unstable.bruno-cli
      pkgs-unstable.slack
    ];

    programs.fish.interactiveShellInit = ''
      set -x GIT_TOKEN (${lib.getExe pkgs.gh} auth token)
      set -x GOPRIVATE "github.com/corticph/*"
    '';

    programs.git.settings = {
      credential."https://github.com".helper = "!${lib.getExe pkgs.gh} auth git-credential";
      url."https://github.com/corticph" = {
        insteadOf = [
          "https://github.com/corticph"
          "ssh://git@github.com/corticph"
        ];
      };
    };
  };
}
