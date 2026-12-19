{ pkgs, inputs, ... }:
let
  barHeight = 32;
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
  home.packages =
    with pkgs;
    [
      btop
      discord
      jq
      (pnpm.override { nodejs-slim = nodejs-slim_26; })
      raycast
    ]
    ++ [
      inputs.codex-cli-nix.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];

  programs.omniwm.enable = true;

  xdg.configFile."omniwm/shell/fonts".source = "${barAssets}/fonts";
  xdg.configFile."omniwm/shell/widgets" = {
    source = "${barAssets}/widgets";
    recursive = true;
  };

  # The pinned Home Manager module still writes TOML. OmniWM 0.9 uses Luau.
  xdg.configFile."omniwm/settings.luau".text = ''
    local workspaces, hotkeys = {}, {}
    for i = 1, 9 do
      -- The built-in workspaces explicitly select Niri, overriding the default.
      workspaces[i] = {
        id = "62B192FA-240E-4BE4-A770-A09BFB1F659" .. i,
        name = tostring(i),
        layoutType = "default",
        monitorAssignment = { type = (i == 6 or i == 7) and "secondary" or "main" },
      }
      local index = tostring(i - 1)
      table.insert(hotkeys, { id = "switchWorkspace." .. index, binding = "Option+" .. i })
      table.insert(hotkeys, { id = "moveToWorkspace." .. index, binding = "Option+Shift+" .. i })
    end

    return {
      general = { defaultLayoutType = "dwindle", updateChecksEnabled = false },
      workspaces = workspaces,
      hotkeys = hotkeys,
      -- JankyBorders draws the square focus outline.
      borders = { enabled = false },
      workspaceBar = { enabled = true },
      gaps = {
        size = 16,
        -- OmniWM measures the top gap from the physical display edge.
        outer = { left = 16, right = 16, bottom = 16, top = ${toString barHeight} + 16 },
        fullscreenUsesOuterGaps = true,
      },
    }
  '';

  xdg.configFile."omniwm/shell/shell.luau".text = ''
    return {
      profile = "default",
      profiles = {
        default = {
          theme = "catppuccin",
          leading = { "workspaces", "active-window" },
          center = { "clock" },
          trailing = { "system-stats", "battery-details" },
          workspaceBar = {
            fullWidth = true,
            height = ${toString barHeight},
            solidBlackBackground = true,
            showItemBackgrounds = false,
            showAccentHighlights = false,
            hideEmptyWorkspaces = true,
            deduplicateAppIcons = true,
            -- The top gap already includes the bar on every display.
            reserveLayoutSpace = false,
            systemStatsButton = true,
            -- Let the native menu bar take clicks when revealed.
            windowLevel = "floating",
          },
          widgets = {
            workspaces = { indicator = "minimal", compact = true },
            ["active-window"] = { display = "text_only", maxWidth = 200 },
            ["battery-details"] = { percent = "beside" },
          },
        },
      },
    }
  '';

  xdg.configFile."omniwm/init.luau".text = ''
    local bind, cmd = omniwm.keymap.set, omniwm.cmd

    for i, key in ipairs({ "Q", "W", "E", "R", "T" }) do
      bind("Option+" .. key, cmd.switchWorkspace(i))
    end
    bind("Option+Tab", cmd.switchWorkspace("back-and-forth"))

    -- OmniWM moves workspaces by direction. Cycle through displays in screen order.
    bind("Option+Shift+Tab", function(ctx)
      local displays = ctx.monitors or {}
      if #displays < 2 or not ctx.workspace then return end
      for i, display in ipairs(displays) do
        if display.current then
          local from, to = display.frame, displays[i % #displays + 1].frame
          if not from or not to then return end
          local dx = to.x + to.width / 2 - from.x - from.width / 2
          local dy = to.y + to.height / 2 - from.y - from.height / 2
          local direction = math.abs(dx) >= math.abs(dy) and (dx > 0 and "right" or "left")
            or (dy > 0 and "up" or "down")
          omniwm.dispatch("workspace", "move-to-monitor", ctx.workspace, direction, { force = true })
          return
        end
      end
    end, { reads = { "monitors", "frames" } })

    bind("Option+Slash", cmd.toggleSplit())
    bind("Option+Comma", cmd.toggleWorkspaceLayout())
    bind("Option+Shift+Space", cmd.toggleFocusedWindowFloating())
    local function resize(ctx, operation, span)
      local action = ctx.layout == "niri" and cmd.setContainerPrimarySpan(span) or cmd.resizeFocused(operation)
      omniwm.dispatch(action)
    end
    bind("Option+Shift+Minus", function(ctx) resize(ctx, "shrink", "-5%") end)
    bind("Option+Shift+Equal", function(ctx) resize(ctx, "grow", "+5%") end)

    bind("Option+Shift+Semicolon", omniwm.keymap.mode("service", { oneShot = true }))
    bind("R", cmd.balanceSizes(), { mode = "service" })
    bind("F", cmd.toggleFocusedWindowFloating(), { mode = "service" })
    for key, direction in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
      bind("Option+" .. key, cmd.focus(direction))
      -- In Dwindle, moveColumn moves the tile and move joins or leaves a group.
      bind("Option+Shift+" .. key, cmd.moveColumn(direction))
      bind(key, cmd.move(direction), { mode = "service" })
    end
  '';
}
