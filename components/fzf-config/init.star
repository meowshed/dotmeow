# components/fzf-config.star
#
# platform: all
# after:    ["@stdlib//components/fzf", "@stdlib//components/fish_fzf"]
#
# Links fzf fish conf.d hook into ~/.config/fish/conf.d/.
# Sets FZF_DEFAULT_OPTS (Catppuccin colors + UX layout) and fzf.fish's options.
#
# Key bindings in fish come from fzf.fish (stdlib fish_fzf) alone, configured
# in fish-config's zz-fzf-bindings.fish. This component used to emit
# `fzf --fish | source` as well, which bound Ctrl-T and Alt-C beside fzf.fish's
# bindings, before vi mode, so they went missing in insert mode.

after = ["@stdlib//components/fzf", "@stdlib//components/fish_fzf"]

def install(ctx):
    fish_confd = ctx.home + "/.config/fish/conf.d"
    ctx.mkdir(fish_confd)
    ctx.link_file("conf.d/fzf-theme.fish", fish_confd + "/fzf-theme.fish")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    p = ctx.home + "/.config/fish/conf.d/fzf-theme.fish"
    if ctx.file_exists(p):
        ctx.log("fzf-config: OK")
    else:
        ctx.log("fzf-config: MISSING " + p)

def uninstall(ctx):
    ctx.remove_symlink(ctx.home + "/.config/fish/conf.d/fzf-theme.fish")

def shell(ctx):
    if ctx.shell == "bash":
        ctx.emit('eval "$(fzf --bash)"')
    elif ctx.shell == "zsh":
        ctx.emit('eval "$(fzf --zsh)"')
