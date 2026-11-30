{
  lib,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkSecret mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.webdav;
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
        USERNAME=${webdav-username}
        PASSWORD=${webdav-password}
      '';
    };

    services.webdav = {
      enable = true;
      environmentFile = config.sops.templates.webdav-env.path;
      settings = {
        inherit (cfg) port;
        address = cfg.host;
        directory = "/srv/public";
        permissions = "CRUD"; # create, read, update, delete
        users = [
          {
            username = "{env}USERNAME";
            password = "{env}PASSWORD";
          }
        ];
      };
    };

    users.users.willow.extraGroups = ["webdav"];

    systemd.tmpfiles.rules = [
      "d /srv/public 2775 webdav webdav -"
      "Z /srv/public ~2775 webdav webdav -"
      "A /srv/public - - - - d:g:webdav:rw-"
    ];
  };
}
