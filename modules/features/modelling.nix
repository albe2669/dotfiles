{
  category = "Software";
  name = "modelling";

  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      freecad
    ];
  };
}
