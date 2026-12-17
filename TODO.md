# TODO

## Fish startup: cache `meowctl shell fish` output

`components/fish-config/conf.d/00-environment.fish` runs `meowctl shell fish | source` in
every interactive shell (every new pane, every split). That runs `meowctl hook shell`, so two
meowctl processes, then initialises mise, starship, zoxide, direnv and the others, and pipes
the result back to source. A non-interactive fish that inherited mise's shims on PATH
already skips it.

Mitigation: write the generated fish code to `~/.cache/meowctl/shell-init.fish` on first
run and source the file directly on subsequent shells. Invalidate the cache on meowctl
version bump or dotmeow update. The cache file could be regenerated in the background
after sourcing to keep it fresh without blocking startup.
