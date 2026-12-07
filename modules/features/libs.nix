{
  category = "System software";
  name = "libs";

  nixos = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      libnotify
    ];
  };
}
