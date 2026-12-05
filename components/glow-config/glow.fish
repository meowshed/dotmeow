# ~/.config/fish/functions/glow.fish — managed by dotmeow glow-config.
# glow.yml names Catppuccin Mocha, so for a light macOS appearance
# (DOTMEOW_APPEARANCE, set by fish-config's 02-appearance.fish) this passes the
# Latte style that glow-config downloads. A --style you pass yourself wins.
function glow --wraps glow --description 'glow in the Catppuccin flavour of the appearance'
    if test "$DOTMEOW_APPEARANCE" = light
        and not contains -- -s $argv
        and not contains -- --style $argv
        command glow --style ~/.config/glow/catppuccin-latte.json $argv
    else
        command glow $argv
    end
end
