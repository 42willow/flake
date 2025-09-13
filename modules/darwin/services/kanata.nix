{
  config,
  self,
  lib,
  ...
}: let
  inherit (self.lib) mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.kanata;
in {
  options.nest.services.kanata = mkServiceOption "kanata" {};

  config = mkIf cfg.enable {
    services.kanata = {
      enable = true;
    };
  };
}
