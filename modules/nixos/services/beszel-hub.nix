{
  lib,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.beszel-hub;
  inherit (cfg) dataDir;
in {
  options.nest.services.beszel-hub =
    mkServiceOption "beszel" {
      port = 3007;
      tailnet = true;
    }
    // {
      dataDir = lib.mkOption {
        type = lib.types.path;
        default = "/var/lib/beszel-hub";
        description = "Persistent data directory for Beszel (hub).";
      };
    };

  config = mkIf cfg.enable {
    services.restic.backups.remotebackup.paths = [dataDir];

    services.beszel.hub = {
      enable = true;
      inherit (cfg) host port dataDir;

      # https://www.beszel.dev/guide/environment-variables#hub
      environment = {
        APP_URL = "https://beszel.${config.nest.services.tailscale.tailnetName}.ts.net";
      };
    };
  };
}
