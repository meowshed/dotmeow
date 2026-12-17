# components/jj-config.star
#
# platform: all
# after:    ["@stdlib//components/jj", "@stdlib//components/difftastic", "git-config"]
#
# Links ~/.config/jj/config.toml and writes the author identity once to
# ~/.config/jj/conf.d/user.toml. Without an identity every jj commit gets an
# empty author, which GitHub refuses or shows with no owner.
#
# The identity is git's (git-config asks for it on first install), so the two
# tools sign the same name; jj-config asks only when git has none. user.toml is
# not tracked and not removed on uninstall.

after = ["@stdlib//components/jj", "@stdlib//components/difftastic", "git-config"]

def _dir(ctx):
    return ctx.home + "/.config/jj"

def _user(ctx):
    return _dir(ctx) + "/conf.d/user.toml"

# --includes: with --global git skips [include] unless asked, and git-config
# keeps the identity in an included local.gitconfig.
def _git(ctx, key):
    r = ctx.run("git", ["config", "--global", "--includes", key])
    return r.stdout.strip() if r.exit_code == 0 else ""

def _toml_string(value):
    return '"' + value.replace("\\", "\\\\").replace('"', '\\"') + '"'

def install(ctx):
    ctx.mkdir(_dir(ctx))
    ctx.link_file("config.toml", _dir(ctx) + "/config.toml")
    if ctx.file_exists(_user(ctx)):
        return
    name = _git(ctx, "user.name") or ctx.prompt("jj author name").strip()
    email = _git(ctx, "user.email") or ctx.prompt("jj author email").strip()
    ctx.mkdir(_dir(ctx) + "/conf.d")
    ctx.write_file(_user(ctx), "[user]\nname = %s\nemail = %s\n" % (_toml_string(name), _toml_string(email)))
    ctx.log("jj-config: wrote " + _user(ctx))

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    ok = True
    for p in [_dir(ctx) + "/config.toml", _user(ctx)]:
        if not ctx.file_exists(p):
            ctx.log("jj-config: MISSING " + p)
            ok = False
    if ok:
        ctx.log("jj-config: OK")

def uninstall(ctx):
    ctx.remove_symlink(_dir(ctx) + "/config.toml")
    # conf.d/user.toml is the machine's identity — not removed
