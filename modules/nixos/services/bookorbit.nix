{
  lib,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkServiceOption mkSecret;
  inherit (lib) mkIf;

  cfg = config.nest.services.bookorbit;
  inherit (cfg) dataDir;
in {
  options.nest.services.bookorbit =
    mkServiceOption "bookorbit" {
      port = 3006;
      tailnet = true;
    }
    // {
      dataDir = lib.mkOption {
        type = lib.types.path;
        default = "/var/lib/bookorbit";
        description = "Directory where BookOrbit stores its state and database.";
      };
    };

  config = mkIf cfg.enable {
    services.restic.backups.remotebackup.paths = [dataDir];

    systemd.tmpfiles.rules = [
      "d ${toString dataDir} 0750 bookorbit bookorbit -"
      "d /srv/ebooks 0775 bookorbit bookorbit -"
    ];

    sops = {
      secrets.bookorbit_jwt-secret = mkSecret {
        file = "bookorbit";
        key = "jwt-secret";
      };
      secrets.bookorbit_setup-bootstrap-token = mkSecret {
        file = "bookorbit";
        key = "setup-bootstrap-token";
      };
      templates.bookorbit-env = {
        owner = "bookorbit";
        group = "bookorbit";
        mode = "0400";
        content = ''
          JWT_SECRET=${config.sops.placeholder.bookorbit_jwt-secret}
          SETUP_BOOTSTRAP_TOKEN=${config.sops.placeholder.bookorbit_setup-bootstrap-token}
        '';
      };
    };

    services.bookorbit = {
      enable = true;
      user = "bookorbit";
      group = "bookorbit";
      openFirewall = false;
      createDatabaseLocally = true;

      # https://github.com/bookorbit/bookorbit/blob/main/server/.env.example
      environment = {
        HOST = cfg.host;
        PORT = cfg.port;
        APP_DATA_PATH = dataDir;
        APP_URL = "https://bookorbit.${cfg.host}.${config.nest.services.tailscale.tailnetName}.ts.net";
      };
      environmentFile = config.sops.templates.bookorbit-env.path;
    };
  };
}
