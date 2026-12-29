{
  lib,
  self,
  pkgs,
  config,
  ...
}: let
  inherit (self.lib) mkSecret mkServiceOption;
  inherit (lib) mkIf types mkOption;

  cfg = config.nest.services.paperless;
in {
  options.nest.services.paperless =
    mkServiceOption "paperless" {
      port = 3008;
      tailnet = true;
    }
    // {
      dataDir = mkOption {
        type = types.path;
        default = "/var/lib/paperless";
        description = "Directory to store the Paperless data.";
      };
      consumptionDir = mkOption {
        type = types.path;
        default = "${config.nest.services.webdav.dataDir}/scan-inbox";
        description = "Directory from which new documents are imported.";
      };
    };

  config = mkIf cfg.enable {
    services.restic.backups.remotebackup.paths = [
      cfg.dataDir
      cfg.consumptionDir
    ];

    users.users.willow.extraGroups = ["paperless"];
    systemd.tmpfiles.rules = [
      "d ${cfg.consumptionDir} 2775 paperless paperless -"
    ];

    sops = {
      secrets = {
        paperlessPassword = mkSecret {
          file = "paperless";
          owner = "paperless";
          group = "paperless";
          key = "password";
        };
        paperlessOauthGoogleClientId = mkSecret {
          file = "paperless";
          owner = "paperless";
          group = "paperless";
          key = "oauth/google/client-id";
        };
        paperlessOauthGoogleClientSecret = mkSecret {
          file = "paperless";
          owner = "paperless";
          group = "paperless";
          key = "oauth/google/client-secret";
        };
        paperlessOauthOutlookClientId = mkSecret {
          file = "paperless";
          owner = "paperless";
          group = "paperless";
          key = "oauth/outlook/client-id";
        };
        # expires 28/12/2028
        paperlessOauthOutlookClientSecret = mkSecret {
          file = "paperless";
          owner = "paperless";
          group = "paperless";
          key = "oauth/outlook/client-secret";
        };
      };
      templates.paperlessEnv = {
        content = with config.sops.placeholder; ''
          PAPERLESS_GMAIL_OAUTH_CLIENT_ID=${paperlessOauthGoogleClientId}
          PAPERLESS_GMAIL_OAUTH_CLIENT_SECRET=${paperlessOauthGoogleClientSecret}
          PAPERLESS_OUTLOOK_OAUTH_CLIENT_ID=${paperlessOauthOutlookClientId}
          PAPERLESS_OUTLOOK_OAUTH_CLIENT_SECRET=${paperlessOauthOutlookClientSecret}
        '';
        owner = "paperless";
        group = "paperless";
        mode = "0400";
      };
    };

    services.paperless = {
      enable = true;
      package = pkgs.unstable.paperless-ngx;
      inherit (cfg) port dataDir consumptionDir;
      address = cfg.host;
      user = "paperless";
      group = "paperless";
      domain = "paperless.${config.nest.services.tailscale.tailnetName}.ts.net";
      configureTika = true;
      settings.PAPERLESS_ADMIN_USER = "willow";
      passwordFile = config.sops.secrets.paperlessPassword.path;
      environmentFile = config.sops.templates.paperlessEnv.path;
    };
  };
}
