# Záložky kitty jako štítky: vlevo rovný okraj, vpravo ostrá šipka powerline, s číslem záložky.
#
#   █ 1: fish ▶ █ 2: nvim ▶ █ 3: btop ▶
#
# Každá záložka má svou barvu z palety motivu (modrá, purpurová, zelená, žlutá, azurová,
# červená, pak dokola), takže se mění s motivem Osaka. Aktivní záložka je plná barva
# s tmavým textem, neaktivní je tlumená s textem v té barvě.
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
PALETTE = ("color4", "color5", "color2", "color3", "color6", "color1")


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
    accent = _readable(getattr(opts, PALETTE[(index - 1) % len(PALETTE)]), draw_data.default_bg)
    if tab.is_active:
        tab_bg, tab_fg = accent, _rgb(opts.background)
    else:
        tab_bg, tab_fg = _rgb(opts.inactive_tab_background), accent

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

    # šipka vpravo a mezera k další záložce
    screen.cursor.fg = tab_bg
    screen.cursor.bg = bar_bg
    screen.draw(ARROW)
    if not is_last:
        screen.draw(" ")

    return screen.cursor.x
