# components/antigravity-cli-config
#
# platforms: ["macos", "linux"]
# after:     ["@stdlib//components/antigravity-cli"]
#
# Opinionated, secret-free user config for the Google Antigravity CLI (`agy`):
#   settings.json — merged into ~/.gemini/antigravity-cli/settings.json so
#                   machine-specific keys such as trustedWorkspaces and model
#                   selection are preserved. Its permissions.retire lists grants
#                   to take out of the merged file; it is not an agy key.
#   config.json   — merged into ~/.gemini/config/config.json to enable managed
#                   plugins (such as swarm) without dropping local toggles.
#   hooks.json    — merged into ~/.gemini/config/hooks.json so managed lifecycle
#                   hooks (such as Rex SessionStart) stay current without
#                   clobbering local hooks.
#   ../claude-code-config/CLAUDE.md
#                 — linked into ~/.gemini/config/AGENTS.md for global
#                   environment instructions (fish, Rex, Neovim).

platforms = ["macos", "linux"]
after = ["@stdlib//components/antigravity-cli"]

def _cli_dir(ctx):
    return ctx.home + "/.gemini/antigravity-cli"

def _config_dir(ctx):
    return ctx.home + "/.gemini/config"

def _settings_path(ctx):
    return _cli_dir(ctx) + "/settings.json"

def _config_path(ctx):
    return _config_dir(ctx) + "/config.json"

def _hooks_path(ctx):
    return _config_dir(ctx) + "/hooks.json"

def _agents_path(ctx):
    return _config_dir(ctx) + "/AGENTS.md"

def _read_json(ctx, path):
    if not ctx.file_exists(path):
        return {}
    raw = ctx.read_file(path).strip()
    return json.decode(raw) if raw else {}

def _merge_settings(ctx):
    managed = json.decode(ctx.read_file(ctx.component_dir + "/settings.json"))
    path = _settings_path(ctx)
    config = _read_json(ctx, path)

    perms = config.get("permissions", {})
    allow = list(perms.get("allow", []))
    # An entry an earlier version granted and this one takes back: merging only
    # adds, so without this a grant stays after it leaves settings.json.
    retired = managed.get("permissions", {}).get("retire", [])
    allow = [entry for entry in allow if entry not in retired]
    for entry in managed.get("permissions", {}).get("allow", []):
        if entry not in allow:
            allow.append(entry)
    perms["allow"] = allow
    config["permissions"] = perms

    ctx.mkdir(_cli_dir(ctx))
    ctx.write_file(path, json.indent(json.encode(config), indent = "  ") + "\n")

def _merge_config(ctx):
    managed = json.decode(ctx.read_file(ctx.component_dir + "/config.json"))
    path = _config_path(ctx)
    config = _read_json(ctx, path)

    plugins = config.get("plugins", {})
    for name, settings in managed.get("plugins", {}).items():
        existing = plugins.get(name, {})
        for key, value in settings.items():
            existing[key] = value
        plugins[name] = existing
    config["plugins"] = plugins

    ctx.mkdir(_config_dir(ctx))
    ctx.write_file(path, json.indent(json.encode(config), indent = "  ") + "\n")

def _merge_hooks(ctx):
    managed = json.decode(ctx.read_file(ctx.component_dir + "/hooks.json"))
    path = _hooks_path(ctx)
    hooks = _read_json(ctx, path)

    for name, spec in managed.items():
        hooks[name] = spec

    ctx.mkdir(_config_dir(ctx))
    ctx.write_file(path, json.indent(json.encode(hooks), indent = "  ") + "\n")

def install(ctx):
    _merge_settings(ctx)
    _merge_config(ctx)
    _merge_hooks(ctx)
    ctx.mkdir(_config_dir(ctx))
    # The same instructions Claude Code reads, from one file, so the two agents
    # can't drift apart.
    ctx.link_file("../claude-code-config/CLAUDE.md", _agents_path(ctx))
    ctx.log("antigravity-cli-config: merged settings.json, config.json and hooks.json, linked AGENTS.md")

def upgrade(ctx):
    install(ctx)

def verify(ctx):
    ok = True

    if not ctx.file_exists(_agents_path(ctx)):
        ctx.log("antigravity-cli-config: MISSING " + _agents_path(ctx))
        ok = False

    settings_path = _settings_path(ctx)
    if not ctx.file_exists(settings_path):
        ctx.log("antigravity-cli-config: MISSING " + settings_path)
        ok = False
    else:
        managed_settings = json.decode(ctx.read_file(ctx.component_dir + "/settings.json"))
        allow = _read_json(ctx, settings_path).get("permissions", {}).get("allow", [])
        for entry in managed_settings.get("permissions", {}).get("allow", []):
            if entry not in allow:
                ctx.log("antigravity-cli-config: MISSING permission " + entry)
                ok = False

    config_path = _config_path(ctx)
    if not ctx.file_exists(config_path):
        ctx.log("antigravity-cli-config: MISSING " + config_path)
        ok = False
    else:
        managed_config = json.decode(ctx.read_file(ctx.component_dir + "/config.json"))
        plugins = _read_json(ctx, config_path).get("plugins", {})
        for name, settings in managed_config.get("plugins", {}).items():
            existing = plugins.get(name, {})
            for key, value in settings.items():
                if existing.get(key) != value:
                    ctx.log("antigravity-cli-config: plugin %s.%s differs" % (name, key))
                    ok = False

    hooks_path = _hooks_path(ctx)
    if not ctx.file_exists(hooks_path):
        ctx.log("antigravity-cli-config: MISSING " + hooks_path)
        ok = False
    else:
        managed_hooks = json.decode(ctx.read_file(ctx.component_dir + "/hooks.json"))
        hooks = _read_json(ctx, hooks_path)
        for name, spec in managed_hooks.items():
            if hooks.get(name) != spec:
                ctx.log("antigravity-cli-config: hook %s differs" % name)
                ok = False

    if ok:
        ctx.log("antigravity-cli-config: OK")

def uninstall(ctx):
    ctx.remove_symlink(_agents_path(ctx))

    # settings.json, config.json and hooks.json hold per-machine user state
    # (such as trustedWorkspaces or local hooks); leave them in place.
    ctx.log("antigravity-cli-config: removed AGENTS.md symlink")
