{ pkgs }:
let
  # Match luna.nvim's palette keys so Neovim can use these colours directly.
  colors = {
    bg = "#060606";
    bg_alt = "#1c1c1c";
    cursor_line.bg = "#212121";
    border = "#404040";
    fg = "#e4e4e8";
    black = "#000000";
    grey_warm = "#605958";
    comment = "#7c7c7c";
    grey = "#888888";
    grey_mid = "#989898";
    grey_light = "#a8a8a8";
    silver = "#c7c7c7";
    white = "#ffffff";

    keyword = "#e19067";
    string = "#9eb38e";
    func = "#75a1c7";
    type = "#c4a8d6";
    signal = "#c2916a";
    error = "#e08585";
    warning = "#d9a35a";
    info = "#8c9cb8";
    hint = "#b09080";
    ok = "#6fbe80";
  };
in
{
  inherit colors;

  source = pkgs.fetchFromGitHub {
    owner = "WTFox";
    repo = "luna.nvim";
    rev = "575b27d51cae6d5c07c769ed8754e51ea9ad8c85";
    hash = "sha256-HcMJnNcbVrmNfGw3/4tXVl1Q0l8ZDxJaN9ahBnJRGk4=";
  };

  ansi = {
    inherit (colors) black;
    red = colors.error;
    green = colors.ok;
    yellow = colors.signal;
    blue = colors.func;
    purple = colors.type;
    cyan = colors.func;
    white = colors.silver;
    bright-black = colors.grey;
    bright-red = colors.error;
    bright-green = colors.ok;
    bright-yellow = colors.warning;
    bright-blue = colors.info;
    bright-purple = colors.type;
    bright-cyan = colors.func;
    bright-white = colors.white;
  };

  zellijRed = "#ae4949";

  diff = {
    change = "#25274c";
    add = "#223342";
    delete = "#362433";
    text = "#38396f";
    dim = "#161d2d";
  };
}
