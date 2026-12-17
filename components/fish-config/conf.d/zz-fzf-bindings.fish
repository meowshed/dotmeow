# ~/.config/fish/conf.d/zz-fzf-bindings.fish
# Runs last (zz- prefix), after fzf.fish's own conf.d, the one fzf integration
# this setup loads. Git log lives on Alt+G to avoid editor and multiplexer
# leader chords. Ctrl+F and Ctrl+P stay fish's: in vi insert mode they accept
# the autosuggestion and recall history, so directory and process search go
# on Ctrl+Alt.

if status is-interactive; and functions -q fzf_configure_bindings
    fzf_configure_bindings \
        --history=ctrl-r \
        --variables=ctrl-v \
        --directory=ctrl-alt-f \
        --git_log=alt-g \
        --git_status=ctrl-g \
        --processes=ctrl-alt-p
end
