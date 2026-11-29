{
  programs.helix.settings = {
    editor = {
      mouse = true;
      line-number = "relative";
      jump-label-alphabet = "neioarstdh";
    };

    keys = {
      normal = {
        n = "move_char_left";
        i = "move_visual_line_up";
        e = "move_visual_line_down";
        o = "move_char_right";
        N = "goto_line_start";
        O = "goto_line_end";
        k = "insert_mode";

        h = "move_next_word_end";
        H = "move_next_long_word_end";

        K = [
          "goto_line_start"
          "insert_mode"
        ];

        I = "keep_selections";

        j = "search_next";
        J = "search_prev";
        E = "join_selections";

        l = "open_below";
        L = "open_above";

        z = {
          e = "scroll_down";
        };

        space = {
          o = ":lsp-workspace-command tinymist.startDefaultPreview";
          w = {
            # Window Mode
            n = "jump_view_left";
            i = "jump_view_up";
            e = "jump_view_down";
            o = "jump_view_right";

            N = "swap_view_left";
            I = "swap_view_up";
            E = "swap_view_down";
            O = "swap_view_right";

            h = "hsplit";
          };
        };

        g = {
          n = "goto_line_start";
          e = "move_line_down";
          i = "move_line_up";
          o = "goto_line_end";
        };
      };
      select = {
        n = "extend_char_left";
        i = "extend_visual_line_up";
        e = "extend_visual_line_down";
        o = "extend_char_right";
        N = "goto_line_start";
        O = "goto_line_end";

        j = "extend_search_next";
        J = "extend_search_prev";
        E = "join_selections";

        A-x = "extend_to_line_bounds";
        X = "extend_line_above";
        x = "extend_line_below";

        k = "insert_mode";
        I = "keep_selections";

        h = "move_next_word_end"; # This was taken from the e key
        H = "move_next_long_word_end"; # This was taken from the e key

        g = {
          n = "goto_line_start";
          e = "extend_line_down";
          i = "extend_line_up";
          o = "goto_line_end";
        };
      };
    };
  };
}
