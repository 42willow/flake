{
  lib,
  self,
  config,
  pkgs,
  ...
}: let
  inherit (self.lib) mkSecret mkServiceOption;
  inherit (lib) mkIf;

  cfg = config.nest.services.attic;
in {
  options.nest.services.attic = mkServiceOption "attic" {
    port = 2009;
    tailnet = true;
  };

  config = mkIf cfg.enable {
    sops = {
      secrets.attic-server-token = mkSecret {
        file = "attic";
        key = "server-token";
        mode = "0440";
      };
      templates.attic-env.content = ''
        ATTIC_SERVER_TOKEN_HS256_SECRET_BASE64=${config.sops.placeholder.attic-server-token}
      '';
    };

    services.atticd = {
      enable = true;

      package = pkgs.unstable.attic-server;
      environmentFile = config.sops.templates.attic-env.path;

      # https://github.com/zhaofengli/attic/blob/main/server/src/config-template.toml
      settings = {
        listen = "${cfg.host}:${toString cfg.port}";
        storage = {
          type = "local";
          path = "/var/lib/atticd/storage";
        };
        jwt = {};

        # Data chunking
        #
        # Warning: If you change any of the values here, it will be
        # difficult to reuse existing chunks for newly-uploaded NARs
        # since the cutpoints will be different. As a result, the
        # deduplication ratio will suffer for a while after the change.
        chunking = {
          # The minimum NAR size to trigger chunking
          #
          # If 0, chunking is disabled entirely for newly-uploaded NARs.
          # If 1, all NARs are chunked.
          nar-size-threshold = 64 * 1024; # 64 KiB

          # The preferred minimum size of a chunk, in bytes
          min-size = 16 * 1024; # 16 KiB

          # The preferred average size of a chunk, in bytes
          avg-size = 64 * 1024; # 64 KiB

          # The preferred maximum size of a chunk, in bytes
          max-size = 256 * 1024; # 256 KiB
        };
      };
    };

    /*
    generate a client JWT token using the following command

    atticd-atticadm make-token \
      --sub "willow" \
      --validity "10y" \
      --pull "cache" \
      --push "cache" \
      --create-cache "cache" \
      --configure-cache "cache"
    */
  };
}
