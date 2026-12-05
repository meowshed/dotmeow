# ~/.config/fish/functions/btop.fish — managed by dotmeow btop-config.
# btop reads its theme from its config only, so for a light macOS appearance
# (DOTMEOW_APPEARANCE, set by fish-config's 02-appearance.fish) this starts it
# with btop-latte.conf, which btop-config writes from btop.conf. A --config you
# pass yourself wins.
function btop --wraps btop --description 'btop in the Catppuccin flavour of the appearance'
    if test "$DOTMEOW_APPEARANCE" = light
        and not contains -- -c $argv
        and not contains -- --config $argv
        command btop --config ~/.config/btop/btop-latte.conf $argv
    else
        command btop $argv
    end
end
