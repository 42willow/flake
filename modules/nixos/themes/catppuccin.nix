{
  inputs,
  config,
  lib,
  ...
}: let
  inherit (lib) mkIf;
  inherit (config) nest;
in {
  imports = [inputs.catppuccin.nixosModules.catppuccin];

  config = mkIf nest.profiles.graphical.enable {
    catppuccin = {
      enable = true;
      autoEnable = false;
      cache.enable = true;

      flavor = "macchiato";
      accent = "pink";

      tty.enable = true;
      fcitx5.enable = config.i18n.inputMethod.enable;
      sddm.enable = config.services.displayManager.sddm.enable;
    };
  };
}
