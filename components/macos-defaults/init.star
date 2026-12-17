# components/macos-defaults.star
#
# platform: macos
#
# Applies macOS system preferences. Each setting is read first and written only
# when it differs, so a run on a configured Mac changes nothing, restarts
# nothing and asks for no password. Every command that needs root runs in one
# sudo call, so a run asks for the password at most once.
#
# The computer name comes from MEOW_COMPUTER_NAME, never from a prompt, so the
# component also runs where nobody can answer: in fish,
# `set -x MEOW_COMPUTER_NAME studio; meowctl apply macos-defaults`.

platforms = ["macos"]

# (domain, key, type, value, app to restart when it changes)
_DEFAULTS = [
    # general UI/UX
    ("com.apple.finder", "AppleShowAllFiles", "-bool", True, "Finder"),
    ("NSGlobalDomain", "NSNavPanelExpandedStateForSaveMode", "-bool", True, None),
    ("NSGlobalDomain", "NSNavPanelExpandedStateForSaveMode2", "-bool", True, None),
    ("NSGlobalDomain", "PMPrintingExpandedStateForPrint", "-bool", True, None),
    ("NSGlobalDomain", "PMPrintingExpandedStateForPrint2", "-bool", True, None),
    ("NSGlobalDomain", "NSDocumentSaveNewDocumentsToCloud", "-bool", False, None),
    ("com.apple.print.PrintingPrefs", "Quit When Finished", "-bool", True, None),
    ("NSGlobalDomain", "NSAutomaticCapitalizationEnabled", "-bool", False, None),
    ("NSGlobalDomain", "NSAutomaticDashSubstitutionEnabled", "-bool", False, None),
    ("NSGlobalDomain", "NSAutomaticPeriodSubstitutionEnabled", "-bool", False, None),
    ("NSGlobalDomain", "NSAutomaticQuoteSubstitutionEnabled", "-bool", False, None),
    ("NSGlobalDomain", "NSAutomaticSpellingCorrectionEnabled", "-bool", False, None),
    ("NSGlobalDomain", "NSWindowResizeTime", "-float", 0.001, None),

    # keyboard
    ("NSGlobalDomain", "ApplePressAndHoldEnabled", "-bool", False, None),
    ("NSGlobalDomain", "KeyRepeat", "-int", 1, None),
    ("NSGlobalDomain", "InitialKeyRepeat", "-int", 10, None),
    ("NSGlobalDomain", "AppleKeyboardUIMode", "-int", 3, None),
    ("NSGlobalDomain", "com.apple.keyboard.fnState", "-bool", True, None),

    # trackpad / mouse / audio
    ("com.apple.driver.AppleBluetoothMultitouch.trackpad", "Clicking", "-bool", True, None),
    ("NSGlobalDomain", "com.apple.mouse.tapBehavior", "-int", 1, None),
    ("com.apple.BluetoothAudioAgent", "Apple Bitpool Min (editable)", "-int", 40, None),

    # system dialogs
    ("com.apple.CrashReporter", "DialogType", "-string", "none", None),

    # display and sound
    ("NSGlobalDomain", "AppleReduceDesktopTinting", "-bool", True, None),
    ("com.apple.systempreferences", "com.apple.preference.sound.input.autoselect", "-bool", False, None),

    # regional
    ("NSGlobalDomain", "AppleICUForce24HourTime", "-bool", True, None),
    ("NSGlobalDomain", "AppleMetricUnits", "-bool", True, None),
    ("NSGlobalDomain", "AppleMeasurementUnits", "-string", "Centimeters", None),

    # Finder
    ("NSGlobalDomain", "AppleShowAllExtensions", "-bool", True, "Finder"),
    ("com.apple.finder", "ShowPathbar", "-bool", True, "Finder"),
    ("com.apple.finder", "FXPreferredViewStyle", "-string", "Nlsv", "Finder"),
    ("com.apple.finder", "_FXSortFoldersFirst", "-bool", True, "Finder"),
    ("com.apple.finder", "FXDefaultSearchScope", "-string", "SCcf", "Finder"),
    ("com.apple.finder", "FXEnableExtensionChangeWarning", "-bool", False, "Finder"),
    ("com.apple.finder", "QuitMenuItem", "-bool", False, "Finder"),
    ("com.apple.finder", "CreateDesktop", "-bool", False, "Finder"),
    ("NSGlobalDomain", "com.apple.springing.enabled", "-bool", True, None),
    ("NSGlobalDomain", "com.apple.springing.delay", "-float", 0.0, None),
    ("com.apple.desktopservices", "DSDontWriteNetworkStores", "-bool", True, None),
    ("com.apple.desktopservices", "DSDontWriteUSBStores", "-bool", True, None),

    # Dock and Spaces
    ("com.apple.dock", "tilesize", "-int", 48, "Dock"),
    ("com.apple.dock", "minimize-to-application", "-bool", True, "Dock"),
    ("com.apple.dock", "enable-spring-load-actions-on-all-items", "-bool", True, "Dock"),
    ("com.apple.dock", "show-process-indicators", "-bool", True, "Dock"),
    ("com.apple.dock", "expose-animation-duration", "-float", 0.1, "Dock"),
    ("com.apple.dock", "expose-group-by-app", "-bool", False, "Dock"),
    ("com.apple.dock", "mru-spaces", "-bool", False, "Dock"),
    ("com.apple.spaces", "spans-displays", "-bool", False, None),
    # No AppleSpacesSwitchOnActivate here: it is the same checkbox as
    # com.apple.dock workspaces-auto-swoosh, which skhd-config keeps on because
    # its app hotkeys rely on switching. Setting it off made the two fight.
    ("com.apple.dock", "autohide-delay", "-float", 0.0, "Dock"),
    ("com.apple.dock", "autohide", "-bool", True, "Dock"),
    ("com.apple.dock", "showhidden", "-bool", True, "Dock"),
    ("com.apple.dock", "show-recents", "-bool", False, "Dock"),

    # apps
    ("com.apple.TextEdit", "RichText", "-int", 0, None),
    ("com.apple.TextEdit", "PlainTextEncoding", "-int", 4, None),
    ("com.apple.TextEdit", "PlainTextEncodingForWrite", "-int", 4, None),
    ("com.apple.DiskUtility", "DUDebugMenuEnabled", "-bool", True, None),
    ("com.apple.DiskUtility", "advanced-image-options", "-bool", True, None),
    ("com.apple.TimeMachine", "DoNotOfferNewDisksForBackup", "-bool", True, None),
    ("com.apple.Console", "DebugMenu", "-bool", True, None),
    ("com.apple.Console", "ShowDeveloperLogs", "-bool", True, None),
    ("com.apple.screencapture", "type", "-string", "png", "SystemUIServer"),
    ("com.apple.mail", "AddressesIncludeNameOnPasteboard", "-bool", False, None),
    ("com.apple.mail", "DisableInlineAttachmentViewing", "-bool", True, None),

    # Safari / WebKit
    ("com.apple.Safari", "IncludeDevelopMenu", "-bool", True, None),
    ("com.apple.Safari", "WebKitDeveloperExtrasEnabledPreferenceKey", "-bool", True, None),
    ("com.apple.Safari", "com.apple.Safari.ContentPageGroupIdentifier.WebKit2DeveloperExtrasEnabled", "-bool", True, None),
    ("NSGlobalDomain", "WebKitDeveloperExtras", "-bool", True, None),
]

