{
  lib,
  pkgs,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkSecret mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.webdav;
  dir = "/srv/sync";
in {
  options.nest.services.webdav = mkServiceOption "webdav" {
    port = 3004;
    tailnet = true;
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

    users = {
      users = {
        webdav = {
          isSystemUser = true;
          group = "webdav";
        };
        willow.extraGroups = ["webdav"];
      };
      groups.webdav = {};
    };

    systemd.services.webdav = {
      description = "Rclone WebDAV Server";
      after = ["network-online.target"];
      wants = ["network-online.target"];
      wantedBy = ["multi-user.target"];

      serviceConfig = {
        User = "webdav";
        Group = "webdav";
        EnvironmentFile = config.sops.templates.webdav-env.path;
        ExecStart = ''
          ${lib.getExe pkgs.unstable.rclone} serve webdav ${dir} \
            --addr ${cfg.host}:${toString cfg.port} \
            --config /dev/null \
            --umask 002
        '';
        Restart = "on-failure";
        RestartSec = "5s";
      };
    };

    systemd.tmpfiles.rules = [
      "d ${dir} 2775 webdav webdav -"
      "Z ${dir} ~2775 webdav webdav -"
      "A ${dir} - - - - d:g:webdav:rw-"
    ];
  };
}
