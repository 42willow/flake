{
  config,
  self,
  lib,
  ...
}: let
  inherit (self.lib) mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.docuseal;
in {
  options.nest.services.docuseal = mkServiceOption "docuseal" {
    port = 3000;
    tailnet = true;
  };

  config = mkIf cfg.enable {
    services.docuseal = {
      inherit (cfg) host port;
      enable = true;
    };
  };
}
