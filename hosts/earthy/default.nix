{
  self,
  pkgs,
  lib,
  config,
  ...
}: let
  inherit (self.lib) mkSecret;
  inherit (config.sops) secrets templates;
  inherit (config.nest) user;
in {
  imports = [
    ./hardware-configuration.nix
    ./users.nix
    "${self}/modules/nixos"
  ];

  nest = {
    hostName = "earthy";
    profiles = {
      graphical.enable = true;
      dev.enable = true;
    };
    hardware = {
      printing.enable = true;
      sound.enable = true;
    };
    services = {
      actual.enable = true;
      attic.enable = false;
      beszel-hub.enable = true;
      beszel-agent = {
        enable = true;
        keyFile = secrets.beszel_agent_earthy_key.path;
        tokenFile = secrets.beszel_agent_earthy_token.path;
      };
      bookorbit.enable = true;
      calibre-server.enable = false;
      dispatcharr.enable = false;
      docuseal.enable = true;
      freshrss.enable = true;
      gatus.enable = true;
      gonic.enable = true;
      immich.enable = true;
      jellyfin.enable = false;
      koito.enable = false;
      mpdscribble.enable = false;
      multi-scrobbler.enable = true;
      music-assistant.enable = true;
      paperless.enable = true;
      radicale.enable = true;
      restic.enable = true;
      samba.enable = true;
      silverbullet.enable = false;
      tailscale.enable = true;
      uhf-server.enable = false;
      webdav.enable = true;
    };
  };

  programs = {
    dconf.enable = true; # no config
    niri.enable = true; # needed alongside home manager option
    steam.enable = true; # no config
    zsh.enable = true; # no config
  };

  environment.systemPackages = with pkgs; [
    cifs-utils # samba
    gparted
    sops
    networkmanagerapplet
  ];

  virtualisation.podman.enable = true;

  users.users.${user.name}.linger = true;

  sops = {
    secrets = {
      healthchecks-earthy-ping-key = mkSecret {
        file = "healthchecks";
        key = "earthy/ping-key";
        mode = "0444"; # world readable
      };
      samba-nas-username = mkSecret {
        file = "samba-nas";
        key = "username";
      };
      samba-nas-password = mkSecret {
        file = "samba-nas";
        key = "password";
      };
      beszel_agent_earthy_key = mkSecret {
        file = "beszel";
        key = "agent/earthy/key";
        owner = "beszel-agent";
        group = "beszel-agent";
      };
      beszel_agent_earthy_token = mkSecret {
        file = "beszel";
        key = "agent/earthy/token";
        owner = "beszel-agent";
        group = "beszel-agent";
      };
    };
    templates.samba-nas-env.content = with config.sops.placeholder; ''
      username=${samba-nas-username}
      password=${samba-nas-password}
    '';
  };

  # samba
  fileSystems."/mnt/nas" = {
    device = "//192.168.1.30/thinkpad_backup";
    fsType = "cifs";
    options = [
      "x-systemd.automount"
      "noauto"
      "x-systemd.idle-timeout=60"
      "x-systemd.device-timeout=5s"
      "x-systemd.mount-timeout=5s"
      "x-systemd.requires=network-online.target"
      "credentials=${templates.samba-nas-env.path}"
    ];
  };

  services = {
    displayManager.ly.enable = true;
    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "yes";
      };
    };
    gnome.gnome-keyring.enable = true;
    gvfs.enable = true;
    udisks2.enable = true;

    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
      settings.publish = {
        disable-publishing = false;
        publish-domain = true; # broadcast mdns
        publish-addresses = true; # broadcast mdns
      };
    };

    tlp = {
      enable = true;
      settings = {
        START_CHARGE_THRESH_BAT0 = 40;
        STOP_CHARGE_THRESH_BAT0 = 50;
        CPU_ENERGY_PERF_POLICY_ON_AC = "balance_power";
        CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
        PLATFORM_PROFILE_ON_AC = "balanced";
        PLATFORM_PROFILE_ON_BAT = "balanced";
        RUNTIME_PM_ON_AC = "auto"; # enable runtime power management
        RUNTIME_PM_ON_BAT = "auto";
        WIFI_PWR_ON_AC = "off"; # disable wifi power save
        WIFI_PWR_ON_BAT = "off";
        CPU_SCALING_MAX_FREQ_ON_AC = 1600000;
        CPU_SCALING_MAX_FREQ_ON_BAT = 1600000;
      };
    };

    fwupd.enable = true;
  };

  # required for ZFS
  networking.hostId = "c49b1e3e";

  systemd = {
    # healthchecks.io deadman's switch
    timers.earthy-heartbeat = {
      description = "trigger earthy heartbeat service once hourly";
      timerConfig = {
        OnBootSec = "2min";
        OnCalendar = "hourly";
        Persistent = true;
      };
      wantedBy = ["timers.target"];
    };

    services.earthy-heartbeat = {
      description = "ping healthchecks.io deadman's switch";
      wants = ["network-online.target"];
      after = ["network-online.target"];
      unitConfig.ConditionPathExists = secrets.healthchecks-earthy-ping-key.path;
      script = ''
        key="$(${lib.getExe' pkgs.coreutils "cat"} ${secrets.healthchecks-earthy-ping-key.path})"
        url="https://hc-ping.com/''${key}/earthy-heartbeat"
        ${pkgs.curl}/bin/curl \
          --fail \
          --silent \
          --show-error \
          --max-time 10 \
          --retry 5 \
          --output /dev/null \
          "$url"
      '';
      serviceConfig = {
        Type = "oneshot";
        DynamicUser = true;
      };
    };

    targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };
  };

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
}
