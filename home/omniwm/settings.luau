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
    outer = { left = 16, right = 16, bottom = 16, top = BAR_HEIGHT + 16 },
    fullscreenUsesOuterGaps = true,
  },
}
