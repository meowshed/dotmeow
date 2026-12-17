# components/claude-cli.star
#
# platform: macos
# after:    ["@stdlib//components/mise"]
#
# Claude Code's native binary, through mise's `claude` tool. It replaces
# stdlib's claude-code component, which installs the npm launcher package
# (about 1.3 GB with its platform binaries) and needs a postinstall run by hand.
# Both on one machine put two claude commands on PATH, the undeclared one first.

platforms = ["macos"]
after = ["@stdlib//components/mise"]

def _activate_shims(ctx):
    home = ctx.env("HOME")
    if home:
        ctx.add_path(home + "/.local/share/mise/shims")

def install(ctx):
    _activate_shims(ctx)
    pkg(manager = "mise", name = "claude", version = "latest")

def verify(ctx):
    _activate_shims(ctx)
    ctx.run("claude", ["--version"])

def upgrade(ctx):
    _activate_shims(ctx)
    uppkg(manager = "mise", name = "claude")

def uninstall(ctx):
    _activate_shims(ctx)
    unpkg(manager = "mise", name = "claude")
