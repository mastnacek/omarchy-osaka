# Záměrně prázdné: soubor se stejným jménem přebije /usr/share/fish/vendor_conf.d/mise-activate.fish.
# `mise activate fish` stálo na i5-2520M ~60 ms při startu fish a ~17 ms na každém promptu (mise hook-env).
# Nástroje mise fungují dál přes shimy (~/.local/share/mise/shims), které do PATH dává Omarchy.
# Chybí jen proměnné [env] z mise.toml ve složkách; kdyby byly potřeba, smaž tenhle soubor.
