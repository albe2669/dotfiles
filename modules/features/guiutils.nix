{
  category = "System software";
  name = "guiutils";

  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      networkmanagerapplet
    ];
  };
}
