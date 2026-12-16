{
  pkgs,
  lib,
  inputs,
  ...
}: {
  nix.nixPath = ["nixpkgs=${inputs.nixpkgs}"];

  time.timeZone = "Australia/Sydney";

  i18n.defaultLocale = "en_AU.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_AU.UTF-8";
    LC_IDENTIFICATION = "en_AU.UTF-8";
    LC_MEASUREMENT = "en_AU.UTF-8";
    LC_MONETARY = "en_AU.UTF-8";
    LC_NAME = "en_AU.UTF-8";
    LC_NUMERIC = "en_AU.UTF-8";
    LC_PAPER = "en_AU.UTF-8";
    LC_TELEPHONE = "en_AU.UTF-8";
    LC_TIME = "en_AU.UTF-8";
  };

  environment = {
    systemPackages = with pkgs; [
      vim
      wget
      curl
      git
    ];
  };

  environment.pathsToLink = [
    "/share/applications"
    "/share/xdg-desktop-portal"
  ];

  security.polkit.enable = true;

  console.useXkbConfig = true; # Use XKB configuration for TTYs

  system.stateVersion = "24.05";
}
