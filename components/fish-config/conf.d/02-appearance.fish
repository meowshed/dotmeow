# ~/.config/fish/conf.d/02-appearance.fish
# Tracks the macOS appearance, as Rex does with its Latte and Mocha themes, for
# the tools that can't detect it themselves.
#
# Sets DOTMEOW_APPEARANCE to dark or light at startup and before every prompt,
# and emits `dotmeow_appearance` when it changes, so a tool's own conf.d file
# can follow. A program started after the switch picks it up; one already
# running keeps its colours. `defaults` takes about 5 ms. Without it, on Linux,
# the appearance stays dark.
#
# Runs after 00-environment, whose `meowctl shell` sets EZA_CONFIG_DIR.
#
# Interactive shells only: a `fish -c` child inherits the exported variables
# from the shell that started it and has no prompt to follow a switch on.
status is-interactive; or return

function __dotmeow_appearance --on-event fish_prompt
    set -l mode dark
    if command -q defaults
        and not defaults read -g AppleInterfaceStyle >/dev/null 2>&1
        set mode light
    end
    test "$mode" = "$DOTMEOW_APPEARANCE"; and return

    set -gx DOTMEOW_APPEARANCE $mode
    if test $mode = light
        set -gx DELTA_FEATURES catppuccin-latte
        set -gx EZA_CONFIG_DIR ~/.config/eza/latte
    else
        set -gx DELTA_FEATURES catppuccin-mocha
        set -gx EZA_CONFIG_DIR ~/.config/eza
    end
    emit dotmeow_appearance $mode
end

__dotmeow_appearance
