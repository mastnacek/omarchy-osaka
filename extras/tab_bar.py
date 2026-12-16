# Záložky kitty jako stužky: vlevo výřez, vpravo ostrá šipka powerline, s číslem záložky.
#
#   ▶ 1: fish ▶  ▶ 2: nvim ▶  ▶ 3: btop ▶
#
# Každá záložka má svou barvu z palety motivu (modrá, purpurová, zelená, žlutá, azurová,
# červená, pak dokola), takže se mění s motivem Osaka. Aktivní záložka je plná barva
# s tmavým textem, neaktivní je tlumená s textem v té barvě.
# Výřez vlevo je stejný znak jako šipka (U+E0B0), jen v barvě pozadí lišty.
# Patří do ~/.config/kitty/tab_bar.py, v kitty.conf: tab_bar_style custom
# Když tady něco selže, kitty nakreslí záložky výchozím stylem a chybu zapíše do logu.

from kitty.fast_data_types import Screen, get_options
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb, draw_title
from kitty.utils import color_as_int

ARROW = "\ue0b0"  # nf powerline: plná šipka doprava
PALETTE = ("color4", "color5", "color2", "color3", "color6", "color1")


def _rgb(color) -> int:
    return as_rgb(color_as_int(color))


def draw_tab(
    draw_data: DrawData,
    screen: Screen,
    tab: TabBarData,
    before: int,
    max_tab_length: int,
    index: int,
    is_last: bool,
    extra_data: ExtraData,
) -> int:
    opts = get_options()
    bar_bg = as_rgb(int(draw_data.default_bg))
    accent = _rgb(getattr(opts, PALETTE[(index - 1) % len(PALETTE)]))
    if tab.is_active:
        tab_bg, tab_fg = accent, _rgb(opts.background)
    else:
        tab_bg, tab_fg = _rgb(opts.inactive_tab_background), accent

    # výřez vlevo
    screen.cursor.fg = bar_bg
    screen.cursor.bg = tab_bg
    screen.draw(ARROW)

    # číslo a název
    screen.cursor.fg = tab_fg
    screen.draw(f" {index}: ")
    room = max_tab_length - len(str(index)) - 6  # výřez, mezery, číslo, šipka
    if room < 2:
        screen.draw("…")
    else:
        start = screen.cursor.x
        draw_title(draw_data, screen, tab, index, room)
        if screen.cursor.x - start > room:
            screen.cursor.x = start + room - 1
            screen.draw("…")
    screen.cursor.fg = tab_fg
    screen.cursor.bg = tab_bg
    screen.draw(" ")

    # šipka vpravo a mezera k další záložce
    screen.cursor.fg = tab_bg
    screen.cursor.bg = bar_bg
    screen.draw(ARROW)
    if not is_last:
        screen.draw(" ")

    return screen.cursor.x
