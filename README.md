# dotmeow

A [meowctl](https://github.com/meowshed/meowctl) registry module that provides a complete, opinionated macOS development environment.

## What it installs

Dotmeow is a single component (`dotmeow.star`) that declares dependencies on the entire meow stack:

- **Terminal:** Rex, which replaces Ghostty and tmux
- **Shell:** fish, starship, zoxide, fzf
- **Dev tools:** neovim, vscode, docker, worktrunk, gpg
- **CLI utilities:** bat, eza, ripgrep, fd, btop, dust, duf, sd, jq, yq, dasel, miller, hyperfine, tokei, procs, xh, pandoc, ncdu, tealdeer, navi, gum, watchexec, direnv
- **Security:** age, openssl, mkcert, openssh
- **Media:** imagemagick, ffmpeg, vhs
- **Productivity:** typora, obsidian, drawio
- **macOS extras:** hammerspoon, displayplacer
- **Config components:** fish-config, git-config, rex-config, starship-config, bat-config, and more custom configs
- **Opt-in components:** kubernetes, and tmux-config and ghostty-config for a machine that still uses tmux or Ghostty

## Usage

In your personal dotfiles `init.star`:

```python
component("@dotmeow//dotmeow")
```

Or add via CLI:

```sh
meowctl dep add dotmeow
meowctl apply
```

## Module structure

```
dotmeow.star    # the single component with all after= dependencies
components/     # custom config components (fish-config, git-config, etc.)
MODULE.meow     # module identity + registry deps (stdlib)
```

## Dependencies

| Module | Version | Purpose |
|--------|---------|---------|
| stdlib | 0.2.21 | Package managers, bundles, base tools, Rex |

## License

MIT