# Settings that only exist per host; `ctx.defaults_write` has no -currentHost.
_HOST_DEFAULTS = [
    ("NSGlobalDomain", "com.apple.mouse.tapBehavior", "-int", 1),
    ("NSGlobalDomain", "AppleFontSmoothing", "-int", 0),
    ("com.apple.notificationcenterui", "dndMirroring", "-bool", True),
    ("com.apple.ImageCapture", "disableHotPlug", "-bool", True),
]

# pmset values per power source: -b battery, -c charger, as `pmset -g custom`
# prints them under "Battery Power" and "AC Power".
_PMSET = [
    ("-c", "displaysleep", "15"),
    ("-b", "displaysleep", "5"),
    ("-b", "sleep", "15"),
    ("-c", "sleep", "30"),
    ("-b", "hibernatemode", "3"),
    ("-c", "hibernatemode", "3"),
]

def _same(current, kind, want):
    if kind == "-bool":
        return current == ("1" if want else "0")
    if kind == "-float":
        return current != "" and float(current) == want
    return current == str(want)

def _shell_arg(value):
    if type(value) == "bool":
        return "true" if value else "false"
    return str(value)

def _quote(s):
    return "'" + s.replace("'", "'\\''") + "'"

def _read(ctx, args):
    r = ctx.run("defaults", args)
    return r.stdout.strip() if r.exit_code == 0 else ""

