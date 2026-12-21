# Barvy zvýraznění fish z aktuálního motivu Omarchy (podle linkarzu-omarchy).
# Běží při každém startu fish, takže nový shell má vždy barvy právě nastaveného motivu.
# Soubor se čte jednou a bez dalších procesů (původní verze spouštěla 10× grep: ~28 ms na i5-2520M).

# Zbytek výchozího motivu fish (barvy terminálu, takže se mění s motivem Omarchy). Fish ho jinak
# načítá při každém startu sám (`fish_config theme choose default`, ~10 ms); to přeskakuje
# functions/fish_config.fish a barvy jsou tady. Barvy z palety motivu níže je přepíšou.
set -g fish_color_normal normal
set -g fish_color_autosuggestion brblack
set -g fish_color_cancel -r
set -g fish_color_command normal
set -g fish_color_comment red
set -g fish_color_cwd green
set -g fish_color_cwd_root red
set -g fish_color_end green
set -g fish_color_error brred
set -g fish_color_escape brcyan
set -g fish_color_history_current --bold
set -g fish_color_host normal
set -g fish_color_host_remote yellow
set -g fish_color_operator brcyan
set -g fish_color_param cyan
set -g fish_color_quote yellow
set -g fish_color_redirection cyan --bold
set -g fish_color_search_match white --background=brblack --bold
set -g fish_color_selection white --background=brblack --bold
set -g fish_color_status red
set -g fish_color_user brgreen
set -g fish_color_valid_path --underline
set -g fish_pager_color_description yellow --italics
set -g fish_pager_color_prefix --bold --underline
set -g fish_pager_color_progress brwhite --background=cyan --bold
set -g fish_pager_color_selected_background -r

# eza (ls): motiv s vlastní složkou eza/ (theme.yml) ji má po `omarchy theme set` v aktuálním motivu;
# motiv bez ní = výchozí barvy eza (neexistující složka nevadí)
set -gx EZA_CONFIG_DIR "$HOME/.local/state/omarchy/current/theme/eza"

# Barvy z palety motivu. Funkce, aby si je při změně motivu načetl i už běžící fish (níže).
function __omarchy_theme_apply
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
    __omarchy_set fish_color_autosuggestion dark_foreground
    __omarchy_set fish_color_cwd blue
    __omarchy_set fish_color_cwd_root red
    __omarchy_set fish_color_valid_path cyan --underline
    set -q __omarchy_c_selection; and set -g fish_color_search_match --background=$__omarchy_c_selection

    functions -e __omarchy_set
    set -e (set -n | string match '__omarchy_c_*')
end
__omarchy_theme_apply

# Hook theme-set (osaka-auto/terminal-colors-hook) změní univerzální proměnnou __omarchy_theme_gen;
# fish ji rozešle všem běžícím shellům a ty si přenačtou barvy (jinak by držely starý motiv).
function __omarchy_theme_reload --on-variable __omarchy_theme_gen
    __omarchy_theme_apply
    commandline -f repaint 2>/dev/null
end
