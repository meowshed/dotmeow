# dotmeow

A [meowctl](https://github.com/meowshed/meowctl) registry module that provides a complete, opinionated macOS development environment.

## What it installs

Dotmeow is a single component (`init.star`) that declares dependencies on the entire meow stack:

- **Terminal:** Rex
- **Shell:** fish, starship, zoxide, fzf
- **Dev tools:** neovim, vscode, docker, worktrunk, gpg, jj, Claude Code (native binary)
- **Editor tooling:** the language servers, formatters and linters meowvim configures (editor-tools)
- **CLI utilities:** bat, eza, ripgrep, fd, btop, dust, duf, sd, jq, yq, dasel, miller, hyperfine, tokei, procs, xh, pandoc, ncdu, tealdeer, gum, watchexec, direnv
- **Security:** age, openssl, mkcert, openssh
- **Media:** imagemagick, ffmpeg, vhs
- **Productivity:** typora, obsidian, drawio
- **macOS extras:** displayplacer, Maccy, Keka, Caffeine
- **Config components:** fish-config, git-config, jj-config, ssh-config, rex-config, starship-config, bat-config, and more custom configs
- **Opt-in components:** kubernetes

## Usage

In your personal dotfiles `init.star`:

```python
component("@dotmeow")
```

Or add via CLI:

```sh
meowctl dep add dotmeow
meowctl apply
```

## Module structure

```
init.star       # the single component with all after= dependencies
components/     # custom config components (fish-config, git-config, etc.)
MODULE.meow     # module identity + registry deps (stdlib)
```

## Dependencies

| Module | Version | Purpose |
|--------|---------|---------|
| stdlib | 0.2.26 | Package managers, bundles, base tools, Rex |

## License

MIT
