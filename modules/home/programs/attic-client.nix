{
  self,
  config,
  pkgs,
  inputs,
  ...
}: let
  inherit (self.lib) mkSecret;
  # inherit (pkgs.stdenv.hostPlatform) isLinux;
in {
  imports = ["${inputs.home-manager-unstable}/modules/programs/attic-client.nix"];

  sops = {
    secrets.attic-client-token = mkSecret {
      file = "attic";
      key = "client-token";
      mode = "0440";
    };
  };

  programs.attic-client = {
    package = pkgs.unstable.attic-client;
    # watchStore = isLinux lib.singleton "cache";
    settings = {
      default-server = "earthy";
      servers.earthy = {
        endpoint = "https://attic.raccoon-gourami.ts.net";
        token-file = config.sops.secrets.attic-client-token.path;
      };
    };
  };
}
