{config, ...}: let
  inherit (config.nest) user;
in {
  imports = [
    ./homebrew.nix
    ./nix
    ./programs.nix
    ./secrets.nix
    ./services

    ../shared
    ../home
  ];

  users.users.${user.name}.home = user.home;

  system = {
    stateVersion = 7;

    primaryUser = user.name;

    startup.chime = false;

    # https://macos-defaults.com
    # to find setting:
    # 1. `defaults.read > before.txt`
    # 2. change setting
    # 3. `defaults.read > after.txt`
    # 4. `diff before.txt after.txt`
    defaults = {
      finder = {
        AppleShowAllExtensions = true; # show all file extensions
        FXDefaultSearchScope = "SCcf"; # search current folder by default
        FXEnableExtensionChangeWarning = false; # disable file extension changing warning
        FXPreferredViewStyle = "Nlsv"; # list view
        FXRemoveOldTrashItems = true; # empty bin after 30 days
        QuitMenuItem = true; # allow cmd+q
        ShowPathbar = true; # show breadcrumbs
        ShowStatusBar = true; # bottom status bar
      };

      screencapture = {
        location = "/Users/${config.system.primaryUser}/media/screen_capture";
        show-thumbnail = true;
      };
      CustomUserPreferences = {
        "com.apple.screencapture" = {
          "target-screenshot" = "clipboard";
          "target-screenrecording" = "file";
        };
      };
      screensaver.askForPassword = true;

      # Desktop & Dock
      dock = {
        # > Dock > Size
        tilesize = 40;
        # > Dock > Minimised window animation
        mineffect = "scale";
        # > Dock > Minimise windows into application icon
        minimize-to-application = true;
        # > Dock > Automatically hide and show the Dock
        autohide = true;
        # > Dock > Animate opening applications
        launchanim = false;

        # > Mission Control > Group windows by application
        expose-group-apps = true;

        # > Mission Control > Hot Corners...
        wvous-bl-corner = 5; # Start Screen Saver
        wvous-br-corner = 10; # Put Display to Sleep
        wvous-tl-corner = 2; # Mission Control
        wvous-tr-corner = 2; # Mission Control

        # Pinned Apps
        persistent-apps = [
          {app = "/Applications/Helium.app";}
          {app = "/Applications/vesktop.app";}
          {app = "/Applications/KeePassXC.app";}
          {app = "/Applications/TIDAL.app";}
          {app = "/System/Applications/Reminders.app";}
          {app = "/Applications/Ghostty.app";}
        ];
        show-recents = false;

        # Remove Downloads (and any other pinned folders/files) from the right side of the Dock
        persistent-others = [];
      };
      NSGlobalDomain = {
        # Disable window opening/closing zoom animations
        NSAutomaticWindowAnimationsEnabled = false;
        # Speed up sheet/dialog resize animations (default: 0.2)
        NSWindowResizeTime = 0.001;
      };

      # Appearance
      NSGlobalDomain = {
        AppleInterfaceStyle = "Dark";
        AppleIconAppearanceTheme = "RegularDark";
      };
      CustomUserPreferences.NSGlobalDomain."Apple Global Domain" = {
        AppleAccentColor = 5; # Purple
      };

      # Trackpad
      trackpad = {
        # > Click
        FirstClickThreshold = 0; # Light
        SecondClickThreshold = 0; # Light
        # > Tap to click
        Clicking = true;
      };
      # > Tracking speed
      NSGlobalDomain."com.apple.trackpad.scaling" = 2.0;

      # Accessibility > Zoom
      # > Use scroll gesture with modifier keys to zoom > On
      universalaccess.closeViewScrollWheelToggle = true;
      # > Modifier key for scroll gesture > ⌘
      CustomUserPreferences = {
        "com.apple.universalaccess" = {
          HIDScrollZoomModifierMask = 1048576;
          closeViewScrollWheelModifiersInt = 1048576;
        };
      };

      # Misc.
      # Force 24 hour time system-wide
      NSGlobalDomain.AppleICUForce24HourTime = true;
    };
  };

  # reload user defaults and apply hardware/UI settings live
  system.activationScripts.postActivation.text = ''
    sudo -u ${config.system.primaryUser} /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
  '';

  # touchID for sudo authentication
  security.pam.services.sudo_local.touchIdAuth = true;

  programs.zsh.enable = true;
}
