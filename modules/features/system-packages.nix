{
  category = "System software";
  name = "system-packages";

  nixos = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      neovim
      wget
      curl
      git
    ];

    environment.variables.EDITOR = "nvim";
  };

  darwin = {pkgs, ...}: {
    environment.systemPackages = with pkgs; [
      neovim
      wget
      curl
      git
    ];

    environment.variables.EDITOR = "nvim";
  };
}
