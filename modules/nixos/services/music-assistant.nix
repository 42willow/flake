{
  lib,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.music-assistant;
in {
  options.nest.services.music-assistant = mkServiceOption "music" {
    port = 8095;
    tailnet = true;
  };

  config = mkIf cfg.enable {
    virtualisation.oci-containers.containers.music-assistant = {
      image = "ghcr.io/music-assistant/server:latest";
      labels."io.containers.autoupdate" = "registry";
      autoStart = true;
      volumes = [
        "/var/lib/music-assistant:/data"
      ];
      environment = {
        LOG_LEVEL = "info";
      };
      extraOptions = [
        "--network=host"
      ];
    };
  };
}
