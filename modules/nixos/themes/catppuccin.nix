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
      flavor = "macchiato";
      accent = "pink";
      cache.enable = true;

      tty.enable = true;
      fcitx5.enable = config.i18n.inputMethod.enable;
      sddm.enable = config.services.displayManager.sddm.enable;
    };
  };
}
