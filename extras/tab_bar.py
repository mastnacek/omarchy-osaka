# Záložky kitty jako stužky: vlevo výřez, vpravo ostrá šipka powerline.
#
#   ▶ fish ▶  ▶ nvim ▶  ▶ btop ▶
#
# Výřez vlevo je stejný znak jako šipka (U+E0B0), jen v barvě pozadí lišty na barvě
# záložky, takže to vypadá, jako by byl ze záložky vystřižený klín.
# Barvy bere kitty z motivu (active_tab_*, inactive_tab_*, tab_bar_background).
# Patří do ~/.config/kitty/tab_bar.py, v kitty.conf: tab_bar_style custom
# Když tady něco selže, kitty nakreslí záložky výchozím stylem a chybu zapíše do logu.

from kitty.fast_data_types import Screen
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb, draw_title

ARROW = "\ue0b0"  # nf powerline: plná šipka doprava
GAP = " "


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
    tab_bg = screen.cursor.bg
    tab_fg = screen.cursor.fg
    bar_bg = as_rgb(int(draw_data.default_bg))

    # výřez vlevo
    screen.cursor.fg = bar_bg
    screen.cursor.bg = tab_bg
    screen.draw(ARROW)

    # název
    screen.cursor.fg = tab_fg
    screen.draw(" ")
    room = max_tab_length - 4  # výřez, dvě mezery, šipka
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
        screen.draw(GAP)

    return screen.cursor.x
