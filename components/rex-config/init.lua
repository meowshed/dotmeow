-- MIT License
--
-- Copyright (c) 2025 Andrew Vasilyev <me@retran.me>
--
-- @file: components/rex-config/init.lua
-- @brief: Rex key bindings (macOS): Rex's defaults, with h/j/k/l beside arrows.
--
-- Rex reads this file from ~/.config/rex/init.lua; `rex config reload` applies
-- it. Font, theme, padding and the Option key are app settings, kept by
-- Rex.app itself, so they aren't here.
--
-- Every binding holds cmd. A terminal never sends cmd to its program, so none
-- of these keys can shadow one that fish or nvim reads, such as ctrl+l, ctrl+k
-- or alt+left.

local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"

local DIRECTIONS = { h = "left", j = "down", k = "up", l = "right" }

-- ============================================================================
-- PANES
-- ============================================================================
-- Rex binds the arrows to these: focus alt+cmd, split shift+cmd, move
-- alt+shift+cmd. The h/j/k/l keys do the same. Resize has no default, so it
-- gets ctrl+cmd on both.
for key, direction in pairs(DIRECTIONS) do
  rex.bind("alt+cmd+" .. key, "pane.focus", { direction = direction })
  rex.bind("shift+cmd+" .. key, "pane.split", { direction = direction })
  rex.bind("alt+shift+cmd+" .. key, "pane.move", { direction = direction })
  rex.bind("ctrl+cmd+" .. key, "pane.resize", { direction = direction })
  rex.bind("ctrl+cmd+" .. direction, "pane.resize", { direction = direction })
end

-- ============================================================================
-- LAZYGIT
-- ============================================================================
-- The working directory the block's terminal last reported, or nil.
-- Rex reports it as a file:// URL with the host name in it.
local function block_cwd(block_id)
  local r = rex.block.call(TERMINAL, "pwd", { block_id = block_id })
  if r == nil or r.pwd == nil then
    return nil
  end
  local path = r.pwd:match("^file://[^/]*(/.*)$")
  if path == nil then
    return nil
  end
  return (path:gsub("%%(%x%x)", function(h)
    return string.char(tonumber(h, 16))
  end))
end

rex.action({
  name = "lazygit_float",
  title = "Open lazygit in a Floating Pane",
  category = "Pane",
  keywords = "git lazygit float popup",
  run = function(ctx)
    local _, err = rex.session.new_layer({
      bounds = { 0.05, 0.05, 0.9, 0.9 },
      focus = true,
      layout = rex.layout.block({
        flavor = SHELL,
        options = { command = { "lazygit" }, cwd = block_cwd(ctx.block_id) },
      }),
    })
    if err ~= nil then
      error(err, 0)
    end
  end,
})

rex.bind("alt+cmd+g", "lazygit_float")
