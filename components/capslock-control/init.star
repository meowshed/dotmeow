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

def _domain(ctx):
    return "gui/" + ctx.run("id", ["-u"]).stdout.strip()

# Loads the LaunchAgent, booting it out first when it is already loaded,
# because bootstrapping a loaded agent fails. bootstrap and bootout replace
# the deprecated load and unload.
def _load(ctx, dest):
    domain = _domain(ctx)
    if ctx.run("launchctl", ["print", domain + "/" + _LABEL]).exit_code == 0:
        ctx.run("launchctl", ["bootout", domain + "/" + _LABEL])
    r = ctx.run("launchctl", ["bootstrap", domain, dest])
    if r.exit_code != 0:
        ctx.log("capslock-control: loading the LaunchAgent failed: " + r.stderr.strip())
        return False
    return True

# Writes the plist as a file of its own. A link into the module cache dangled
# whenever the cache moved to a new version before an apply, and launchd reads
# the agent at login, possibly from a link already gone.
def _place(ctx, dest):
    ctx.mkdir(ctx.home + "/Library/LaunchAgents")
    if ctx.run("test", ["-L", dest]).exit_code == 0:
        ctx.remove_symlink(dest)
    ctx.write_file(dest, ctx.read_file(ctx.component_dir + "/org.dotmeow.capslock-control.plist"))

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

    dest = _dest(ctx)
    _place(ctx, dest)
    if _load(ctx, dest):
        ctx.log("capslock-control: loaded LaunchAgent")

def upgrade(ctx):
    dest = _dest(ctx)
    # A link left dangling by a cache move counts as installed too.
    if not ctx.file_exists(dest) and ctx.run("test", ["-L", dest]).exit_code != 0:
        # Declined at install time; don't nag on every apply.
        return
    _place(ctx, dest)
    if _load(ctx, dest):
        ctx.log("capslock-control: reloaded LaunchAgent")

def verify(ctx):
    dest = _dest(ctx)
    if not ctx.file_exists(dest):
        ctx.log("capslock-control: not installed (declined)")
        return
    if ctx.run("launchctl", ["print", _domain(ctx) + "/" + _LABEL]).exit_code == 0:
        ctx.log("capslock-control: OK")
    else:
        ctx.log("capslock-control: MISSING")

def uninstall(ctx):
    dest = _dest(ctx)
    if ctx.file_exists(dest):
        ctx.run("launchctl", ["bootout", _domain(ctx) + "/" + _LABEL])
        ctx.run("rm", ["-f", dest])
        ctx.log("capslock-control: removed LaunchAgent")
