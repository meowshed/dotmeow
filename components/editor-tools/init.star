# components/editor-tools.star
#
# platform: all
# after:    (see below)
#
# Language servers, formatters and linters that meowvim configures, installed
# globally through mise so they work in every directory.
#
# Without a global version, a tool that only some projects pin leaves its
# shim on PATH and fails everywhere else with "No version is set for shim".
# meowvim's `vim.fn.executable()` check passes on the shim, so lua_ls or
# stylua starts and fails, for ~/.config/rex/init.lua and any script outside
# those projects. A project's own mise.toml still wins inside it.
#
# Go and Python tools come with their language: dotfiles' go-development and
# python-development bundles.

after = [
    "@stdlib//components/mise",
    "@stdlib//components/node",
    "@stdlib//components/lua_language_server",
    "@stdlib//components/stylua",
    "@stdlib//bundles/shell-development",
]

# (mise tool, binary to verify)
_TOOLS = [
    ("marksman", "marksman"),
    ("markdownlint-cli2", "markdownlint-cli2"),
    ("prettier", "prettier"),
    ("npm:@fsouza/prettierd", "prettierd"),
    ("npm:bash-language-server", "bash-language-server"),
    ("npm:typescript", "tsc"),
    ("npm:typescript-language-server", "typescript-language-server"),
    ("npm:vscode-langservers-extracted", "vscode-json-language-server"),
    ("npm:yaml-language-server", "yaml-language-server"),
]

def _activate_shims(ctx):
    home = ctx.env("HOME")
    if home:
        ctx.add_path(home + "/.local/share/mise/shims")

def install(ctx):
    _activate_shims(ctx)
    for tool, _ in _TOOLS:
        pkg(manager = "mise", name = tool, version = "latest")

def verify(ctx):
    _activate_shims(ctx)
    # Presence only: a language server may wait on stdin instead of
    # answering --version.
    for _, binary in _TOOLS:
        if not ctx.which(binary):
            fail("editor-tools: MISSING " + binary)

def upgrade(ctx):
    _activate_shims(ctx)
    for tool, _ in _TOOLS:
        uppkg(manager = "mise", name = tool)

def uninstall(ctx):
    _activate_shims(ctx)
    for tool, _ in _TOOLS:
        unpkg(manager = "mise", name = tool)
