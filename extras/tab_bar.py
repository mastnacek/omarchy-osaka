# Záložky kitty jako navazující powerline: vlevo rovný okraj, mezi záložkami šipka, jejíž pozadí
# je už další záložka (bez mezery), za poslední šipka do lišty. Mezi dvěma neaktivními tenká šipka.
#
#   █ 1: fish ▶ 2: nvim  3: btop 
#
# Jednotné barvy z motivu: aktivní záložka plná modrá (color4) s tmavým textem, neaktivní
# inactive_tab_background / inactive_tab_foreground. Mění se tak s motivem Osaka.
# Barva záložky se předem dorovná na kontrast 4.5:1 vůči liště (text_fg_override_threshold
# v kitty.conf): jinak by kitty přebarvila jen šipku (je to znak), ne tělo záložky (pozadí),
# a šipka by měla jinou barvu (Osaka Day: modrá 3.4:1 na béžové liště).
# Patří do ~/.config/kitty/tab_bar.py, v kitty.conf: tab_bar_style custom
# Když tady něco selže, kitty nakreslí záložky výchozím stylem a chybu zapíše do logu.

import colorsys

from kitty.fast_data_types import Screen, get_options
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb, draw_title
from kitty.utils import color_as_int

ARROW = "\ue0b0"  # nf powerline: plná šipka doprava
THIN = "\ue0b1"   # tenká šipka mezi dvěma záložkami stejné barvy


MIN_CONTRAST = 4.6  # o chlup víc než 4.5 ratio v kitty.conf, ať kitty šipku nepřebarví


def _rgb(color) -> int:
    return as_rgb(color_as_int(color))


def _channels(c) -> tuple:
    return (c.red / 255, c.green / 255, c.blue / 255)


def _luminance(rgb) -> float:
    f = lambda v: v / 12.92 if v <= 0.03928 else ((v + 0.055) / 1.055) ** 2.4
    r, g, b = (f(v) for v in rgb)
    return 0.2126 * r + 0.7152 * g + 0.0722 * b


def _contrast(a, b) -> float:
    la, lb = _luminance(a), _luminance(b)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)


def _readable(color, against) -> int:
    """Barva záložky ztmavená (na světlé liště) nebo zesvětlená (na tmavé), až má kontrast MIN_CONTRAST."""
    rgb, bg = _channels(color), _channels(against)
    if _contrast(rgb, bg) >= MIN_CONTRAST:
        return _rgb(color)
    h, l, s = colorsys.rgb_to_hls(*rgb)
    step = -0.01 if _luminance(bg) > 0.18 else 0.01
    while 0.0 < l < 1.0 and _contrast(colorsys.hls_to_rgb(h, l, s), bg) < MIN_CONTRAST:
        l = min(1.0, max(0.0, l + step))
    r, g, b = (round(v * 255) for v in colorsys.hls_to_rgb(h, l, s))
    return as_rgb((r << 16) | (g << 8) | b)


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
    accent = _readable(opts.color4, draw_data.default_bg)

    def colors(t):
        if t.is_active:
            return accent, _rgb(opts.background)
        return _rgb(opts.inactive_tab_background), _rgb(opts.inactive_tab_foreground)

    tab_bg, tab_fg = colors(tab)
    nxt = extra_data.next_tab
    next_bg = colors(nxt)[0] if nxt else bar_bg

    # číslo a název (vlevo rovný okraj, bez výřezu)
    screen.cursor.fg = tab_fg
    screen.cursor.bg = tab_bg
    screen.draw(f" {index}: ")
    room = max_tab_length - len(str(index)) - 5  # mezery, číslo, dvojtečka, šipka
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

    # šipka vpravo: pozadí je už další záložka (navazuje), za poslední lišta. Neaktivní záložka
    # a lišta mají malý kontrast, kitty by plnou šipku přebarvila (text_fg_override_threshold):
    # poslední neaktivní proto končí tenkou šipkou v barvě textu.
    if next_bg == tab_bg or (not nxt and not tab.is_active):
        screen.cursor.fg = tab_fg
        screen.cursor.bg = tab_bg
        screen.draw(THIN)
    else:
        screen.cursor.fg = tab_bg
        screen.cursor.bg = next_bg
        screen.draw(ARROW)

    return screen.cursor.x
