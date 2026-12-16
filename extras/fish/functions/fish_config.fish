# fish_config z fish, jen bez načítání výchozího motivu při každém startu
# (`fish_config theme choose default --no-override` v zabudovaném config.fish, ~10 ms na i5-2520M).
# Barvy výchozího motivu nastavuje conf.d/omarchy-theme.fish. Jinak se fish_config chová jako dřív.
if not status get-file functions/fish_config.fish 2>/dev/null | source
    source $__fish_data_dir/functions/fish_config.fish
end
functions -c fish_config __fish_config_original

function fish_config --wraps __fish_config_original --description "Try fish's new color and prompt configuration"
    test "$argv" = "theme choose default --no-override"; and return 0
    __fish_config_original $argv
end
