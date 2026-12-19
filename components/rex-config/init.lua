-- MIT License
--
-- Copyright (c) 2025 Andrew Vasilyev <me@retran.me>
--
-- @file: components/rex-config/init.lua
-- @brief: Rex key bindings and plugins (macOS): Rex's defaults, with h/j/k/l
--         beside the arrows.
--
-- Rex reads this file from ~/.config/rex/init.lua; `rex config reload` applies
-- it. Font, theme, padding, the Option key and Remote Control are app
-- settings, so they aren't here; rex-config's init.star sets Remote Control.
--
-- Every binding holds cmd. A terminal never sends cmd to its program, so none
-- of these keys can shadow one that fish or nvim reads, such as ctrl+l, ctrl+k
-- or alt+left.

local TERMINAL = "com.superlogical.terminal"
local SHELL = "com.superlogical.terminal.shell"

-- rex-config's init.star clones each plugin here at a pinned commit.
local PLUGINS = os.getenv("HOME") .. "/.config/rex/plugins/"

-- Loads a plugin's file and returns its module, or nil when the plugin is
-- missing or fails, so one broken plugin leaves the rest of the file working.
local function plugin(path)
  local ok, mod = pcall(dofile, PLUGINS .. path)
  if ok then
    return mod
  end
  rex.log("error", path .. ": load failed: " .. tostring(mod))
  return nil
end

-- Runs a plugin's setup and returns true when it succeeds. A failure is
-- logged rather than raised, because a raised error stops the server reading
-- the rest of this file and takes every binding below it down too.
local function setup(name, mod, options)
  if mod == nil then
    return false
  end
  local ok, err = pcall(mod.setup, options)
  if not ok then
    rex.log("error", name .. ": setup failed: " .. tostring(err))
  end
  return ok
end

-- The server can start without mise's PATH, so programs a plugin runs are
-- given by path: mise's shims, and the CLI Rex.app bundles.
local SHIMS = os.getenv("HOME") .. "/.local/share/mise/shims/"
local REX = "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"

-- The path of the binary a mise shim runs. A shim given as a layer's command
-- with no shell exits at once with status 0 instead of starting its tool, so
-- such a layer needs the binary itself. The path is read when this file loads:
-- after `mise upgrade` and `mise prune` remove it, run `rex config reload`.
-- When mise can't say, the shim is returned and the failure logged, because
-- the layer will then close as soon as it opens.
local function mise_which(tool)
  local r = rex.exec({ "/opt/homebrew/bin/mise", "which", tool }, { timeout = 5 })
  local path = r and r.ok and r.stdout:match("[^\r\n]+")
  if path == nil then
    rex.log("error", "mise which " .. tool .. " failed; a layer running it will close at once")
    return SHIMS .. tool
  end
  return path
end

local DIRECTIONS = { h = "left", j = "down", k = "up", l = "right" }

-- ============================================================================
-- RESUME
-- ============================================================================
-- After a reboot Rex reopens a program only when a rule trusts the command it
-- reported. meowvim's nvim-osc7577 reports `nvim -S <session>`; -S runs the
-- file as a script, so the rule trusts session files in its directory only.
-- Claude Code and pi report for themselves and have built-in rules, and fish
-- comes back as the shell.
local STATE = os.getenv("XDG_STATE_HOME") or (os.getenv("HOME") .. "/.local/state")
rex.set("resume.trust.nvim", {
  command = { "nvim", "-S", rex.match.under(STATE .. "/nvim/osc7577") },
  flags = { ["-S"] = { "drop", values = 1 } },
})

-- Codex, OpenCode and Antigravity CLI report nothing yet, so Rex detects them
-- in the foreground and reopens the latest conversation in the pane's
-- directory. Two panes in one directory both get that same one. Only a bare
-- `codex` or `opencode` is detected; one started with flags or arguments comes
-- back as a shell.
rex.set("resume.trust.codex_last", {
  command = { "codex" },
  run = { "codex", "resume", "--last" },
  detect = true,
})
-- OpenCode's npm package runs a native binary named opencode.exe.
rex.set("resume.trust.opencode_continue", {
  command = { "opencode.exe" },
  run = { "opencode", "--continue" },
  detect = true,
})
-- Antigravity CLI's Homebrew wrapper execs a binary named antigravity.
-- Dropping -c/--continue lets a resumed pane resume again after another reboot.
rex.set("resume.trust.agy_continue", {
  command = { "antigravity" },
  run = { "agy", "--continue" },
  flags = {
    ["-c"] = "drop",
    ["--continue"] = "drop",
  },
  detect = true,
})

