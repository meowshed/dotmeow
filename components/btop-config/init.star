# components/btop-config.star
#
# platform: all
# after:    ["@stdlib//components/btop"]
#
# Links btop config and the Catppuccin Mocha and Latte themes into
# ~/.config/btop/, and writes btop-latte.conf: btop.conf with the Latte theme.
# The fish function btop starts btop with it when the macOS appearance is
# light, because btop reads its theme from its config only.

after = ["@stdlib//components/btop"]

def install(ctx):
    d = ctx.home + "/.config/btop"
    ctx.mkdir(d)
    ctx.mkdir(d + "/themes")
    ctx.link_file("btop.conf",                d + "/btop.conf")
    ctx.link_file("catppuccin-mocha.theme",   d + "/themes/catppuccin-mocha.theme")
    ctx.link_file("catppuccin-latte.theme",   d + "/themes/catppuccin-latte.theme")

    conf = ctx.read_file(ctx.component_dir + "/btop.conf")
    latte = conf.replace('color_theme = "catppuccin-mocha"', 'color_theme = "catppuccin-latte"')
    if latte == conf:
        fail("btop-config: btop.conf no longer sets color_theme = \"catppuccin-mocha\"")
    ctx.write_file(d + "/btop-latte.conf", latte)

    fish_functions = ctx.home + "/.config/fish/functions"
    ctx.mkdir(fish_functions)
    ctx.link_file("btop.fish", fish_functions + "/btop.fish")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    d = ctx.home + "/.config/btop"
    ok = True
    for p in [
        d + "/btop.conf",
        d + "/btop-latte.conf",
        d + "/themes/catppuccin-mocha.theme",
        d + "/themes/catppuccin-latte.theme",
        ctx.home + "/.config/fish/functions/btop.fish",
    ]:
        if not ctx.file_exists(p):
            ctx.log("btop-config: MISSING " + p)
            ok = False
    if ok:
        ctx.log("btop-config: OK")

def uninstall(ctx):
    ctx.remove_symlink(ctx.home + "/.config/btop/btop.conf")
    ctx.remove_symlink(ctx.home + "/.config/btop/themes/catppuccin-mocha.theme")
    ctx.remove_symlink(ctx.home + "/.config/btop/themes/catppuccin-latte.theme")
    ctx.delete_file(ctx.home + "/.config/btop/btop-latte.conf")
    ctx.remove_symlink(ctx.home + "/.config/fish/functions/btop.fish")
