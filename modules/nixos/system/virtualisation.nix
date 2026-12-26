{
  virtualisation = {
    podman = {
      dockerCompat = true;
      # clean up old untagged images weekly
      autoPrune = {
        enable = true;
        dates = "weekly";
        flags = ["--all"];
      };
    };
    oci-containers.backend = "podman";
  };

  # auto update containers
  systemd.timers.podman-auto-update = {
    wantedBy = ["timers.target"];
    timerConfig = {
      OnCalendar = "daily";
      Persistent = true;
    };
  };
}
