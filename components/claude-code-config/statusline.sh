#!/usr/bin/env bash
# ~/.claude/statusline.sh — managed by dotmeow.
# Catppuccin status line for Claude Code, in the terminal palette's ANSI colours.
#
# Claude Code pipes a JSON session object on stdin and renders whatever this
# script prints to stdout as the status line. Segments: model · dir · git branch.
# Requires: jq (already a dotmeow dependency via the shell tooling).

input=$(cat)

if command -v jq >/dev/null 2>&1; then
  model=$(printf '%s' "$input" | jq -r '.model.display_name // "Claude"')
  dir=$(printf '%s' "$input" | jq -r '.workspace.current_dir // .cwd // empty')
else
  model="Claude"
  dir=""
fi
[ -z "$dir" ] && dir="$PWD"

# Home-relative display path.
disp=${dir/#$HOME/\~}

# Git branch + dirty flag (silent outside a repo). The flag looks at tracked
# files only, from the index's stat cache, and gives up after a second, so a
# large tree can't hold up every refresh. A repo with no commits shows none.
branch=$(git -C "$dir" branch --show-current 2>/dev/null)
dirty=""
if [ -n "$branch" ] && git -C "$dir" rev-parse -q --verify HEAD >/dev/null 2>&1; then
  limit=""
  command -v timeout >/dev/null 2>&1 && limit="timeout 1"  # coreutils; not in macOS
  changes=$($limit git -C "$dir" --no-optional-locks status --porcelain -uno --ignore-submodules 2>/dev/null | head -1)
  [ -n "$changes" ] && dirty="*"
fi

# ANSI colours, so they come from the terminal's palette: Catppuccin Latte or
# Mocha in Rex, following the macOS appearance.
c_mauve=$'\033[35m'   # magenta      — model
c_blue=$'\033[34m'    # blue         — path
c_green=$'\033[32m'   # green        — branch
c_peach=$'\033[33m'   # yellow       — dirty marker
c_over=$'\033[90m'    # bright black — separators
rst=$'\033[0m'

sep="${c_over} · ${rst}"
out="${c_mauve}󰚩 ${model}${rst}"
out+="${sep}${c_blue} ${disp}${rst}"
[ -n "$branch" ] && out+="${sep}${c_green} ${branch}${c_peach}${dirty}${rst}"

printf '%s' "$out"
