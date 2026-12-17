# components/fish-config.star
#
# platform: all
# after:    ["@stdlib//components/fish"]
#
# Links a full fish configuration into ~/.config/fish/.
#
# Structure:
#   config.fish              — minimal entry point (meowctl shell integration)
#   conf.d/
#     00-environment.fish    — locale, PATH, env vars, the meowctl shell hook
#     02-appearance.fish     — follows the macOS appearance
#     05-ulimit.fish         — file descriptor limit
#     10-vi-mode.fish        — vi key bindings, cursor shapes
#     25-terminal-title.fish — fish_title / fish_tab_title (git-aware CWD)
#     30-aliases.fish        — aliases, abbreviations, function wrappers
#     zz-fzf-bindings.fish   — fzf.fish key bindings
#     zzz-tldr.fish          — tldr picker on Ctrl-B
#   99-local.fish.tmpl       — written once to conf.d/99-local.fish, then left
#                              to the machine
#   functions/               — autoloaded custom functions, and wt.fish, which
#                              loads worktrunk's shell integration on first use
#   completions/             — custom completions

after = ["@stdlib//components/fish"]

_LINKS = [
    "config.fish",
    "conf.d/00-environment.fish",
    "conf.d/02-appearance.fish",
    "conf.d/05-ulimit.fish",
    "conf.d/10-vi-mode.fish",
    "conf.d/25-terminal-title.fish",
    "conf.d/30-aliases.fish",
    "conf.d/zz-fzf-bindings.fish",
    "conf.d/zzz-tldr.fish",
    "functions/mkcd.fish",
    "functions/cf.fish",
    "functions/vf.fish",
    "functions/gs.fish",
    "functions/rgfi.fish",
    "functions/gli.fish",
    "functions/clip.fish",
    "functions/wt.fish",
    "completions/README.fish",
]

# Links earlier versions made that this one doesn't.
_LEGACY = [
    "conf.d/aliases.fish",   # renamed to 30-aliases.fish
    "conf.d/20-tools.fish",  # zoxide fallback; stdlib zoxide's hook covers it
]

def _is_symlink(ctx, path):
    return ctx.run("test", ["-L", path]).exit_code == 0

def _local(ctx, fish):
    # 99-local.fish was once a link into the module cache, where an edit was
    # lost at the next version. Replace that link with a file of its own.
    local = fish + "/conf.d/99-local.fish"
    if _is_symlink(ctx, local):
        ctx.remove_symlink(local)
    if not ctx.file_exists(local):
        ctx.write_file(local, ctx.render_file("99-local.fish.tmpl", {}))

def install(ctx):
    fish = ctx.home + "/.config/fish"
    for d in ["", "/conf.d", "/functions", "/completions"]:
        ctx.mkdir(fish + d)
    for path in _LINKS:
        ctx.link_file(path, fish + "/" + path)
    _local(ctx, fish)
    ctx.log("fish-config: linked full fish configuration")

def upgrade(ctx):
    fish = ctx.home + "/.config/fish"
    for path in _LEGACY:
        ctx.remove_symlink(fish + "/" + path)
    install(ctx)

def verify(ctx):
    fish = ctx.home + "/.config/fish"
    ok = True
    for path in _LINKS + ["conf.d/99-local.fish"]:
        if not ctx.file_exists(fish + "/" + path):
            ctx.log("fish-config: MISSING " + fish + "/" + path)
            ok = False
    if ok:
        ctx.log("fish-config: OK")

def uninstall(ctx):
    fish = ctx.home + "/.config/fish"
    for path in _LINKS + _LEGACY:
        ctx.remove_symlink(fish + "/" + path)
    # conf.d/99-local.fish is the machine's own file — not removed
    ctx.log("fish-config: removed fish configuration")
