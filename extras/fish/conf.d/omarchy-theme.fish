# Example: mirror active Omarchy theme colors into fish syntax highlighting
# Copy to ~/.config/fish/conf.d/omarchy-theme.fish
# Runs at every fish start, so theme switches apply in new shells automatically.

set -l theme_colors "$HOME/.local/state/omarchy/current/theme/colors.toml"

if test -r "$theme_colors"
    function _omarchy_theme_color --argument-names file key
        set -l pattern "^"$key"[[:space:]]*="
        string replace -r '^[^=]+=\s*"([^"]+)".*$' '$1' (grep -m1 "$pattern" "$file")
    end

    set -l accent (_omarchy_theme_color "$theme_colors" accent)
    set -l foreground (_omarchy_theme_color "$theme_colors" foreground)
    set -l selection (_omarchy_theme_color "$theme_colors" selection)
    set -l red (_omarchy_theme_color "$theme_colors" red)
    set -l yellow (_omarchy_theme_color "$theme_colors" yellow)
    set -l green (_omarchy_theme_color "$theme_colors" green)
    set -l cyan (_omarchy_theme_color "$theme_colors" cyan)
    set -l blue (_omarchy_theme_color "$theme_colors" blue)
    set -l magenta (_omarchy_theme_color "$theme_colors" magenta)
    set -l muted (_omarchy_theme_color "$theme_colors" muted)

    test -n "$foreground"; and set -g fish_color_normal "$foreground"
    test -n "$accent"; and set -g fish_color_command "$accent"
    test -n "$cyan"; and set -g fish_color_param "$cyan"
    test -n "$muted"; and set -g fish_color_comment "$muted"
    test -n "$red"; and set -g fish_color_error "$red"
    test -n "$yellow"; and set -g fish_color_quote "$yellow"
    test -n "$magenta"; and set -g fish_color_redirection "$magenta"
    test -n "$magenta"; and set -g fish_color_operator "$magenta"
    test -n "$cyan"; and set -g fish_color_escape "$cyan"
    test -n "$muted"; and set -g fish_color_autosuggestion "$muted"
    test -n "$blue"; and set -g fish_color_cwd "$blue"
    test -n "$red"; and set -g fish_color_cwd_root "$red"
    test -n "$cyan"; and set -g fish_color_valid_path "$cyan --underline"
    test -n "$selection"; and set -g fish_color_search_match "--background=$selection"

    functions -e _omarchy_theme_color
end