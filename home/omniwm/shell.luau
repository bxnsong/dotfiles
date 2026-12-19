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
        height = BAR_HEIGHT,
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
