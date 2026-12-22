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
  options.nest.services.samba = mkServiceOption "samba" {};
  # already accessible on default port over tailnet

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

          "vfs objects" = "catia fruit streams_xattr";
          "fruit:aapl" = "yes";
          "fruit:model" = "MacBookPro";
          "fruit:metadata" = "stream";
          "fruit:posix_rename" = "yes";
          "fruit:veto_appledouble" = "no";
          "fruit:wipe_intentionally_left_blank_rfork" = "yes";
          "fruit:delete_empty_adfiles" = "yes";

          # Keep macOS Finder metadata files out of your shared WebDAV tree
          "veto files" = "/._*/.DS_Store/";
          "delete veto files" = "yes";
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

        "storage" = {
          "comment" = "Homelab Storage";
          "path" = "/srv/storage";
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
