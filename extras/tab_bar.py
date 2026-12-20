# Záložky kitty jako u linkarzu (github.com/linkarzu/dotfiles-latest, kitty/tab_bar.py):
# výchozí powerline, aktivní záložka je jediný barevný tvar, neaktivní splývají s lištou.
#
#    nvim   fish ▶ btop 
#
# Aktivní záložka: tmavý odstín akcentu (selection z colors.toml) a světlý text. Neaktivní mají
# pozadí terminálu (tab_bar_background se nenastavuje), takže jsou jen text na průhledné liště.
# Šipka před aktivní záložkou je nakreslená obráceně (U+E0D7, kitty ji kreslí na pixel přesně),
# aktivní záložka tak začíná průhledným zubem. Šipku za poslední neaktivní záložkou zakryje mezera.
# Před první záložkou je box s názvem (datum a čas) v color4. Barvy dělá tools/gen-kitty; v kitty.conf musí být: tab_bar_style custom
# Patří do ~/.config/kitty/tab_bar.py. Když tady něco selže, kitty nakreslí záložky výchozím stylem.

import time

from kitty.boss import get_boss
from kitty.fast_data_types import Screen, add_timer, get_options
from kitty.tab_bar import DrawData, ExtraData, TabBarData, as_rgb, draw_tab_with_powerline, powerline_symbols
from kitty.utils import color_as_int


# Box před první záložkou ukazuje jméno kitty session (když nějaká běží) a datum a čas (14.12. 20:51). Kitty lištu sama nepřekresluje, proto
# časovač jednou za 15 s označí lišty všech oken za změněné. Spustí se při prvním kreslení.
timer = {"on": False}


def tick(timer_id=None) -> None:
    try:
        for tm in get_boss().os_window_map.values():
            tm.mark_tab_bar_dirty()
    except Exception:
        pass


def session_name(os_window_id: int) -> str:
    try:
        tab = get_boss().os_window_map[os_window_id].active_tab
        return tab.active_session_name or tab.created_in_session_name or ""
    except Exception:
        return ""


def box_text(os_window_id: int) -> str:
    if not timer["on"]:
        timer["on"] = True
        add_timer(tick, 15.0, True)
    now = time.strftime("%-d.%-m. %H:%M")
    name = session_name(os_window_id)
    return f"{name}  {now}" if name else now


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
    # Box s názvem před první záložkou (jako u linkarzua): pozadí color4, text v barvě terminálu,
    # za ním šipka do první záložky. draw_tab_with_powerline otevře jen záložku od sloupce 0, proto
    # první záložku otevírám tady šipkou a mezerou
    if index == 1:
        orig = (screen.cursor.fg, screen.cursor.bg, screen.cursor.bold, screen.cursor.italic)
        tab_bg = orig[1]
        box_bg = as_rgb(color_as_int(get_options().color4))
        screen.cursor.fg = as_rgb(color_as_int(draw_data.default_bg))
        screen.cursor.bg = box_bg
        screen.cursor.bold = True
        screen.cursor.italic = False
        screen.draw(f" {box_text(draw_data.os_window_id)} ")
        screen.cursor.bold = False
        screen.cursor.fg = box_bg
        screen.cursor.bg = tab_bg
        screen.draw(powerline_symbols.get(draw_data.powerline_style, ("\ue0b0", ""))[0])
        screen.draw(" ")
        screen.cursor.fg, screen.cursor.bg, screen.cursor.bold, screen.cursor.italic = orig
        # box se nepočítá do maximální délky první záložky
        before = screen.cursor.x

    end = draw_tab_with_powerline(
        draw_data, screen, tab, before, max_tab_length, index, is_last, extra_data
    )
    if tab.is_active:
        return end
    default_bg = as_rgb(color_as_int(draw_data.default_bg))
    if extra_data.next_tab is None:
        # poslední záložka: šipku zakrýt
        screen.cursor.x = end - 1
        screen.cursor.bg = default_bg
        screen.draw(" ")
    elif extra_data.next_tab.is_active:
        # šipka v barvě aktivní záložky obráceně, ta pak začíná průhledným zubem; mezeru, kterou
        # kitty dává za oddělovač (odsazení titulku aktivní záložky), dokreslit v jejím pozadí
        next_tab_bg = as_rgb(draw_data.tab_bg(extra_data.next_tab))
        screen.cursor.x = end - 1
        screen.cursor.fg = next_tab_bg
        screen.cursor.bg = default_bg
        screen.draw("\ue0d7")
        if end < screen.columns:
            screen.cursor.bg = next_tab_bg
            screen.draw(" ")
    return end
