# ~/.config/fish/conf.d/00-environment.fish
# Core environment variables and PATH setup.
# Loaded before all other conf.d files.

# ---------------------------------------------------------------------------
# Locale
# ---------------------------------------------------------------------------
# LANG, not LC_ALL: LC_ALL overrides every category and any per-command
# LC_* setting, so `LC_COLLATE=C sort` would silently do nothing.
set -gx LANG en_US.UTF-8

# ---------------------------------------------------------------------------
# XDG base directories — set explicitly so tools use consistent paths.
# Fish only: GUI apps and launchd agents don't see these, and use each tool's
# own default, which for these three is the same path.
# ---------------------------------------------------------------------------
set -gx XDG_CONFIG_HOME $HOME/.config
set -gx XDG_DATA_HOME   $HOME/.local/share
set -gx XDG_CACHE_HOME  $HOME/.cache

# ---------------------------------------------------------------------------
# PATH — user-local binaries first
# ---------------------------------------------------------------------------
# -g, not the default universal scope: a universal entry outlives this line
# and stays in fish_variables after it is removed.
if test -d $HOME/.local/bin
    fish_add_path -g $HOME/.local/bin
end

# ---------------------------------------------------------------------------
# Homebrew
# ---------------------------------------------------------------------------
set -gx HOMEBREW_NO_ANALYTICS  1
set -gx HOMEBREW_NO_AUTO_UPDATE 1
set -gx HOMEBREW_NO_ENV_HINTS  1

# Homebrew's bin and sbin go first on PATH through stdlib brew's shell hook,
# which `meowctl shell fish` below runs.

# ---------------------------------------------------------------------------
# Disable greeting
# ---------------------------------------------------------------------------
set -g fish_greeting

# ---------------------------------------------------------------------------
# Shell hooks — activate mise and other tools early so they are on PATH
# before subsequent conf.d files execute.
#
# `meowctl hook shell` picks the target shell from $SHELL, not from the fish
# we are running in. In panes a multiplexer restores (and other non-login
# contexts) $SHELL can be stale — a previous login shell, or empty — which
# makes the hook emit zsh/bash syntax that silently fails to `source` in fish,
# so starship/zoxide/direnv never initialise. Pin $SHELL to the running fish
# first so the hook always emits fish.
# ---------------------------------------------------------------------------
set -gx SHELL (status fish-path)

# A fish that isn't interactive and already has mise's shims on PATH inherited
# its environment from a shell that ran the hook, such as an fzf preview, nvim's
# :! or a lazygit command, all of which run `$SHELL -c`. Running the hook again
# there costs two meowctl processes and six tool inits per call for nothing.
if status is-interactive; or not contains $HOME/.local/share/mise/shims $PATH
    meowctl shell fish | source
end

# ---------------------------------------------------------------------------
# Pager — less for general paging, bat for man pages. After the hook, which
# puts mise's bat on PATH. PAGER stays less: bat-config's --style adds line
# numbers and a STDIN header to every paged program, such as gh and psql.
# ---------------------------------------------------------------------------
set -gx PAGER less
if command -q bat
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
end

# less flags: ANSI passthrough, quit-if-one-screen, mouse scroll
set -gx LESS "-RF --mouse"
