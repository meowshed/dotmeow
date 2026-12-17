# ~/.config/fish/functions/wt.fish — managed by dotmeow fish-config.
# worktrunk's shell integration, loaded on first use: fish autoloads this file
# the first time `wt` runs, and the code `wt config shell init fish` prints
# replaces this function with one that can change the shell's directory, so
# `wt switch` lands in the worktree. Nothing runs at shell startup.
function wt --description 'worktrunk, with shell integration'
    command wt config shell init fish | source
    wt $argv
end
