{
  programs = {
    ghostty = {
      enable = true;
      themes.luna = {
        palette = [
          "0=#000000"
          "1=#e08585"
          "2=#6fbe80"
          "3=#c2916a"
          "4=#75a1c7"
          "5=#c4a8d6"
          "6=#75a1c7"
          "7=#c7c7c7"
          "8=#888888"
          "9=#e08585"
          "10=#6fbe80"
          "11=#d9a35a"
          "12=#8c9cb8"
          "13=#c4a8d6"
          "14=#75a1c7"
          "15=#ffffff"
          "16=#a8a8a8"
          "17=#c2916a"
          "18=#1c1c1c"
          "19=#404040"
          "20=#888888"
          "21=#c7c7c7"
        ];
        background = "060606";
        foreground = "e4e4e8";
        cursor-color = "e4e4e8";
        selection-background = "404040";
        selection-foreground = "e4e4e8";
      };
      settings = {
        font-size = 12;
        window-padding-x = 16;
        window-padding-y = 6;
        bold-is-bright = true;
        theme = "luna";
        macos-titlebar-style = "hidden";
        macos-option-as-alt = true;
        clipboard-read = "ask";
        clipboard-write = "allow";
        copy-on-select = "clipboard";
      };
    };

    zellij = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        default_mode = "locked";
        theme = "luna";
        themes.luna = {
          fg = "#e4e4e8";
          bg = "#060606";
          black = "#000000";
          red = "#ae4949";
          green = "#6fbe80";
          yellow = "#d9a35a";
          blue = "#75a1c7";
          magenta = "#c4a8d6";
          cyan = "#75a1c7";
          white = "#c7c7c7";
          orange = "#c2916a";
        };
      };
    };
  };
}
