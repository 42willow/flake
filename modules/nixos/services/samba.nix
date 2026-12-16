{
  lib,
  self,
  config,
  pkgs,
  ...
}: let
  inherit (self.lib) mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.samba;
in {
  options.nest.services.samba = mkServiceOption "samba" {
    port = 445; # default
    tailnet = true;
  };

  config = mkIf cfg.enable {
    services.samba = {
      enable = true;
      package = pkgs.samba4Full; # mDNS and LDAP capability
      openFirewall = false;

      settings = {
        global = {
          "workgroup" = "WORKGROUP";
          "server string" = "earthy fileserver";
          "netbios name" = "earthy";
          "security" = "user";

          "mdns name" = "mdns"; # local system's lowercase hostname over mDNS

          # macos finder view
          "vfs objects" = "fruit streams_xattr";
          "fruit:aapl" = "yes";
          "fruit:model" = "MacBookPro";
          "fruit:metadata" = "stream";
          "fruit:posix_rename" = "yes";
          "fruit:veto_appledouble" = "no";
        };

        "homes" = {
          "comment" = "Home Directories";
          "browseable" = "no";
          "read only" = "no";
          "guest ok" = "no";
          "valid users" = "%S";
          "create mask" = "0600";
          "directory mask" = "0700";
        };

        "shared-ntfs" = {
          "comment" = "Shared NTFS";
          "path" = "/mnt/shared";
          "browseable" = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "valid users" = "willow";
          "force user" = "willow";
        };
      };
    };
    services.avahi.settings.publish.disable-user-service-publishing = lib.mkDefault false;
  };
}
