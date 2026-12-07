# components/capslock-control/init.star
#
# platforms: ["macos"]
#
# Optional Caps Lock -> Left Control remap via hidutil, persisted through a
# LaunchAgent (RunAtLoad). Plain swap only — no tap-for-Escape; that needs
# Karabiner-Elements (@stdlib//components/karabiner_elements).
#
# Asks once. An install with the LaunchAgent already in place relinks it
# without asking, and a "no" is kept in ctx.state_dir, so a module update,
# which runs install again, asks nothing either. Delete that file to be asked
# again.

platforms = ["macos"]

def _dest(ctx):
    return ctx.home + "/Library/LaunchAgents/org.dotmeow.capslock-control.plist"

def _declined(ctx):
    return ctx.state_dir + "/declined"

_LABEL = "org.dotmeow.capslock-control"

# Loads the LaunchAgent, unloading it first when it is already loaded, because
# `launchctl load` on a loaded agent fails with "Input/output error".
def _load(ctx, dest):
    if ctx.run("launchctl", ["list", _LABEL]).exit_code == 0:
        ctx.run("launchctl", ["unload", dest])
    r = ctx.run("launchctl", ["load", dest])
    if r.exit_code != 0:
        ctx.log("capslock-control: loading the LaunchAgent failed: " + r.stderr.strip())
        return False
    return True

def install(ctx):
    if ctx.file_exists(_declined(ctx)):
        return
    if not ctx.file_exists(_dest(ctx)):
        ans = ctx.prompt("Remap Caps Lock to Left Control? (y/N)").lower().strip()
        if ans not in ["y", "yes"]:
            ctx.mkdir(ctx.state_dir)
            ctx.write_file(_declined(ctx), "")
            ctx.log("capslock-control: skipped (declined); delete " + _declined(ctx) + " to be asked again")
            return

    d = ctx.home + "/Library/LaunchAgents"
    ctx.mkdir(d)
    dest = _dest(ctx)
    ctx.link_file("org.dotmeow.capslock-control.plist", dest)
    if _load(ctx, dest):
        ctx.log("capslock-control: loaded LaunchAgent")

def upgrade(ctx):
    dest = _dest(ctx)
    if not ctx.file_exists(dest):
        # Declined at install time; don't nag on every apply.
        return
    d = ctx.home + "/Library/LaunchAgents"
    ctx.mkdir(d)
    ctx.link_file("org.dotmeow.capslock-control.plist", dest)
    if _load(ctx, dest):
        ctx.log("capslock-control: reloaded LaunchAgent")

def verify(ctx):
    dest = _dest(ctx)
    if not ctx.file_exists(dest):
        ctx.log("capslock-control: not installed (declined)")
        return
    r = ctx.run("launchctl", ["list"])
    if "org.dotmeow.capslock-control" in r.stdout:
        ctx.log("capslock-control: OK")
    else:
        ctx.log("capslock-control: MISSING")

def uninstall(ctx):
    dest = _dest(ctx)
    if ctx.file_exists(dest):
        ctx.run("launchctl", ["unload", dest])
        ctx.run("rm", ["-f", dest])
        ctx.log("capslock-control: removed LaunchAgent")
