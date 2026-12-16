{
  lib,
  pkgs,
  config,
  ...
}: let
  wpctl = lib.getExe' pkgs.wireplumber "wpctl";
in {
  wayland.windowManager.niri.settings.binds =
    {
      # ==== Actions ====
      "Mod+Shift+Slash".show-hotkey-overlay = {};
      "Mod+B".power-off-monitors = {};

      "Mod+C".close-window = {};
      "Mod+Escape".toggle-overview = {};

      "Mod+Shift+Q".quit = {};

      "Print".screenshot = {};
      "Mod+Print".screenshot-screen = {};
      "Alt+Print".screenshot-window = {};

      # ==== Spawn ====
      "Mod+F".spawn._args = ["firefox"];
      # "Mod+L".spawn._args = [(lib.getExe config.programs.hyprlock.package)];
      "Mod+P".spawn._args = [(lib.getExe pkgs.kooha)];
      "Mod+Q".spawn._args = [(lib.getExe config.programs.alacritty.package)];
      "Mod+W".spawn._args = [(lib.getExe pkgs.unstable.luciole)];
      "Mod+T".spawn._args = [(lib.getExe pkgs.vesktop)];
      "Mod+Space".spawn._args = [
        (lib.getExe' pkgs.tofi "tofi-drun")
        "--drun-launch=true"
        "--fuzzy-match=true"
      ];

      # ==== Windows ====
      "Mod+N".focus-column-or-monitor-left = {};
      "Mod+E".focus-window-or-workspace-down = {};
      "Mod+I".focus-window-or-workspace-up = {};
      "Mod+O".focus-column-or-monitor-right = {};
      "Mod+Shift+WheelScrollUp".focus-column-or-monitor-left = {};
      "Mod+WheelScrollDown".focus-window-or-workspace-down = {};
      "Mod+WheelScrollUp".focus-window-or-workspace-up = {};
      "Mod+Shift+WheelScrollDown".focus-column-or-monitor-right = {};

      "Alt+N".move-column-left-or-to-monitor-left = {};
      "Alt+E".move-window-down-or-to-workspace-down = {};
      "Alt+I".move-window-up-or-to-workspace-up = {};
      "Alt+O".move-column-right-or-to-monitor-right = {};
      "Alt+Shift+WheelScrollUp".move-column-left-or-to-monitor-left = {};
      "Alt+WheelScrollDown".move-window-down-or-to-workspace-down = {};
      "Alt+WheelScrollUp".move-window-up-or-to-workspace-up = {};
      "Alt+Shift+WheelScrollDown".move-column-right-or-to-monitor-right = {};

      "Mod+Shift+N".focus-monitor-left = {};
      "Mod+Shift+O".focus-monitor-right = {};
      "Mod+MouseBack".focus-monitor-left = {};
      "Mod+MouseForward".focus-monitor-right = {};

      "Alt+Shift+N".move-workspace-to-monitor-left = {};
      "Alt+Shift+E".move-workspace-down = {};
      "Alt+Shift+I".move-workspace-up = {};
      "Alt+Shift+O".move-workspace-to-monitor-right = {};
      "Alt+MouseBack".move-workspace-to-monitor-left = {};
      "Alt+MouseForward".move-workspace-to-monitor-right = {};

      "Mod+Comma".consume-window-into-column = {};
      "Mod+Period".expel-window-from-column = {};

      "Mod+R".switch-preset-column-width = {};
      "Alt+R".switch-preset-window-height = {};
      "Mod+S".maximize-column = {};
      "Alt+S".reset-window-height = {};

      # === Special Keys ====
      XF86MonBrightnessUp = {
        _props.cooldown-ms = 50;
        spawn._args = [
          "brightnessctl"
          "set"
          "+5%"
        ];
      };
      XF86MonBrightnessDown = {
        _props.cooldown-ms = 50;
        spawn._args = [
          "brightnessctl"
          "set"
          "5%-"
        ];
      };
      XF86AudioRaiseVolume = {
        _props = {
          allow-when-locked = true;
          cooldown-ms = 50;
        };
        spawn._args = [
          wpctl
          "set-volume"
          "@DEFAULT_AUDIO_SINK@"
          "0.05+"
          "-l"
          "1.0"
        ];
      };
      XF86AudioLowerVolume = {
        _props = {
          allow-when-locked = true;
          cooldown-ms = 50;
        };
        spawn._args = [
          wpctl
          "set-volume"
          "@DEFAULT_AUDIO_SINK@"
          "0.05-"
        ];
      };
      XF86AudioMute = {
        _props.allow-when-locked = true;
        spawn._args = [
          wpctl
          "set-mute"
          "@DEFAULT_AUDIO_SINK@"
          "toggle"
        ];
      };
      XF86AudioMicMute = {
        _props.allow-when-locked = true;
        spawn._args = [
          wpctl
          "set-mute"
          "@DEFAULT_AUDIO_SOURCE@"
          "toggle"
        ];
      };
      XF86AudioPlay = {
        _props.allow-when-locked = true;
        spawn._args = [
          "playerctl"
          "play-pause"
        ];
      };
      XF86AudioPause = {
        _props.allow-when-locked = true;
        spawn._args = [
          "playerctl"
          "play-pause"
        ];
      };
      XF86AudioNext = {
        _props.allow-when-locked = true;
        spawn._args = [
          "playerctl"
          "next"
        ];
      };
      XF86AudioPrev = {
        _props.allow-when-locked = true;
        spawn._args = [
          "playerctl"
          "previous"
        ];
      };
    }
    // lib.foldl' (
      attr: i:
        attr
        // {
          "Mod+${toString i}".focus-workspace._args = [i];
          "Alt+${toString i}".move-window-to-workspace._args = [i];
        }
    ) {} (lib.range 1 9);
}
