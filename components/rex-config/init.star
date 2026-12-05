# MIT License
#
# Copyright (c) 2025 Andrew Vasilyev <me@retran.me>
#
# components/rex-config.star
#
# platform: macos
# after:    ["@stdlib//components/rex", "ssh-config"]
#
# Links the Rex configuration into ~/.config/rex and installs Rex's terminfo
# entry. Rex keeps font, theme and window settings in the app, so the Catppuccin
# themes are only linked: import them once with Settings > Themes > Import.
#
# `rex terminfo setup` writes the ssh guard only once ~/.ssh/config includes it,
# so this runs after ssh-config, whose config carries the Include line.

platforms = ["macos"]
after = ["@stdlib//components/rex", "ssh-config"]

# The CLI Rex.app bundles. The one under Application Support exists only after
# the app's first launch, and neither is on PATH outside a Rex terminal.
_REX = "/Applications/Rex.app/Contents/Helpers/Rex Server.rex/Contents/MacOS/rex"

_THEMES = [
    "Catppuccin Frappe",
    "Catppuccin Latte",
    "Catppuccin Macchiato",
    "Catppuccin Mocha",
]

def _rex_dir(ctx):
    return ctx.home + "/.config/rex"

def _themes_dir(ctx):
    return _rex_dir(ctx) + "/themes/catppuccin"

def install(ctx):
    ctx.mkdir(_rex_dir(ctx))
    ctx.link_file("init.lua", _rex_dir(ctx) + "/init.lua")

    ctx.mkdir(_themes_dir(ctx))
    for theme in _THEMES:
        ctx.link_file("themes/" + theme, _themes_dir(ctx) + "/" + theme)

    r = ctx.run(_REX, ["terminfo", "setup", "--autostart=false"])
    if r.exit_code != 0:
        ctx.log("rex-config: `rex terminfo setup` failed: " + r.stderr.strip())

    # A server that isn't running reads the file when it starts.
    r = ctx.run(_REX, ["config", "reload", "--autostart=false"])
    if r.exit_code == 0:
        ctx.log("rex-config: reloaded the running Rex server")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    init = _rex_dir(ctx) + "/init.lua"
    if not ctx.file_exists(init):
        fail("rex-config: MISSING " + init)
    for theme in _THEMES:
        p = _themes_dir(ctx) + "/" + theme
        if not ctx.file_exists(p):
            fail("rex-config: MISSING " + p)
    r = ctx.run(_REX, ["config", "check", init])
    if r.exit_code != 0:
        fail("rex-config: `rex config check` failed:\n" + r.stdout + r.stderr)
    ctx.log("rex-config: OK")

def uninstall(ctx):
    ctx.remove_symlink(_rex_dir(ctx) + "/init.lua")
    for theme in _THEMES:
        ctx.remove_symlink(_themes_dir(ctx) + "/" + theme)
    ctx.rmdir(_themes_dir(ctx))
