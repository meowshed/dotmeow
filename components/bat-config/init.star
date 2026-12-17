# components/bat-config.star
#
# platform: all
# after:    ["@stdlib//components/bat"]
#
# Links bat config into ~/.config/bat/config, the path bat reads by default on
# macOS and Linux, so no BAT_CONFIG_PATH is needed.

after = ["@stdlib//components/bat"]

def install(ctx):
    d = ctx.home + "/.config/bat"
    ctx.mkdir(d)
    ctx.link_file("config", d + "/config")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    p = ctx.home + "/.config/bat/config"
    if ctx.file_exists(p):
        ctx.log("bat-config: OK")
    else:
        ctx.log("bat-config: MISSING " + p)

def uninstall(ctx):
    ctx.remove_symlink(ctx.home + "/.config/bat/config")

