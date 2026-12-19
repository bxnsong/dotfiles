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
