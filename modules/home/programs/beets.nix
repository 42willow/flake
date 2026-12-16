let
  musicDir = "/srv/music";
in {
  programs.beets = {
    mpdIntegration = {
      enableUpdate = true;
      enableStats = true;
    };

    settings = {
      plugins = [
        "musicbrainz"
        "fetchart"
        "thumbnails"
        "mbsync"
        "edit"
        "inline"
      ];
      directory = "${musicDir}";
      library = "${musicDir}/music_library.db";
      import = {
        copy = true;
        write = true;
        autotag = true;
      };

      # plugin: inline
      item_fields = {
        multidisc = "1 if disctotal > 1 else 0";
      };

      # aunique and sunique are important but shouldn't really ever be used
      paths = let
        album = "[$year] $album ($format)%aunique{}/%if{$multidisc,disc $disc/}$track - $title";
      in {
        default = "artists/$albumartist/albums/${album}";
        singleton = "artists/$artist/singles/$title%sunique{}";
        comp = "compilations/${album}";
      };

      fetchart = {
        auto = true;
        sources = [
          "filesystem"
          "amazon"
          "itunes"
          "coverart"
          "albumart"
        ];
      };
    };
  };
}
