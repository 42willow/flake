{
  config,
  self,
  lib,
  pkgs,
  ...
}: let
  inherit (pkgs.stdenv.hostPlatform) isDarwin;
  inherit (self.lib) mkServiceOption;
  inherit (lib) mkIf mkMerge singleton;

  cfg = config.nest.services.kanata;
in {
  options.nest.services.kanata = mkServiceOption "kanata" {};

  config = mkIf cfg.enable (mkMerge [
    (mkIf isDarwin {
      homebrew.brews = singleton "kanata";
      homebrew.casks = singleton "karabiner-elements";

      launchd.daemons = {
        karabiner-vhid = {
          serviceConfig = {
            ProgramArguments = [
              "/Library/Application Support/org.pqrs/Karabiner-DriverKit-VirtualHIDDevice/Applications/Karabiner-VirtualHIDDevice-Daemon.app/Contents/MacOS/Karabiner-VirtualHIDDevice-Daemon"
            ];
            KeepAlive = true;
            RunAtLoad = true;
          };
        };
        kanata = {
          serviceConfig = {
            ProgramArguments = [
              # "${lib.getExe pkgs.kanata}"
              "/opt/homebrew/bin/kanata"
              "-c"
              "${./macbook-internal.kbd}"
            ];
            # KeepAlive = true;
            RunAtLoad = true;
            ProcessType = "Interactive";
            StandardOutPath = "/var/log/kanata.out";
            StandardErrorPath = "/var/log/kanata.err";
          };
        };
      };
    })

    # (mkIf isLinux {
    #   services.kanata = {
    #     enable = true;
    #   };
    # })
  ]);
}
