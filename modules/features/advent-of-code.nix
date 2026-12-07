{
  category = "Programming languages";
  name = "advent-of-code";

  homeManager = {
    config,
    pkgs-unstable,
    ...
  }: {
    home.packages = with pkgs-unstable; [
      aoc-cli
    ];

    sops.templates."adventofcode.session" = {
      content = "${config.sops.placeholder.aoc_session}";
      path = "${config.home.homeDirectory}/.adventofcode.session";
    };
  };
}
