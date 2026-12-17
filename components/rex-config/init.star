# MIT License
#
# Copyright (c) 2025 Andrew Vasilyev <me@retran.me>
#
# components/rex-config.star
#
# platform: macos
# after:    ["@stdlib//components/rex", "ssh-config", "claude-code-config"]
#
# Links the Rex configuration into ~/.config/rex, clones the Rex plugins it
# loads at pinned commits, and sets up Rex for terminals and agents:
#
#   - Rex's terminfo entry. `rex terminfo setup` writes the ssh guard only into
#     a ~/.ssh/config it may edit, so this runs after ssh-config writes one.
#   - Remote Control, which the worktree pickers and `rex do` against the app
#     need. Rex.app reads it when it starts.
#   - A login item that starts Rex.app with no window, so after a reboot the
#     server is back and restores every session before you open a window.
#   - Rex's skill for Claude Code, Codex, OpenCode and Pi, with session naming
#     on, so an agent labels its Rex session after its task. claude-code-config's
#     settings.json already carries Rex's SessionStart hook, so `rex skill
#     setup` finds it current and never writes through that symlink.
#   - pi-rex-agents, which runs pi subagents in Rex panes and tabs.
#   - The terminal font, appearance, layout, input, server and update defaults
#     written to Rex.app's user defaults.
#   - The Catppuccin themes, Mocha for dark and Latte for light. Rex stores an
#     imported theme under a generated ID, so they go through Rex.app's own
#     actions, which need the app running. With the app closed the apply logs
#     a note, and the next apply with it open finishes the job.

platforms = ["macos"]
after = ["@stdlib//components/rex", "@stdlib//components/fonts", "ssh-config", "claude-code-config"]

# The CLI Rex.app bundles. The one under Application Support exists only after
# the app's first launch, and neither is on PATH outside a Rex terminal.
_REX = "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"

_THEMES = [
    "Catppuccin Frappe",
    "Catppuccin Latte",
    "Catppuccin Macchiato",
    "Catppuccin Mocha",
]

# The palette for each appearance. Rex takes only a light theme for light.
_DARK_THEME = "Catppuccin Mocha"
_LIGHT_THEME = "Catppuccin Latte"

# @stdlib//components/fonts installs it.
_FONT = "Maple Mono NF"
_FONT_SIZE = "14"

# Portable Rex.app user defaults (key, defaults-type, value). Transient window
# frames, generated theme IDs and per-machine sync state are left to Rex.app.
_DEFAULTS = [
    # Client, server and updates
    ("rex.client.remoteControl", "-bool", "true"),
    ("rex.agents.names-sessions", "-bool", "true"),
    ("rex.server.automatic-restart-enabled", "-bool", "true"),
    ("rex.server.block-plugin-reload-enabled", "-bool", "false"),
    ("rex.server.run-mode", "-string", "bundled"),
    ("SUAutomaticallyUpdate", "-bool", "true"),
    ("SUEnableAutomaticChecks", "-bool", "true"),
    # Window, tabs, sidebar and panes
    ("Workspace.showsWindowOnLaunch", "-bool", "false"),
    # Follows macOS, as every other tool here does through 02-appearance.fish;
    # dark put Mocha under the Latte colours delta, eza and fzf pick in light
    # mode. Rex's appearance values are automatic, light and dark.
    ("Workspace.appearance", "-string", "automatic"),
    ("Workspace.interfaceStyle", "-string", "blendTheme"),
    ("Workspace.tabStyle", "-string", "vertical"),
    ("Workspace.tabBarEdge", "-string", "top"),
    ("Workspace.tabsFillAvailableSpace", "-bool", "true"),
    ("Workspace.tabIconColorMode", "-string", "always"),
    ("Workspace.tabIconCount", "-int", "3"),
    ("Workspace.tabIconTintMode", "-string", "off"),
    ("Workspace.sidebarPosition", "-string", "left"),
    ("Workspace.sidebarShowsActivity", "-bool", "false"),
    ("Workspace.paneDensity", "-string", "comfortable"),
    ("Workspace.paneHeaderVisibility", "-string", "always"),
    ("Workspace.showsPaneHeaders", "-bool", "true"),
    ("Workspace.toolbarBehavior", "-string", "onHover"),
    ("Workspace.activityGrouping", "-string", "priority"),
    ("Workspace.shellIconTheme", "-string", "default"),
    # Terminal rendering and input
    ("Workspace.terminalFontName", "-string", _FONT),
    ("Workspace.terminalFontPointSize", "-float", _FONT_SIZE),
    ("Workspace.terminalFontSmoothing", "-bool", "false"),
    ("Workspace.terminalCursorStyle", "-string", "block"),
    ("Workspace.cursorShadersEnabled", "-bool", "false"),
    ("Workspace.terminalOptionKeyBehavior", "-string", "leftActsAsAlt"),
    ("Workspace.terminalSmoothScrolling", "-bool", "true"),
    ("Workspace.terminalUseThemePalette", "-bool", "false"),
    ("Workspace.terminalUsesDisplayP3", "-bool", "false"),
    ("Workspace.launchKeyboardLayoutID", "-string", "com.apple.keylayout.ABC"),
]

