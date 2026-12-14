{
  inputs,
  lib,
  osConfig,
  ...
}: let
  inherit (lib) mkIf;
  inherit (osConfig) nest;
in {
  imports = [inputs.catppuccin.homeModules.catppuccin];

  config = mkIf nest.profiles.graphical.enable {
    catppuccin = {
      enable = true;
      autoEnable = true;

      # https://github.com/catppuccin/nix/pull/477
      flavor = "macchiato";
      accent = "pink";
    };
  };
}
