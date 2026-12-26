{
  lib,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkServiceOption;
  inherit (lib) mkIf types mkOption;

  cfg = config.nest.services.beszel-agent;
  inherit (cfg) dataDir;
in {
  options.nest.services.beszel-agent =
    mkServiceOption "beszel agent" {
      host = "127.0.0.1";
      port = 45876;
    }
    // {
      dataDir = mkOption {
        type = types.path;
        default = "/var/lib/beszel-agent";
        description = "Persistent data directory for Beszel (agent).";
      };
      keyFile = mkOption {
        type = types.path;
        description = "Public SSH key(s) to use for authentication. Provided in hub.";
      };
      tokenFile = mkOption {
        type = types.path;
        description = "WebSocket registration token. Provided in hub.";
      };
    };
  config = mkIf cfg.enable {
    services.restic.backups.remotebackup.paths = [dataDir];

    users = {
      users.beszel-agent = {
        isSystemUser = true;
        group = "beszel-agent";
        extraGroups = ["podman"];
      };
      groups.beszel-agent = {};
    };

    systemd.services.beszel-agent.serviceConfig = {
      DynamicUser = lib.mkForce false;
      User = "beszel-agent";
      Group = "beszel-agent";
    };

    services.beszel.agent = {
      enable = true;
      openFirewall = false;
      inherit (cfg) dataDir;
      smartmon.enable = true;

      # https://www.beszel.dev/guide/environment-variables#agent
      environment = {
        HUB_URL = "https://beszel.${config.nest.services.tailscale.tailnetName}.ts.net";
        LISTEN = "${cfg.host}:${toString cfg.port}";
        KEY_FILE = cfg.keyFile;
        TOKEN_FILE = cfg.tokenFile;
        DOCKER_HOST = "unix:///run/podman/podman.sock";
      };
    };
  };
}
