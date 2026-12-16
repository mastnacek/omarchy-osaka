# Barvy zvýraznění fish z aktuálního motivu Omarchy (podle linkarzu-omarchy).
# Běží při každém startu fish, takže nový shell má vždy barvy právě nastaveného motivu.
# Soubor se čte jednou a bez dalších procesů (původní verze spouštěla 10× grep: ~28 ms na i5-2520M).

set -l theme_colors "$HOME/.local/state/omarchy/current/theme/colors.toml"
test -r "$theme_colors"; or return

# řádky `klíč = "#barva"` → globální proměnné __omarchy_c_<klíč>
for kv in (string replace -rf '^\s*(\w+)\s*=\s*"(#[0-9A-Fa-f]{6})".*' '$1 $2' <$theme_colors)
    set -g __omarchy_c_(string split -f1 ' ' $kv) (string split -f2 ' ' $kv)
end

function __omarchy_set --argument-names var key extra
    set -l v __omarchy_c_$key
    set -q $v; and set -g $var $$v $extra
end

__omarchy_set fish_color_normal foreground
__omarchy_set fish_color_command accent
__omarchy_set fish_color_param cyan
__omarchy_set fish_color_comment muted
__omarchy_set fish_color_error red
__omarchy_set fish_color_quote yellow
__omarchy_set fish_color_redirection magenta
__omarchy_set fish_color_operator magenta
__omarchy_set fish_color_escape cyan
__omarchy_set fish_color_autosuggestion muted
__omarchy_set fish_color_cwd blue
__omarchy_set fish_color_cwd_root red
__omarchy_set fish_color_valid_path cyan --underline
set -q __omarchy_c_selection; and set -g fish_color_search_match --background=$__omarchy_c_selection

functions -e __omarchy_set
set -e (set -n | string match '__omarchy_c_*')
