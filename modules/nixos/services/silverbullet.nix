{
  pkgs,
  lib,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.silverbullet;
in {
  options.nest.services.silverbullet = mkServiceOption "silverbullet" {
    port = 3002;
    tailnet = true;
  };

  config = mkIf cfg.enable {
    services.silverbullet = {
      enable = true;
      package = pkgs.unstable.silverbullet;
      openFirewall = false;
      spaceDir = "/var/lib/silverbullet";
      listenPort = cfg.port;
      listenAddress = cfg.host;
    };
  };
}
