{
  lib,
  self,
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
    sops.secrets.paperlessPassword = mkSecret {
      file = "paperless";
      key = "password";
      owner = "paperless";
      group = "paperless";
    };

    services.paperless = {
      enable = true;
      inherit (cfg) port dataDir consumptionDir;
      address = cfg.host;
      user = "paperless";
      group = "paperless";
      domain = "paperless.${config.nest.services.tailscale.tailnetName}.ts.net";
      settings.PAPERLESS_ADMIN_USER = "willow";
      passwordFile = config.sops.secrets.paperlessPassword.path;
    };
  };
}
