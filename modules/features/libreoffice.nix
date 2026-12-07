{
  category = "Software";
  name = "libreoffice";

  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      libreoffice-qt
    ];
  };
}