# (directory, repository, commit). init.lua loads each from
# ~/.config/rex/plugins/<directory>. Bump a commit to upgrade a plugin.
_PLUGINS = [
    ("vim-rex-navigator", "https://github.com/pankrashin/vim-rex-navigator", "54c07b13b47648a8767d5402897ca41c0f9902ed"),
    ("rex-worktrunk", "https://github.com/haxybaxy/rex-worktrunk", "1ff9ba6fea2f31b37be23a028041abd49b0f42a5"),
    ("rex-copy-mode", "https://github.com/CJNE/rex-copy-mode", "c749d983c6861813fe4ec08f0d6986832b203232"),
    ("rex-thumbs", "https://github.com/chaosteil/rex-thumbs", "9ce32328986cd5a95263c71f649051306edba7e9"),
    ("rex-fzf-url", "https://github.com/devert/rex-fzf-url", "a410d1f9f492f106f8ab0e392346427352cc0d1c"),
    # Editor support only: .luarc.json points LuaLS at its definitions.
    ("rex-types", "https://github.com/jocades/rex-types", "876e9d3531aa5a245c9eaa9b1c34ae0d818c13b9"),
]

_PI_AGENTS = "git:github.com/JohnWJ-co/pi-rex-agents@cecd9e58bac35299b3fc255530066af103bf4843"

def _rex_dir(ctx):
    return ctx.home + "/.config/rex"

def _themes_dir(ctx):
    return _rex_dir(ctx) + "/themes/catppuccin"

def _plugins_dir(ctx):
    return _rex_dir(ctx) + "/plugins"

# Clones a plugin, or fetches it, and checks out its pinned commit.
def _plugin(ctx, name, url, commit):
    dst = _plugins_dir(ctx) + "/" + name
    if not ctx.file_exists(dst + "/.git"):
        r = ctx.run("git", ["clone", "--quiet", url, dst])
        if r.exit_code != 0:
            fail("rex-config: cloning %s failed: %s" % (name, r.stderr))
    r = ctx.run("git", ["-C", dst, "checkout", "--quiet", "--detach", commit])
    if r.exit_code != 0:
        ctx.run("git", ["-C", dst, "fetch", "--quiet", "origin"])
        r = ctx.run("git", ["-C", dst, "checkout", "--quiet", "--detach", commit])
        if r.exit_code != 0:
            fail("rex-config: %s has no commit %s: %s" % (name, commit, r.stderr))

_LOGIN_ITEM = """
tell application "System Events"
    if not (exists login item "Rex") then
        make login item at end with properties {path:"/Applications/Rex.app", hidden:true}
    end if
end tell
"""

# Adds Rex.app to the login items once. macOS asks once for permission to
# control System Events.
def _login_item(ctx):
    r = ctx.run("osascript", ["-e", _LOGIN_ITEM])
    if r.exit_code != 0:
        ctx.log("rex-config: adding Rex to login items failed: " + r.stderr.strip())

