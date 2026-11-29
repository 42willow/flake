{
  self,
  modulesPath,
  inputs,
  pkgs,
  ...
}: {
  imports = [
    ./hardware.nix
    ./klipper
    ./mainsail.nix
    ./moonraker.nix
    ./users.nix
    inputs.nixos-hardware.nixosModules.raspberry-pi-3
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/installer/sd-card/sd-image-aarch64.nix")
    "${self}/modules/nixos"
  ];

  disabledModules = ["profiles/base.nix"];

  nest = {
    hostName = "anemone";
    profiles.headless.enable = true;
  };

  programs.zsh.enable = true; # no config

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;
      PermitRootLogin = "yes";
    };
  };

  networking.firewall = {
    allowedTCPPortRanges = [
      {
        from = 51000;
        to = 51999;
      }
    ]; # vsftpd
    connectionTrackingModules = ["ftp"];
  };

  services.vsftpd = {
    enable = true;
    writeEnable = true;
    localUsers = true;
  };

  documentation.enable = false;
  xdg = {
    icons.enable = false;
    mime.enable = false;
    sounds.enable = false;
  };
  i18n = {
    defaultLocale = "en_AU.UTF-8";
    supportedLocales = [
      "en_AU.UTF-8/UTF-8"
      "en_US.UTF-8/UTF-8"
      "C.UTF-8/UTF-8"
    ];
  };
  environment.systemPackages = [pkgs.ghostty.terminfo];
}
