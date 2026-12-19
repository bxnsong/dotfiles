{ lib, luna, ... }:
let
  inherit (luna) ansi colors;
  # Ghostty expects indexed colours in ANSI order, then the extended Luna slots.
  names = [
    "black"
    "red"
    "green"
    "yellow"
    "blue"
    "purple"
    "cyan"
    "white"
  ];
  palette =
    map (name: ansi.${name}) names
    ++ map (name: ansi."bright-${name}") names
    ++ (with colors; [
      grey_light
      signal
      bg_alt
      border
      grey
      silver
    ]);
  hex = lib.removePrefix "#";
in
{
  programs = {
    ghostty = {
      enable = lib.mkDefault true;
      themes.luna = {
        palette = lib.imap0 (index: color: "${toString index}=${color}") palette;
        background = hex colors.bg;
        foreground = hex colors.fg;
        cursor-color = hex colors.fg;
        selection-background = hex colors.border;
        selection-foreground = hex colors.fg;
      };
      settings = lib.mapAttrs (_: lib.mkDefault) {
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
      enable = lib.mkDefault true;
      enableZshIntegration = lib.mkDefault true;
      settings = {
        default_mode = lib.mkDefault "locked";
        theme = lib.mkDefault "luna";
        themes.luna = {
          inherit (colors) fg bg;
          inherit (ansi)
            black
            green
            blue
            cyan
            white
            ;
          red = luna.zellijRed;
          yellow = ansi.bright-yellow;
          magenta = ansi.purple;
          orange = ansi.yellow;
        };
      };
    };
  };
}
