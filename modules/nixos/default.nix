{
  self,
  pkgs,
  config,
  ...
}: let
  inherit (config.nest) user;

  keys = [
    "${self}/keys/anemone.pub"
    "${self}/keys/earthy.pub"
    "${self}/keys/willow.pub"
  ];
in {
  imports = [
    ./secrets.nix

    ./desktop
    ./environment
    ./home
    ./nix
    ./services
    ./system
    ./themes

    ../shared
    ../home
  ];

  users.users.${user.name} = {
    inherit (user) home;
    isNormalUser = true;
    extraGroups = ["networkmanager" "wheel" "dialout"];
    shell = pkgs.zsh;
    initialHashedPassword = "";
    openssh.authorizedKeys.keyFiles = keys;
    linger = true;
  };
  users.users.root.openssh.authorizedKeys.keyFiles = keys;
}
