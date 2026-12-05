if status is-interactive
    set -gx EDITOR nvim

    set fish_greeting ''

    # path
    fish_add_path -g $HOME/.local/bin

    # vim mode
    set -g fish_key_bindings fish_vi_key_bindings
    set fish_cursor_default block
    set fish_cursor_insert line
    set fish_cursor_replace_one underscore
    set fish_cursor_replace underscore
    set fish_cursor_external line
    set fish_cursor_visual block

    # alias
    alias c="clear"
    alias n="fastfetch"
    alias ra="yy"
    alias td="tldr"
    alias tk='tokei'
    alias lg="lazygit"
    alias nv="nvim"
    alias tb="toolbox"

    if type -q bat
        functions -e cat
        alias cat='bat'
    end

    if type -q eza
        functions -e ls
        alias ls='eza --color=always --icons=always'
    end

    if test "$TERM" = xterm-kitty
        alias icat='kitty +kitten icat'
        alias ssh='kitty +kitten ssh'
        alias diff='kitty +kitten diff'
    end

    # starship
    starship init fish | source

    # zoxide
    zoxide init fish --cmd j | source

    # Set theme
    source $HOME/.config/fish/themes/default.fish
end
