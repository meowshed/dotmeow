# components/eza-config.star
#
# platform: all
# after:    ["@stdlib//bundles/modern-shell"]
#
# Links eza config and theme into ~/.config/eza/, and the Latte theme into
# ~/.config/eza/latte/. Sets EZA_CONFIG_DIR so eza finds both config and
# theme.yml; in fish, fish-config's 02-appearance.fish points it at latte/ when
# the macOS appearance is light.

after = ["@stdlib//bundles/modern-shell"]

def install(ctx):
    d = ctx.home + "/.config/eza"
    ctx.mkdir(d)
    ctx.link_file("config",    d + "/config")
    ctx.link_file("theme.yml", d + "/theme.yml")
    ctx.mkdir(d + "/latte")
    ctx.link_file("config",          d + "/latte/config")
    ctx.link_file("theme-latte.yml", d + "/latte/theme.yml")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    d = ctx.home + "/.config/eza"
    ok = True
    for p in [d + "/config", d + "/theme.yml", d + "/latte/config", d + "/latte/theme.yml"]:
        if not ctx.file_exists(p):
            ctx.log("eza-config: MISSING " + p)
            ok = False
    if ok:
        ctx.log("eza-config: OK")

def uninstall(ctx):
    ctx.remove_symlink(ctx.home + "/.config/eza/config")
    ctx.remove_symlink(ctx.home + "/.config/eza/theme.yml")
    ctx.remove_symlink(ctx.home + "/.config/eza/latte/config")
    ctx.remove_symlink(ctx.home + "/.config/eza/latte/theme.yml")
    ctx.rmdir(ctx.home + "/.config/eza/latte")

def shell(ctx):
    if ctx.shell == "fish":
        ctx.emit("set -gx EZA_CONFIG_DIR ~/.config/eza")
    elif ctx.shell in ("bash", "zsh", "posix"):
        ctx.emit("export EZA_CONFIG_DIR=~/.config/eza")
