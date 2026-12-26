{
  lib,
  pkgs,
  config,
  osConfig,
  ...
}: let
  inherit (lib) mkIf;
  inherit (osConfig) nest;
  inherit (osConfig.nest.user) flakeDir;
in {
  config = mkIf (!nest.profiles.headless.enable) {
    xdg.configFile = lib.mkIf config.programs.helix.enable {
      ".prettierrc.json".text = builtins.toJSON (import ./prettier.nix {inherit pkgs;});
      ".dprint.jsonc".text = builtins.toJSON (import ./dprint.nix {inherit pkgs;});
      "moxide/settings.toml".source = ./moxide.toml;
      # "biome/biome.json".text = builtins.toJSON {
      #   "$schema" = "https://biomejs.dev";
      #   html.experimentalFullSupportEnabled = true;
      #   linter = {
      #     enabled = true;
      #     rules = {
      #       recommended = true;
      #       correctness.useSortedClasses = "warn";
      #     };
      #   };
      #   formatter.enabled = true;
      # };
    };

    programs.helix.languages = let
      prettier = lang: {
        command = lib.getExe pkgs.prettier;
        args = [
          "--parser"
          lang
        ];
      };
      # biome = {
      #   command = lib.getExe pkgs.unstable.biome;
      #   args = [
      #     "format"
      #     "--stdin-file-path"
      #     "%{buffer_name}"
      #   ];
      # };
      oxfmt = {
        command = lib.getExe pkgs.unstable.oxfmt;
        args = [
          "--stdin-filepath"
          "%{buffer_name}"
        ];
      };
      dprint = {
        command = lib.getExe pkgs.dprint;
        args = [
          "fmt"
          "--stdin"
          "%{buffer_name}"
          "--config"
          "${config.xdg.configHome}/.dprint.jsonc"
        ];
      };
    in {
      language-server = {
        oxlint = {
          command = lib.getExe pkgs.unstable.oxlint;
          args = ["--lsp"];
        };
        # biome = {
        #   command = lib.getExe pkgs.unstable.biome;
        #   args = ["lsp-proxy"];
        # };
        emmet-lsp = {
          command = lib.getExe pkgs.emmet-language-server;
          args = ["--stdio"];
        };
        svelte-lsp = {
          command = lib.getExe pkgs.svelte-language-server;
          args = ["--stdio"];
        };
        vue-lsp = {
          command = lib.getExe pkgs.vue-language-server;
          args = ["--stdio"];
        };
        tailwindcss-lsp = {
          command = lib.getExe pkgs.tailwindcss-language-server;
          args = ["--stdio"];
        };
        astro-lsp = {
          command = lib.getExe pkgs.astro-language-server;
          args = ["--stdio"];
        };
        typescript-lsp = {
          command = lib.getExe pkgs.typescript-language-server;
          args = ["--stdio"];
        };
        json-lsp = {
          command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-json-language-server";
          args = ["--stdio"];
        };
        css-lsp = {
          command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-css-language-server";
          args = ["--stdio"];
        };
        html-lsp = {
          command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-html-language-server";
          args = ["--stdio"];
        };
        markdown-lsp = {
          command = lib.getExe' pkgs.vscode-langservers-extracted "vscode-markdown-language-server";
          args = ["--stdio"];
        };
        tinymist = {
          command = lib.getExe pkgs.tinymist;
          config = {
            # exportPdf = "onType";
            # outputPath = "$root/target/$dir/$name";
            formatterMode = "typstyle";
            # formatterPrintWidth = 80;
          };
        };
        openscad-lsp = {
          command = lib.getExe pkgs.unstable.openscad-lsp;
          args = ["--stdio"];
        };
        gopls.command = lib.getExe pkgs.gopls;
        discord-rpc-lsp.command = lib.getExe pkgs.discord-rpc-lsp;
        # nil.command = lib.getExe pkgs.nil;
        nixd = {
          command = lib.getExe pkgs.nixd;
          config.nixd = {
            nixpkgs.expr = ''import (builtins.getFlake "${flakeDir}").inputs.nixpkgs { }'';
            options = {
              nixos.expr = ''(builtins.getFlake "${flakeDir}").nixosConfigurations.earthy.options'';
              home-manager.expr = ''(builtins.getFlake "${flakeDir}").nixosConfigurations.earthy.options.home-manager.users.type.getSubOptions [ ]'';
            };
          };
        };
        markdown-oxide.command = lib.getExe pkgs.markdown-oxide;
        rust-analyzer.command = lib.getExe pkgs.rust-analyzer;
        zls.command = lib.getExe pkgs.unstable.zls;
        hls.command = lib.getExe' pkgs.haskell-language-server "haskell-language-server-wrapper";
      };
      language = map (lang:
        lang
        // {
          auto-format =
            if (builtins.hasAttr "auto-format" lang) && (lang.auto-format == false)
            then false
            else true;
          language-servers = ["discord-rpc-lsp"] ++ (lang.language-servers or []);
        }) [
        {
          name = "nix";
          language-servers = ["nixd"];
          formatter.command = lib.getExe pkgs.unstable.alejandra;
        }
        {
          name = "rust";
          language-servers = ["rust-analyzer"];
          formatter.command = lib.getExe pkgs.rustfmt;
        }
        {
          name = "html";
          language-servers = ["emmet-lsp" "html-lsp"];
          formatter = prettier "html";
        }
        {
          name = "svelte";
          language-servers = ["svelte-lsp" "oxlint"];
          formatter = oxfmt;
        }
        {
          name = "astro";
          language-servers = [
            "astro-lsp"
            "tailwindcss-lsp"
            "emmet-lsp"
            "oxlint"
          ];
          formatter = {
            command = "bunx";
            args = ["prettier" "--stdin-filepath" "%{buffer_name}"];
          };
        }
        {
          name = "markdown";
          language-servers = ["markdown-oxide" "markdown-lsp"];
          formatter = dprint;
          soft-wrap.enable = true;
        }
        {
          name = "typescript";
          language-servers = ["typescript-lsp" "oxlint"];
          formatter = oxfmt;
        }
        {
          name = "javascript";
          language-servers = ["javascript-lsp" "oxlint"];
          formatter = oxfmt;
        }
        {
          name = "css";
          language-servers = ["css-lsp"];
          formatter = prettier "css";
        }
        {
          name = "typst";
          language-servers = ["tinymist"];
          soft-wrap.enable = true;
        }
        {
          name = "openscad";
          language-servers = ["openscad-lsp"];
        }
        {
          name = "json";
          language-servers = ["json-lsp"];
          formatter = dprint;
        }
        {
          name = "toml";
          formatter = dprint;
        }
        {
          name = "yaml";
          formatter = {
            command = lib.getExe pkgs.yamlfmt;
            args = [
              "--in"
              "%{buffer_name}"
            ];
          };
        }
        {
          name = "zig";
          language-servers = ["zls"];
        }
        {
          name = "haskell";
          language-servers = ["hls"];
        }
        {
          name = "vue";
          language-servers = ["vue-lsp"];
        }
        {
          name = "go";
          language-servers = ["gopls"];
          formatter.command = lib.getExe' pkgs.go "gofmt";
        }
        # {
        #   name = "kdl";
        #   formatter = {
        #     command = lib.getExe pkgs.kdlfmt;
        #     args = [
        #       "format"
        #       "--stdin"
        #       "%{buffer_name}"
        #     ];
        #   };
        # }
      ];
    };
  };
}
