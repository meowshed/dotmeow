# components/ssh-config.star
#
# platform: ["macos"]
# after:    ["@stdlib//components/openssh"]
#
# Writes ~/.ssh/config from this repo as a regular file, not a link, because
# `rex terminfo setup` (rex-config) writes its ssh guard only into a config it
# may edit, and it leaves a symlink alone. The file is rewritten only when the
# template's text is missing from it, so the Include line Rex puts above the
# template survives later applies; the template includes the guard as well.
# Creates ~/.ssh/sockets/ for ControlMaster multiplexing.

platforms = ["macos"]
after = ["@stdlib//components/openssh"]

def install(ctx):
    dst = ctx.home + "/.ssh/config"
    template = ctx.read_file(ctx.component_dir + "/config")
    if ctx.run("test", ["-L", dst]).exit_code == 0:
        # The link earlier versions made into the module cache.
        ctx.remove_symlink(dst)
    elif ctx.file_exists(dst) and template in ctx.read_file(dst):
        template = None
    if template != None:
        ctx.mkdir(ctx.home + "/.ssh")
        ctx.write_file(dst, template)
    ctx.mkdir(ctx.home + "/.ssh/sockets")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    ok = True
    for p in [ctx.home + "/.ssh/config", ctx.home + "/.ssh/sockets"]:
        if not ctx.file_exists(p):
            ctx.log("ssh-config: MISSING " + p)
            ok = False
    if ok:
        ctx.log("ssh-config: OK")

def uninstall(ctx):
    dst = ctx.home + "/.ssh/config"
    if ctx.run("test", ["-L", dst]).exit_code == 0:
        ctx.remove_symlink(dst)
    elif ctx.file_exists(dst):
        ctx.delete_file(dst)
