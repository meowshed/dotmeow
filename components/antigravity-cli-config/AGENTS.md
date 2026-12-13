# Environment

- **Shell: fish.** Commands and snippets to run interactively go in fish syntax (`set -x VAR value`, `; and` / `; or`, `function … end`, `test` instead of `[[ ]]`). Scripts saved to files can be bash or sh with a shebang.
- **Terminal: Rex.** Work happens inside Rex. For long-running tasks (dev servers, watchers, log tails), suggest running them in a separate Rex tab or pane rather than blocking the session.
- **Editor: Neovim.** Prefer Neovim/Lua for editor setup and config rather than VS Code or other IDEs. Reference code as `path/to/file:line`.
