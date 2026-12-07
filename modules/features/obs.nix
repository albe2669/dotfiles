{
  category = "Software";
  name = "obs";

  homeManager = {pkgs-unstable, ...}: {
    home.packages = with pkgs-unstable; [
      obs-studio
    ];
  };
}
