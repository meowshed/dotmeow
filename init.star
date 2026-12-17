# init.star
#
# platform: all
# after:    (see below)
#
# The single dotmeow component — declares all shared dependencies
# and custom config components. No install hook needed; all work is
# done by dependencies and child components.
#
# Opt-in components live in components/ but are intentionally absent from the
# `after` list below, so they install only when a machine asks for them:
#
#   kubernetes — kubectl, kubectx, stern, helm, k9s
#                component("@dotmeow//components/kubernetes") in local.star

after = [
    # --- stdlib tools ---
    "@stdlib//components/terminal-browser",
    "@stdlib//components/brew",
    "@stdlib//components/mise",
    # modern-shell's components, listed instead of the bundle to leave out
    # zellij: Rex is the multiplexer. Keep in step with
    # @stdlib//bundles/modern-shell.
    "@stdlib//components/bash",
    "@stdlib//components/fish",
    "@stdlib//components/fish_bass",
    "@stdlib//components/fish_fzf",
    "@stdlib//components/fish_autopair",
    "@stdlib//components/fish_sponge",
    "@stdlib//components/starship",
    "@stdlib//components/zoxide",
    "@stdlib//components/openssh",
    "@stdlib//components/curl",
    "@stdlib//components/wget",
    "@stdlib//components/age",
    "@stdlib//components/gpg",
    "@stdlib//components/openssl",
    "@stdlib//components/mkcert",
    "@stdlib//components/fzf",
    "@stdlib//components/ripgrep",
    "@stdlib//components/fd",
    "@stdlib//components/bat",
    "@stdlib//components/eza",
    "@stdlib//components/glow",
    "@stdlib//components/dust",
    "@stdlib//components/duf",
    "@stdlib//components/btop",
    "@stdlib//components/jq",
    "@stdlib//components/yq",
    "@stdlib//components/dasel",
    "@stdlib//components/miller",
    "@stdlib//components/sd",
    "@stdlib//components/gum",
    "@stdlib//components/direnv",
    "@stdlib//components/tealdeer",
    "@stdlib//components/watchexec",
    "@stdlib//components/neovim",
    "@stdlib//bundles/modern-macos",
    "@stdlib//bundles/github",
    "@stdlib//components/displayplacer",
    "@stdlib//components/imagemagick",
    "@stdlib//components/ffmpeg",
    "@stdlib//components/vhs",
    "@stdlib//components/typora",
    "@stdlib//components/obsidian",
    "@stdlib//components/vscode",
    "@stdlib//components/docker_cli",
    "@stdlib//components/worktrunk",
    "@stdlib//components/hyperfine",
    "@stdlib//components/tokei",
    "@stdlib//components/procs",
    "@stdlib//components/xh",
    "@stdlib//components/pandoc",
    "@stdlib//components/ncdu",
    "@stdlib//components/drawio",
    "@stdlib//components/tree_sitter",
    "@stdlib//components/copilot_language_server",
    "@stdlib//components/antigravity-cli",
    "@stdlib//components/claude-desktop",
    "@stdlib//components/watch",

    # --- shell + file navigation ---
    "@stdlib//components/yazi",
    "@stdlib//components/usage",
    "@stdlib//components/jless",
    "@stdlib//components/hexyl",
    "@stdlib//components/ouch",
    "@stdlib//components/lnav",
    "@stdlib//components/duckdb",
    "@stdlib//components/mprocs",

    # --- version control ---
    "@stdlib//components/difftastic",
    "@stdlib//components/jj",

    # --- containers ---
    "@stdlib//components/lazydocker",
    "@stdlib//components/dive",

    # --- secrets ---
    "@stdlib//components/sops",

    # --- network + media ---
    "@stdlib//components/gping",
    "@stdlib//components/bandwhich",
    "@stdlib//components/yt_dlp",

    # --- screen recording ---
    "@stdlib//components/keycastr",

    # --- custom config components ---
    "claude-cli",
    "fish-config",
    "git-config",
    "jj-config",
    "editor-tools",
    "ssh-config",
    "gh-config",
    "meowvim",
    "rex-config",
    "starship-config",
    "bat-config",
    "antigravity-cli-config",
    "claude-code-config",
    "claude-desktop-config",
    "lazygit-config",
    "eza-config",
    "glow-config",
    "ripgrep-config",
    "btop-config",
    "tealdeer-config",
    "fzf-config",
    "macos-defaults",
    "capslock-control",
    "skhd-config",
]
