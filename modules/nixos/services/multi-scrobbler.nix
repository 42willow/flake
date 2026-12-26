{
  lib,
  self,
  config,
  ...
}: let
  inherit (self.lib) mkSecret mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.multi-scrobbler;
  stateDir = "/var/lib/multi-scrobbler";
in {
  options.nest.services.multi-scrobbler = mkServiceOption "multi-scrobbler" {
    port = 9078;
    tailnet = true;
  };

  config = mkIf cfg.enable {
    users.groups.scrobbler = {gid = 3000;};
    users.users.scrobbler = {
      group = "scrobbler";
      uid = 3000;
      isSystemUser = true;
    };

    sops = {
      secrets = {
        multi-scrobbler_listenbrainz-endpoint_token = mkSecret {
          file = "multi-scrobbler";
          key = "listenbrainz-endpoint/token";
        };
        multi-scrobbler_listenbrainz_username = mkSecret {
          file = "multi-scrobbler";
          key = "listenbrainz/username";
        };
        multi-scrobbler_listenbrainz_token = mkSecret {
          file = "multi-scrobbler";
          key = "listenbrainz/token";
        };
        multi-scrobbler_gonic_user = mkSecret {
          file = "multi-scrobbler";
          key = "gonic/user";
        };
        multi-scrobbler_gonic_password = mkSecret {
          file = "multi-scrobbler";
          key = "gonic/password";
        };
        multi-scrobbler_lastfm_api-key = mkSecret {
          file = "multi-scrobbler";
          key = "lastfm/api-key";
        };
        multi-scrobbler_lastfm_secret = mkSecret {
          file = "multi-scrobbler";
          key = "lastfm/secret";
        };
        # multi-scrobbler_lastfm_session = mkSecret {
        #   file = "multi-scrobbler";
        #   key = "lastfm/session";
        # };
        multi-scrobbler_tealfm_identifier = mkSecret {
          file = "multi-scrobbler";
          key = "tealfm/identifier";
        };
        multi-scrobbler_tealfm_app-password = mkSecret {
          file = "multi-scrobbler";
          key = "tealfm/app-password";
        };
        # multi-scrobbler_discord_token = mkSecret {
        #   file = "multi-scrobbler";
        #   key = "discord/token";
        # };
        # multi-scrobbler_discord_application-id = mkSecret {
        #   file = "multi-scrobbler";
        #   key = "discord/application-id";
        # };
      };

      templates."multi-scrobbler.env" = {
        restartUnits = ["${config.virtualisation.oci-containers.backend}-multi-scrobbler.service"];
        content = ''
          TZ=Australia/Melbourne
          CONFIG_DIR=/config
          AUTH_MODE=disabled
          NODE_OPTIONS=--dns-result-order=ipv4first --no-network-family-autoselection
        '';
      };

      templates."multi-scrobbler.json" = {
        restartUnits = ["${config.virtualisation.oci-containers.backend}-multi-scrobbler.service"];
        owner = config.users.users.scrobbler.name;
        group = config.users.groups.scrobbler.name;
        mode = "0440";
        content = with config.sops.placeholder;
          builtins.toJSON {
            baseUrl = "https://multi-scrobbler.raccoon-gourami.ts.net";
            disableWeb = false;
            debugMode = false;
            sources = [
              {
                type = "endpointlz";
                id = "source-musicassistant";
                name = "LZ for Music Assistant";
                data = {
                  token = "${multi-scrobbler_listenbrainz-endpoint_token}";
                };
                enable = false;
              }
              {
                type = "subsonic";
                id = "source-gonic";
                name = "Gonic Server";
                data = let
                  user = "${multi-scrobbler_gonic_user}";
                in {
                  url = "https://gonic.raccoon-gourami.ts.net";
                  inherit user;
                  password = "${multi-scrobbler_gonic_password}";
                  usersAllow = [user];
                  detectStaleNowPlayingFromMinutesAgo = true;
                };
                enable = false;
              }
              {
                type = "lastfm";
                id = "source-lastfm";
                name = "Last.fm Source";
                data = {
                  apiKey = "${multi-scrobbler_lastfm_api-key}";
                  secret = "${multi-scrobbler_lastfm_secret}";
                };
                configureAs = "source";
                enable = true;
              }
            ];
            clients = [
              {
                type = "tealfm";
                id = "client-tealfm";
                name = "Teal.fm Client";
                data = {
                  identifier = "${multi-scrobbler_tealfm_identifier}";
                  appPassword = "${multi-scrobbler_tealfm_app-password}";
                };
                configureAs = "client";
                enable = true;
              }
              # {
              #   type = "discord";
              #   id = "client-discord";
              #   name = "Discord";
              #   data = {
              #     token = "${multi-scrobbler_discord_token}";
              #     applicationId = "${multi-scrobbler_discord_application-id}";
              #   };
              #   enable = true;
              # }
              {
                type = "lastfm";
                id = "client-lastfm";
                name = "Last.fm Client";
                data = {
                  apiKey = "${multi-scrobbler_lastfm_api-key}";
                  secret = "${multi-scrobbler_lastfm_secret}";
                };
                configureAs = "client";
                enable = false;
              }
              {
                type = "listenbrainz";
                id = "client-listenbrainz";
                name = "Listenbrainz Client";
                data = {
                  username = "${multi-scrobbler_listenbrainz_username}";
                  token = "${multi-scrobbler_listenbrainz_token}";
                  url = "https://api.listenbrainz.org";
                };
                configureAs = "client";
                enable = true;
              }
            ];
          };
      };
    };

    systemd.services."${config.virtualisation.oci-containers.backend}-multi-scrobbler".unitConfig = {
      StartLimitIntervalSec = "5m";
      StartLimitBurst = 5;
    };

    virtualisation.oci-containers.containers.multi-scrobbler = {
      image = "ghcr.io/foxxmd/multi-scrobbler:latest";
      labels."io.containers.autoupdate" = "registry";
      autoStart = true;
      user = "${toString config.users.users.scrobbler.uid}:${toString config.users.groups.scrobbler.gid}";
      ports = ["${cfg.host}:${toString cfg.port}:9078"];
      volumes = [
        "${stateDir}:/config"
        "${config.sops.templates."multi-scrobbler.json".path}:/config/config.json:ro"
      ];
      environmentFiles = [
        config.sops.templates."multi-scrobbler.env".path
      ];
      extraOptions = [
        ''--health-cmd=["/nodejs/bin/node", "-e", "fetch('http://localhost:9078/health').then(r => process.exit(r.ok ? 0 : 1)).catch(() => process.exit(1))"]''
        "--health-interval=30s"
        "--health-timeout=5s"
        "--health-retries=3"
      ];
    };

    systemd.tmpfiles.rules = [
      "d ${stateDir} 0750 ${toString config.users.users.scrobbler.uid} ${toString config.users.groups.scrobbler.gid} -"
    ];
  };
}