def _pmset_now(ctx):
    now = {"-b": {}, "-c": {}}
    source = None
    for line in ctx.run("pmset", ["-g", "custom"]).stdout.splitlines():
        if line.startswith("Battery Power"):
            source = "-b"
        elif line.startswith("AC Power"):
            source = "-c"
        elif source and line.strip():
            parts = line.split()
            now[source][parts[0]] = parts[-1]
    return now

def install(ctx):
    home = ctx.home
    changed = 0
    restart = {}

    # --- user defaults ---
    pending = []
    for domain, key, kind, want, app in _DEFAULTS:
        if not _same(_read(ctx, ["read", domain, key]), kind, want):
            pending.append((domain, key, kind, want, app))
    shot_dir = home + "/Pictures/Screenshots"
    if _read(ctx, ["read", "com.apple.screencapture", "location"]) != shot_dir:
        pending.append(("com.apple.screencapture", "location", "-string", shot_dir, "SystemUIServer"))

    if pending:
        # System Settings rewrites some of these keys from its own copy on quit.
        ctx.run("osascript", ["-e", 'tell application "System Settings" to quit'])
    for domain, key, kind, want, app in pending:
        ctx.defaults_write(domain, key, kind, want)
        changed += 1
        if app:
            restart[app] = True

    for domain, key, kind, want in _HOST_DEFAULTS:
        if not _same(_read(ctx, ["-currentHost", "read", domain, key]), kind, want):
            ctx.run("defaults", ["-currentHost", "write", domain, key, kind, _shell_arg(want)])
            changed += 1

    finder_plist = home + "/Library/Preferences/com.apple.finder.plist"
    for key in ["DesktopViewSettings", "FK_StandardViewSettings", "StandardViewSettings"]:
        path = ":" + key + ":IconViewSettings:showItemInfo"
        r = ctx.run("/usr/libexec/PlistBuddy", ["-c", "Print " + path, finder_plist])
        if r.exit_code == 0 and r.stdout.strip() == "true":
            continue
        verb = "Set " + path + " true" if r.exit_code == 0 else "Add " + path + " bool true"
        ctx.run("/usr/libexec/PlistBuddy", ["-c", verb, finder_plist])
        changed += 1
        restart["Finder"] = True

    if ctx.run("ls", ["-lOd", home + "/Library"]).stdout.find("hidden") >= 0:
        ctx.run("chflags", ["nohidden", home + "/Library"])
        changed += 1
    ctx.mkdir(shot_dir)
    never_index = home + "/workspace/.metadata_never_index"
    new_never_index = not ctx.file_exists(never_index)
    if new_never_index:
        ctx.mkdir(home + "/workspace")
        ctx.write_file(never_index, "")
        changed += 1

    # --- root settings, gathered so sudo asks once ---
    root = []
    name = ctx.env("MEOW_COMPUTER_NAME")
    if name and ctx.run("scutil", ["--get", "ComputerName"]).stdout.strip() != name:
        q = _quote(name)
        root.append("scutil --set ComputerName " + q)
        root.append("scutil --set HostName " + q)
        root.append("scutil --set LocalHostName " + q)
        root.append("defaults write /Library/Preferences/SystemConfiguration/com.apple.smb.server NetBIOSName -string " + q)

    # Keep /usr/sbin and /sbin: launchctl config replaces the GUI PATH wholesale,
    # and dropping them hides lsof, ifconfig, route etc. from apps launched by launchd.
    bp = ctx.run("brew", ["--prefix"]).stdout.strip()
    gui_path = bp + "/bin:" + bp + "/sbin:/usr/local/bin:/usr/local/sbin:/usr/bin:/bin:/usr/sbin:/sbin"
    if _read(ctx, ["read", "/private/var/db/com.apple.xpc.launchd/config/user.plist", "PathEnvironmentVariable"]) != gui_path:
        root.append("launchctl config user path " + _quote(gui_path))

    # Mute the startup chime. Apple silicon uses StartupMute; Intel uses SystemAudioVolume.
    arm = ctx.run("uname", ["-m"]).stdout.strip() == "arm64"
    if arm:
        if ctx.run("nvram", ["StartupMute"]).stdout.find("%01") < 0:
            root.append("nvram StartupMute=%01")
    else:
        r = ctx.run("nvram", ["SystemAudioVolume"])
        if r.exit_code != 0 or r.stdout.split("\t")[-1].strip() != "":
            root.append("nvram SystemAudioVolume=")

    pm = _pmset_now(ctx)
    for source, key, want in _PMSET:
        if pm[source].get(key) != want:
            root.append("pmset " + source + " " + key + " " + want)

    if ctx.run("sysctl", ["-n", "debug.lowpri_throttle_enabled"]).stdout.strip() != "0":
        root.append("sysctl debug.lowpri_throttle_enabled=0")
    if ctx.run("grep", ["-qF", "debug.lowpri_throttle_enabled", "/etc/sysctl.conf"]).exit_code != 0:
        root.append("echo debug.lowpri_throttle_enabled=0 >> /etc/sysctl.conf")

    if ctx.run("ls", ["-lOd", "/Volumes"]).stdout.find("hidden") >= 0:
        root.append("chflags nohidden /Volumes")
    if _read(ctx, ["read", "/Library/Preferences/com.apple.SpotlightServer.plist", "ExternalVolumesIgnore"]) != "1":
        root.append("defaults write /Library/Preferences/com.apple.SpotlightServer.plist ExternalVolumesIgnore -bool true")

    # Rebuilding the Spotlight index is slow, so only when ~/workspace was just excluded.
    if new_never_index:
        root.append("mdutil -E /")

    if arm and ctx.run("pkgutil", ["--pkg-info", "com.apple.pkg.RosettaUpdateAuto"]).exit_code != 0:
        root.append("softwareupdate --install-rosetta --agree-to-license")

    if root:
        ctx.log("macos-defaults: %d system settings need root; sudo asks once" % len(root))
        r = ctx.run("sudo", ["sh", "-c", " && ".join(root)], interactive = True)
        if r.exit_code != 0:
            fail("macos-defaults: the root settings failed: " + r.stderr)
        changed += len(root)

    if ctx.run("xcode-select", ["-p"]).exit_code != 0:
        ctx.log("macos-defaults: installing the Xcode Command Line Tools; finish the dialog macOS opens")
        ctx.run("xcode-select", ["--install"])

    for app in sorted(restart.keys()):
        ctx.run("killall", [app])

    if changed:
        ctx.log("macos-defaults: changed %d settings" % changed)
    else:
        ctx.log("macos-defaults: every setting already applied")

def upgrade(ctx):
    install(ctx)

def uninstall(ctx):
    ctx.log("macOS defaults cannot be reverted automatically — " +
            "run 'defaults delete' for each key manually")
