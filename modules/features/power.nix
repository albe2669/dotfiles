{
  category = "System software";
  name = "power";

  nixos = {
    pkgs,
    lib,
    ...
  }: {
    environment.systemPackages = with pkgs; [
      powertop
    ];

    powerManagement = {
      enable = lib.mkDefault true;
    };
  };
}
