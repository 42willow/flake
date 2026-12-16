{
  wayland.windowManager.niri.settings._children = [
    {
      window-rule = {
        geometry-corner-radius = 8.0;
        clip-to-geometry = true;
      };
    }
    {
      window-rule = {
        # screencasted windows
        match._props.is-window-cast-target = true;
        border = {
          active-color = "#ed8796";
        };
      };
    }
  ];
}