-- ============================================================================
-- PANES
-- ============================================================================
-- vim-rex-navigator moves focus, moves and resizes panes, and closes them, and
-- in an nvim pane hands the key to nvim first, which acts on its own windows
-- and calls Rex at its edge. meowvim maps the same keys. Its setup unbinds
-- Rex's arrow defaults for focus and move whatever keys it gets, so the loop
-- below binds them again.
setup("vim-rex-navigator", plugin("vim-rex-navigator/rex/vim-rex-navigator.lua"), {
  focus_left = "alt+cmd+h",
  focus_down = "alt+cmd+j",
  focus_up = "alt+cmd+k",
  focus_right = "alt+cmd+l",
  move_left = "alt+shift+cmd+h",
  move_down = "alt+shift+cmd+j",
  move_up = "alt+shift+cmd+k",
  move_right = "alt+shift+cmd+l",
  resize_left = "ctrl+cmd+h",
  resize_down = "ctrl+cmd+j",
  resize_up = "ctrl+cmd+k",
  resize_right = "ctrl+cmd+l",
  close = "cmd+w",
})

-- Split has the arrows on shift+cmd by default; resize has no default.
for key, direction in pairs(DIRECTIONS) do
  rex.bind("alt+cmd+" .. direction, "pane.focus", { direction = direction })
  rex.bind("alt+shift+cmd+" .. direction, "pane.move", { direction = direction })
  rex.bind("shift+cmd+" .. key, "pane.split", { direction = direction })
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

-- ============================================================================
-- DOCKER
-- ============================================================================
-- The Rex server may start without mise's PATH, so the shim comes first.
local DOCKER = os.getenv("HOME") .. "/.local/share/mise/shims/docker"

local function docker(args)
  local r = rex.exec({ DOCKER, unpack(args) }, { timeout = 10 })
  if r == nil then
    r = rex.exec({ "docker", unpack(args) }, { timeout = 10 })
  end
  return r
end

-- Picks a running container and opens a shell in it in a new tab: bash where
-- the image has it, sh otherwise.
rex.action({
  name = "docker_shell",
  title = "Open a Shell in a Docker Container",
  category = "Docker",
  keywords = "docker container exec shell orbstack",
  run = function()
    local r = docker({ "ps", "--format", "{{.Names}}\t{{.Image}}\t{{.Status}}" })
    if r == nil or not r.ok then
      error("docker ps failed; is OrbStack or Docker running? " .. ((r and r.stderr) or ""), 0)
    end
    local items = {}
    for line in r.stdout:gmatch("[^\n]+") do
      local name, image, status = line:match("^([^\t]+)\t([^\t]*)\t(.*)$")
      if name ~= nil then
        table.insert(items, { id = name, title = name, subtitle = image, detail = status, icon = "package" })
      end
    end
    if #items == 0 then
      error("no running containers", 0)
    end
    local name = rex.ui.pick({ title = "Open a shell in a container", placeholder = "Filter containers", items = items })
    if name == nil then
      return
    end
    local _, err = rex.session.new_window({
      layout = rex.layout.block({
        flavor = SHELL,
        options = {
          command = {
            "docker", "exec", "-it", name,
            "sh", "-c", "command -v bash >/dev/null && exec bash || exec sh",
          },
        },
      }),
    })
    if err ~= nil then
      error(err, 0)
    end
  end,
})

rex.bind("alt+cmd+d", "docker_shell")

-- ============================================================================
-- WORKTREES
-- ============================================================================
-- One session per worktree, through worktrunk; both pickers are in the
-- command palette under "Worktree" too. They need Remote Control.
if setup("rex-worktrunk", plugin("rex-worktrunk/init.lua"), { base = "@" }) then
  rex.bind("ctrl+cmd+g", "worktree")
  rex.bind("ctrl+shift+cmd+g", "worktree_remove")
end

-- ============================================================================
-- SCROLLBACK
-- ============================================================================
-- Rex's own copy mode, also on ctrl+cmd+c: Maccy takes shift+cmd+c, its
-- default, as a global hotkey before Rex sees it.
rex.bind("ctrl+cmd+c", "pane.copy_mode.enter")

-- This one opens the scrollback in nvim, with colours, search and visual
-- selection.
setup("rex-copy-mode", plugin("rex-copy-mode/copy-mode.lua"), {
  key = "alt+cmd+c",
  nvim = mise_which("nvim"),
  rex = REX,
})

-- Letter hints over the URLs, paths and hashes on screen, as tmux-thumbs did.
setup("rex-thumbs", plugin("rex-thumbs/init.lua"), { key = "cmd+alt+shift+c" })

-- Every URL in the pane's scrollback, in fzf, as tmux-fzf-url did.
setup("rex-fzf-url", plugin("rex-fzf-url/init.lua"), { key = "cmd+u" })
