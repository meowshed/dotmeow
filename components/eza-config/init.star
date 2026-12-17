# components/eza-config.star
#
# platform: all
# after:    ["@stdlib//components/eza"]
#
# Links the eza theme into ~/.config/eza/, and the Latte theme into
# ~/.config/eza/latte/. Sets EZA_CONFIG_DIR so eza finds theme.yml; in fish,
# fish-config's 02-appearance.fish points it at latte/ when the macOS
# appearance is light. eza reads no file of default flags: fish-config's
# 30-aliases.fish passes them in its wrappers.

after = ["@stdlib//components/eza"]

def install(ctx):
    d = ctx.home + "/.config/eza"
    ctx.mkdir(d)
    ctx.link_file("theme.yml", d + "/theme.yml")
    ctx.mkdir(d + "/latte")
    ctx.link_file("theme-latte.yml", d + "/latte/theme.yml")

def upgrade(ctx):
    # A config file of flags, which eza never read.
    ctx.remove_symlink(ctx.home + "/.config/eza/config")
    ctx.remove_symlink(ctx.home + "/.config/eza/latte/config")
    install(ctx)

def verify(ctx):
    d = ctx.home + "/.config/eza"
    ok = True
    for p in [d + "/theme.yml", d + "/latte/theme.yml"]:
        if not ctx.file_exists(p):
            ctx.log("eza-config: MISSING " + p)
            ok = False
    if ok:
        ctx.log("eza-config: OK")

def uninstall(ctx):
    d = ctx.home + "/.config/eza"
    for p in [d + "/config", d + "/theme.yml", d + "/latte/config", d + "/latte/theme.yml"]:
        ctx.remove_symlink(p)
    ctx.run("rmdir", [d + "/latte"])

def shell(ctx):
    if ctx.shell == "fish":
        ctx.emit("set -gx EZA_CONFIG_DIR ~/.config/eza")
    elif ctx.shell in ("bash", "zsh", "posix"):
        ctx.emit("export EZA_CONFIG_DIR=~/.config/eza")
