# components/glow-config.star
#
# platform: all
# after:    ["@stdlib//components/glow"]
#
# Links glow config into ~/.config/glow/glow.yml and downloads the Catppuccin
# Mocha and Latte glamour styles on first install. glow.yml names Mocha by its
# path: glow reads a name that isn't built in as a path relative to the current
# directory. The fish function glow passes Latte when the macOS appearance is
# light.

after = ["@stdlib//components/glow"]

# The Catppuccin port for glamour, which is the renderer glow uses. There is
# no catppuccin/glow repository — pointing here at one returned 404 on every
# install, and curl -f writes no file on an HTTP error, so the style was simply
# never there.
_STYLE_URL = "https://raw.githubusercontent.com/catppuccin/glamour/main/themes/catppuccin-%s.json"

_FLAVOURS = ["mocha", "latte"]

def _ensure_style(ctx, flavour):
    d = ctx.home + "/.config/glow"
    style = d + "/catppuccin-" + flavour + ".json"
    if ctx.file_exists(style):
        return
    url = _STYLE_URL % flavour
    r = ctx.run("curl", ["-fsSL", "-o", style, url])
    if r.exit_code != 0:
        ctx.log("glow-config: style download failed (curl exit " +
                str(r.exit_code) + "): " + url)
        return
    ctx.log("glow-config: downloaded Catppuccin " + flavour.capitalize() + " style")

def install(ctx):
    d = ctx.home + "/.config/glow"
    ctx.mkdir(d)
    ctx.link_file("glow.yml", d + "/glow.yml")
    for flavour in _FLAVOURS:
        _ensure_style(ctx, flavour)

    fish_functions = ctx.home + "/.config/fish/functions"
    ctx.mkdir(fish_functions)
    ctx.link_file("glow.fish", fish_functions + "/glow.fish")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    d = ctx.home + "/.config/glow"
    ok = True
    paths = [d + "/glow.yml", ctx.home + "/.config/fish/functions/glow.fish"]
    paths += [d + "/catppuccin-" + f + ".json" for f in _FLAVOURS]
    for path in paths:
        if not ctx.file_exists(path):
            ctx.log("glow-config: MISSING " + path)
            ok = False
    if ok:
        ctx.log("glow-config: OK")

def uninstall(ctx):
    ctx.remove_symlink(ctx.home + "/.config/glow/glow.yml")
    ctx.remove_symlink(ctx.home + "/.config/fish/functions/glow.fish")
    for flavour in _FLAVOURS:
        ctx.run("rm", ["-f", ctx.home + "/.config/glow/catppuccin-" + flavour + ".json"])
