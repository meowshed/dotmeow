# components/ssh-config.star
#
# platform: ["macos"]
# after:    ["@stdlib//components/openssh"]
#
# Writes the global ssh defaults to ~/.ssh/dotmeow.conf, which this component
# owns and rewrites on every apply, and makes sure ~/.ssh/config includes it
# last. ~/.ssh/config is the user's: written once from config.tmpl when it is
# missing, and after that only given the two include lines if they are gone.
# A regular file, not a link, because `rex terminfo setup` (rex-config) writes
# its ssh guard only into a config it may edit.
#
# Earlier versions wrote the whole of ~/.ssh/config from a template, and wrote
# it again whenever the template changed, which wiped hosts added below it.
# config.0.3.49 is the last of those templates: a config holding exactly it is
# replaced by config.tmpl, and the hosts after it kept.
#
# Creates ~/.ssh/sockets/ for ControlMaster multiplexing.

platforms = ["macos"]
after = ["@stdlib//components/openssh"]

_INCLUDE = "Match all\nInclude ~/.ssh/dotmeow.conf\n"

def _config(ctx):
    return ctx.home + "/.ssh/config"

def _defaults(ctx):
    return ctx.home + "/.ssh/dotmeow.conf"

def _source(ctx, name):
    return ctx.read_file(ctx.component_dir + "/" + name)

def install(ctx):
    ctx.mkdir(ctx.home + "/.ssh")
    ctx.mkdir(ctx.home + "/.ssh/sockets")
    ctx.write_file(_defaults(ctx), _source(ctx, "dotmeow.conf"))

    dst = _config(ctx)
    if ctx.run("test", ["-L", dst]).exit_code == 0:
        # The link versions before 0.3.40 made into the module cache.
        ctx.remove_symlink(dst)
    if not ctx.file_exists(dst):
        ctx.write_file(dst, _source(ctx, "config.tmpl"))
        return

    current = ctx.read_file(dst)
    if "Include ~/.ssh/dotmeow.conf" in current:
        return
    legacy = _source(ctx, "config.0.3.49")
    if legacy in current:
        head, tail = current.split(legacy, 1)
        ctx.write_file(dst, head + _source(ctx, "config.tmpl") + tail)
        ctx.log("ssh-config: moved the global defaults out of ~/.ssh/config into ~/.ssh/dotmeow.conf")
        if tail.strip():
            ctx.log("ssh-config: hosts after the old defaults now sit below `Include ~/.ssh/dotmeow.conf`; move them above `Match all`")
    else:
        ctx.write_file(dst, current.rstrip("\n") + "\n\n" + _INCLUDE)
        ctx.log("ssh-config: added `Include ~/.ssh/dotmeow.conf` to the end of ~/.ssh/config")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    ok = True
    for p in [_config(ctx), _defaults(ctx), ctx.home + "/.ssh/sockets"]:
        if not ctx.file_exists(p):
            ctx.log("ssh-config: MISSING " + p)
            ok = False
    if ok and "Include ~/.ssh/dotmeow.conf" not in ctx.read_file(_config(ctx)):
        ctx.log("ssh-config: ~/.ssh/config does not include ~/.ssh/dotmeow.conf")
        ok = False
    if ok:
        ctx.log("ssh-config: OK")

def uninstall(ctx):
    # ~/.ssh/config is the user's; ssh skips an Include whose file is gone.
    if ctx.file_exists(_defaults(ctx)):
        ctx.delete_file(_defaults(ctx))
