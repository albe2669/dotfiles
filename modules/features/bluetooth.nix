{
  category = "System software";
  name = "bluetooth";

  nixos = _: {
    hardware.bluetooth.enable = true;
    services.blueman.enable = false;
  };

  homeManager = {pkgs, ...}: {
    home.packages = with pkgs; [
      bluetuith
    ];
  };
}
