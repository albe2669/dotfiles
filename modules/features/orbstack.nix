{
  category = "Software";
  name = "orbstack";

  darwin = _: {
    homebrew = {
      casks = [
        "orbstack"
      ];
    };
  };

  homeManager = {
    config,
    lib,
    ...
  }: {
    shell.envVars = lib.mkIf config.opts.variables.isDarwin {
      DOCKER_HOST = "unix://${config.home.homeDirectory}/.orbstack/run/docker.sock";
    };
  };
}