# Sets a theme palette, importing the theme first when Rex doesn't have it.
# Setting a palette fails for a name Rex doesn't know, so a theme already
# imported is never imported twice. Returns False when Rex.app is unreachable.
def _palette(ctx, mode, theme):
    setting = "client.setting.themes.%s.palette" % mode
    r = ctx.run(_REX, ["do", "--autostart=false", setting, "value=" + theme])
    if r.exit_code == 0:
        return True
    path = _themes_dir(ctx) + "/" + theme
    r = ctx.run(_REX, ["do", "--autostart=false", "client.theme.import", "path=" + path])
    if r.exit_code != 0:
        return False
    r = ctx.run(_REX, ["do", "--autostart=false", setting, "value=" + theme])
    return r.exit_code == 0

def _themes(ctx):
    if not (_palette(ctx, "dark", _DARK_THEME) and _palette(ctx, "light", _LIGHT_THEME)):
        ctx.log("rex-config: Rex.app isn't running, so the Catppuccin themes aren't set; open Rex and apply again")

def install(ctx):
    ctx.mkdir(_rex_dir(ctx))
    ctx.link_file("init.lua", _rex_dir(ctx) + "/init.lua")
    ctx.link_file(".luarc.json", _rex_dir(ctx) + "/.luarc.json")

    ctx.mkdir(_themes_dir(ctx))
    for theme in _THEMES:
        ctx.link_file("themes/" + theme, _themes_dir(ctx) + "/" + theme)

    ctx.mkdir(_plugins_dir(ctx))
    for name, url, commit in _PLUGINS:
        _plugin(ctx, name, url, commit)

    for key, kind, value in _DEFAULTS:
        ctx.run("defaults", ["write", "com.superlogical.rex", key, kind, value])
    _login_item(ctx)

    r = ctx.run(_REX, ["terminfo", "setup", "--autostart=false"])
    if r.exit_code != 0:
        ctx.log("rex-config: `rex terminfo setup` failed: " + r.stderr.strip())

    r = ctx.run(_REX, ["skill", "setup", "--session-naming", "--autostart=false"])
    if r.exit_code != 0:
        ctx.log("rex-config: `rex skill setup` failed: " + r.stderr.strip())

    pi = ctx.which("pi")
    if pi:
        r = ctx.run(pi, ["install", _PI_AGENTS])
        if r.exit_code != 0:
            ctx.log("rex-config: `pi install` of pi-rex-agents failed: " + r.stderr.strip())
    else:
        ctx.log("rex-config: pi not found, pi-rex-agents not installed")

    # A server that isn't running reads the file when it starts.
    r = ctx.run(_REX, ["config", "reload", "--autostart=false"])
    if r.exit_code == 0:
        ctx.log("rex-config: reloaded the running Rex server")

    _themes(ctx)

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    init = _rex_dir(ctx) + "/init.lua"
    paths = [init, _rex_dir(ctx) + "/.luarc.json"]
    paths += [_themes_dir(ctx) + "/" + t for t in _THEMES]
    paths += [_plugins_dir(ctx) + "/" + p[0] + "/.git" for p in _PLUGINS]
    for p in paths:
        if not ctx.file_exists(p):
            fail("rex-config: MISSING " + p)
    r = ctx.run(_REX, ["config", "check", init])
    if r.exit_code != 0:
        fail("rex-config: `rex config check` failed:\n" + r.stdout + r.stderr)
    ctx.log("rex-config: OK")

def uninstall(ctx):
    ctx.remove_symlink(_rex_dir(ctx) + "/init.lua")
    ctx.remove_symlink(_rex_dir(ctx) + "/.luarc.json")
    for theme in _THEMES:
        ctx.remove_symlink(_themes_dir(ctx) + "/" + theme)
    ctx.run("rmdir", [_themes_dir(ctx)])
    ctx.run("rm", ["-rf", _plugins_dir(ctx)])
    ctx.run("osascript", ["-e", 'tell application "System Events" to delete (login items whose name is "Rex")'])
