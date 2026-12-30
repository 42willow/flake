{
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      upgrade = true;
    };

    # taps = [
    #   "deskflow/tap"
    #   "felixkratz/formulae"
    #   "jackielii/tap"
    #   "koekeishiya/formulae"
    # ];

    taps = [
      "jurplel/tap"
      {
        name = "omlahore/tap";
        trusted = true;
      }
      # {
      #   name = "jurplel/tap";
      #   trusted = true;
      # }
    ];

    brews = [
      "omlahore/tap/removemacai"
      # "gh"
      # "just"
      # "libqalculate"
      # "ncmpcpp"
      # "spicetify-cli"
      # "yazi"
    ];

    casks = [
      "jurplel/tap/instant-space-switcher"

      "font-atkinson-hyperlegible"
      "font-maple-mono-nf"
      "ghostty"
      "helium-browser"
      "heroic"
      "iina"
      "karabiner-elements"
      "keepassxc"
      "keka"
      "libreoffice"
      "linearmouse"
      "middleclick"
      "obsidian"
      "protonvpn"
      "steam"
      "tailscale-app"
      "tidal"
      "vesktop"
      "yaak"
      # "affinity"
      # "altserver"
      # "anki"
      # "calibre"
      # "deskflow"
      # "font-pacifico"
      # "hot"
      # "inkscape"
      # "karabiner-elements"
      # "krita"
      # "microsoft-excel"
      # "microsoft-word"
      # "monitorcontrol"
      # "notunes"
      # "openscad@snapshot"
      # "orcaslicer"
      # "osu"
      # "prismlauncher"
      # "spotify"
      # "thunderbird"
      # "utm"
    ];
  };
}
