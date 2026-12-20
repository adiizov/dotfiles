# fish — the shell Ghostty starts (see ../ghostty/config.ghostty).

fish_add_path --global ~/.local/bin

set --global --export EDITOR nano
set --global --export STARSHIP_CONFIG ~/dotfiles/starship/starship.toml

if status is-interactive
    # No "Welcome to fish" banner.
    set --global fish_greeting

    # Colors use the terminal's ANSI names, so they follow the Quickshell theme
    # (Ghostty's palette is written from it).
    set --global fish_color_command blue
    set --global fish_color_param normal
    set --global fish_color_quote yellow
    set --global fish_color_error red
    set --global fish_color_comment brblack
    set --global fish_color_autosuggestion brblack
    set --global fish_color_operator cyan
    set --global fish_color_redirection magenta
    set --global fish_color_end cyan
    set --global fish_color_valid_path --underline
    set --global fish_pager_color_prefix cyan --bold
    set --global fish_pager_color_progress brblack

    abbr --add g git
    abbr --add gs git status
    abbr --add gd git diff
    abbr --add gl git log --oneline --graph
    abbr --add ... cd ../..

    command -q starship; and starship init fish | source
end
