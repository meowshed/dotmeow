-- MIT License
--
-- Copyright (c) 2025 Andrew Vasilyev <me@retran.me>
--
-- @file: components/rex-config/init.lua
-- @brief: Rex key bindings and actions (macOS), carried over from tmux-config.
--
-- Rex reads this file from ~/.config/rex/init.lua; `rex config reload` applies
-- it. Font, theme, padding and the Option key are app settings, kept by
-- Rex.app itself, so they aren't here. Ghostty's bindings for tabs, close,
-- font size, copy and paste are Rex defaults already.
--
-- The tmux prefix stays ctrl+a, so `ctrl+a>c` is tmux's `prefix c`.

local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"

-- ============================================================================
-- HELPERS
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

-- Opens a floating pane in the block's directory, running command or a shell.
local function float(ctx, command, bounds)
  local options = { cwd = block_cwd(ctx.block_id) }
  if command ~= nil then
    options.command = command
  end
  local _, err = rex.session.new_layer({
    bounds = bounds,
    focus = true,
    layout = rex.layout.block({ flavor = SHELL, options = options }),
  })
  if err ~= nil then
    error(err, 0)
  end
end

-- ============================================================================
-- PREFIX
-- ============================================================================
-- ctrl+a starts every sequence, so it no longer reaches the terminal alone.
rex.bind("ctrl+a>ctrl+a", "pane.send_key", { key = "ctrl+a" })
rex.bind("ctrl+a>r", "client.config.reload")

-- ============================================================================
-- PANES
-- ============================================================================
rex.bind("ctrl+a>h", "pane.focus", { direction = "left" })
rex.bind("ctrl+a>j", "pane.focus", { direction = "down" })
rex.bind("ctrl+a>k", "pane.focus", { direction = "up" })
rex.bind("ctrl+a>l", "pane.focus", { direction = "right" })

-- Named for where the new pane lands, as in tmux-config.
rex.bind("ctrl+a>v", "pane.split", { direction = "right" })
rex.bind("ctrl+a>shift+\\", "pane.split", { direction = "right" })
rex.bind("ctrl+a>s", "pane.split", { direction = "down" })
rex.bind("ctrl+a>-", "pane.split", { direction = "down" })

rex.bind("ctrl+a>z", "pane.zoom")
rex.bind("ctrl+a>x", "pane.close")
rex.bind("ctrl+a>[", "pane.copy_mode.enter")

-- ctrl+h/j/k/l move between panes, as vim-tmux-navigator did. In nvim, vim
-- and fzf the key goes to the program, which uses it for its own splits and
-- lists. Outside tmux, meowvim's navigator stops at nvim's edge, so leave nvim
-- with ctrl+a>h/j/k/l.
local PASS_THROUGH = { nvim = true, vim = true, view = true, fzf = true }

local function navigate(direction)
  return function(ctx)
    local p = rex.block.call(TERMINAL, "process", { block_id = ctx.block_id })
    if p ~= nil and p.foreground ~= nil and PASS_THROUGH[p.foreground.name] then
      return false
    end
    rex.session.focus_direction({ direction = direction })
    return true
  end
end

rex.bind("ctrl+h", navigate("left"))
rex.bind("ctrl+j", navigate("down"))
rex.bind("ctrl+k", navigate("up"))
rex.bind("ctrl+l", navigate("right"))

-- ============================================================================
-- RESIZE
-- ============================================================================
-- tmux repeated prefix H/J/K/L without the prefix. Rex has no repeat timer, so
-- the first press resizes and enters the resize mode, where h/j/k/l and
-- H/J/K/L keep resizing. Escape or Enter leaves it.
rex.mode("resize", { exclusive = true })
rex.bind("resize/enter", "client.mode.exit")

for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.action({
    name = "resize_" .. direction,
    title = "Resize Pane " .. direction:gsub("^%l", string.upper) .. " and Keep Resizing",
    category = "Pane",
    run = function()
      rex.client.queue("pane.resize", { direction = direction })
      rex.client.queue("client.mode.enter", { name = "resize" })
    end,
  })
  rex.bind("ctrl+a>shift+" .. key, "resize_" .. direction)
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
  rex.bind("resize/shift+" .. key, "pane.resize", { direction = direction })
end

-- ============================================================================
-- TABS
-- ============================================================================
-- A tmux window is a Rex tab.
rex.bind("ctrl+a>c", "client.tab.new")
rex.bind("ctrl+a>n", "client.tab.next")
rex.bind("ctrl+a>p", "client.tab.previous")
rex.bind("ctrl+a>shift+x", "client.tab.close")
rex.bind("ctrl+a>,", "client.tab.rename")

for i = 1, 9 do
  rex.bind("ctrl+a>" .. i, "client.tab.goto", { index = i })
end

-- ============================================================================
-- SESSIONS
-- ============================================================================
-- Rex's session picker takes the place of sesh.
rex.bind("ctrl+a>w", "session.switch")
rex.bind("ctrl+a>shift+n", "session.next")
rex.bind("ctrl+a>shift+p", "session.previous")
rex.bind("ctrl+a>shift+4", "session.rename")
rex.bind("ctrl+a>shift+q", "session.close")

-- ============================================================================
-- FINDING THINGS
-- ============================================================================
rex.bind("ctrl+a>f", "pane.go_to")
rex.bind("ctrl+a>'", "pane.go_to")
rex.bind("ctrl+a>shift+/", "client.palette.toggle")
rex.bind("ctrl+a>/", "client.palette.toggle")
rex.bind("ctrl+a>shift+;", "client.palette.toggle")

-- ============================================================================
-- FLOATING TOOLS
-- ============================================================================
rex.action({
  name = "lazygit_float",
  title = "Open lazygit in a Floating Pane",
  category = "Pane",
  keywords = "git lazygit float popup",
  run = function(ctx)
    float(ctx, { "lazygit" }, { 0.05, 0.05, 0.9, 0.9 })
  end,
})

rex.action({
  name = "scratch_float",
  title = "Open a Scratch Shell in a Floating Pane",
  category = "Pane",
  keywords = "shell scratch float popup",
  run = function(ctx)
    float(ctx, nil, { 0.1, 0.15, 0.8, 0.7 })
  end,
})

rex.bind("ctrl+a>g", "lazygit_float")
rex.bind("ctrl+a>shift+g", "scratch_float")

-- ============================================================================
-- GHOSTTY LEFTOVERS
-- ============================================================================
rex.bind("shift+insert", "pane.paste")
