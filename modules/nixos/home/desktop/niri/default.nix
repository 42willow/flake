{
  pkgs,
  osConfig,
  config,
  ...
}: {
  imports = [
    ./binds.nix
    ./window-rules.nix
  ];

  wayland.windowManager.niri = {
    portalPackage = pkgs.xdg-desktop-portal-gnome;

    settings = {
      prefer-no-csd = {};

      cursor = {
        xcursor-theme = config.stylix.cursor.name;
        xcursor-size = config.stylix.cursor.size;
      };

      overview.backdrop-color = "#1e2030";

      # Repeated top-level KDL nodes (multiple `output` blocks + `spawn-at-startup`)
      _children = [
        {
          output = {
            _args = ["DP-1"];
            position._props = {
              x = 0;
              y = 0;
            };
          };
        }
        {
          output = {
            _args = ["DP-2"];
            position._props = {
              x = 0;
              y = 0;
            };
          };
        }
        {
          output = {
            _args = ["eDP-1"];
            scale = 1;
            position._props = {
              x = 1024;
              y = 0;
            };
          };
        }
        {
          output = {
            _args = ["HDMI-A-1"];
            position._props = {
              x = 0;
              y = 0;
            };
            transform = "90";
          };
        }
        {spawn-at-startup = ["qs"];}
      ];

      input = {
        keyboard.xkb = {
          inherit (osConfig.services.xserver.xkb) layout variant options;
        };
        touchpad = {
          accel-speed = 0.4;
        };
        focus-follows-mouse._props = {
          max-scroll-amount = "0%";
        };
      };

      screenshot-path = "${config.xdg.userDirs.pictures}/screenshots/screenshot-%Y-%m-%d_%H:%M:%S.png";

      layout = {
        gaps = 5;
        center-focused-column = "never";

        preset-column-widths._children = [
          {proportion = 1.0 / 3.0;}
          {proportion = 1.0 / 2.0;}
          {proportion = 2.0 / 3.0;}
        ];
        default-column-width.proportion = 0.5;

        border = {
          width = 2;
          active-color = "#f5bde6";
          inactive-color = "#24273a";
        };
        focus-ring.off = {};
        insert-hint.color = "#f5bde680";
        background-color = "#1e2030";
      };
    };
  };
}
