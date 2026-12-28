{
  lib,
  pkgs,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkSecret mkServiceOption;
  inherit (lib) mkIf mkOption types;

  cfg = config.nest.services.webdav;
in {
  options.nest.services.webdav =
    mkServiceOption "webdav" {
      port = 3004;
      tailnet = true;
    }
    // {
      dataDir = mkOption {
        type = types.path;
        default = "/srv/storage";
        description = "Directory to serve over WebDAV.";
      };
    };

  config = mkIf cfg.enable {
    sops = {
      secrets = {
        webdav-username = mkSecret {
          file = "webdav";
          key = "username";
        };
        webdav-password = mkSecret {
          file = "webdav";
          key = "password";
        };
      };
      templates.webdav-env.content = with config.sops.placeholder; ''
        RCLONE_USER=${webdav-username}
        RCLONE_PASS=${webdav-password}
      '';
    };

    systemd.services.webdav = {
      description = "Rclone WebDAV Server";
      after = ["network-online.target"];
      wants = ["network-online.target"];
      wantedBy = ["multi-user.target"];

      serviceConfig = {
        User = "willow";
        Group = "users";
        ProtectHome = true;
        EnvironmentFile = config.sops.templates.webdav-env.path;
        ExecStart = ''
          ${lib.getExe pkgs.unstable.rclone} serve webdav ${cfg.dataDir} \
            --addr ${cfg.host}:${toString cfg.port} \
            --config /dev/null
        '';
        Restart = "on-failure";
        RestartSec = "5s";
      };
    };

    systemd.tmpfiles.rules = [
      "d ${cfg.dataDir} 0755 willow users -"
    ];
  };
}
