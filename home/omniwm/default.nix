{
  config,
  lib,
  pkgs,
  ...
}:
let
  barHeight = 32;
  withBarHeight =
    file: builtins.replaceStrings [ "BAR_HEIGHT" ] [ (toString barHeight) ] (builtins.readFile file);

  # Override only the bar labels, keeping OmniWM's widget behavior and popovers.
  barAssets = pkgs.runCommandLocal "omniwm-geist" { } ''
    mkdir -p "$out/fonts" "$out/widgets"
    cp ${pkgs.geist-font}/share/fonts/truetype/{Geist,GeistMono}'[wght].ttf' "$out/fonts/"

    cd "$out/widgets"
    cp -R ${pkgs.omniwm}/Applications/OmniWM.app/Contents/Resources/OmniWM_OmniWM.bundle/Contents/Resources/ShellDefault/widgets/{active-window,battery-details,clock,workspaces} .
    chmod -R u+w .
    substituteInPlace active-window/init.luau \
      --replace-fail 'text = m.title,' 'text = m.title, font = "Geist",'
    substituteInPlace clock/init.luau \
      --replace-fail 'text = m.date,' 'text = m.date, font = "Geist",' \
      --replace-fail 'text = m.time,' 'text = m.time, font = "Geist Mono",'
    substituteInPlace battery-details/init.luau \
      --replace-fail 'text = state.percent,' 'text = state.percent, font = "Geist Mono",'
    substituteInPlace workspaces/init.luau \
      --replace-fail 'text = workspace.name,' 'text = workspace.name, font = "Geist Mono",'
  '';
in
{
  programs.omniwm.enable = lib.mkDefault true;

  # The pinned Home Manager module still writes TOML. OmniWM 0.9 uses Luau.
  xdg.configFile = lib.mkIf config.programs.omniwm.enable {
    "omniwm/init.luau".source = ./init.luau;
    "omniwm/settings.luau".text = withBarHeight ./settings.luau;
    "omniwm/shell/shell.luau".text = withBarHeight ./shell.luau;

    "omniwm/shell/fonts".source = "${barAssets}/fonts";
    "omniwm/shell/widgets" = {
      source = "${barAssets}/widgets";
      recursive = true;
    };
  };
}
