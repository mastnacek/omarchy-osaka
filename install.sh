#!/bin/bash
# Nainstaluje Osaku do domovské složky: symlinky do repa (změny v repu platí hned), časovač
# osaka-auto, hook Omarchy, include v kitty a pravidlo Hyprlandu. Dá se spustit opakovaně.
# Existující soubor, který není symlink, se přesune do ~/.local/state/osaka-install/<čas>/
# (ne vedle originálu: záloha hooku v theme-set.d by se jinak spouštěla taky).
set -euo pipefail

REPO=$(cd "$(dirname "$0")" && pwd)
BACKUP="$HOME/.local/state/osaka-install/$(date +%Y%m%d-%H%M%S)"

link() { # link <zdroj v repu> <cíl>
  local src=$1 dst=$2
  mkdir -p "$(dirname "$dst")"
  if [[ -e $dst && ! -L $dst ]]; then
    mkdir -p "$BACKUP$(dirname "${dst#$HOME}")"
    mv "$dst" "$BACKUP${dst#$HOME}"
    echo "  záloha: $BACKUP${dst#$HOME}"
  fi
  ln -sfn "$src" "$dst"
  echo "  $dst → $src"
}

add_line() { # add_line <soubor> <řádek> <vzor>: přidá řádek na konec, pokud v souboru není vzor
  local file=$1 line=$2 pattern=$3
  grep -qE "$pattern" "$file" 2>/dev/null || { printf '\n%s\n' "$line" >>"$file"; echo "  $file += $line"; }
}

echo "Motivy"
for t in day dawn dusk night; do link "$REPO/osaka-$t" "$HOME/.config/omarchy/themes/osaka-$t"; done

echo "Auto podle slunce"
link "$REPO/osaka-auto/osaka-auto" "$HOME/.local/bin/osaka-auto"
link "$REPO/osaka-auto/osaka-auto" "$HOME/.local/bin/osaka"   # krátký příkaz: osaka help, osaka status
link "$REPO/osaka-auto/theme-set-hook" "$HOME/.config/omarchy/hooks/theme-set.d/theme-set-hook"
link "$REPO/osaka-auto/terminal-colors-hook" "$HOME/.config/omarchy/hooks/theme-set.d/20-terminal-colors"
link "$REPO/osaka-auto/post-update-hook" "$HOME/.config/omarchy/hooks/post-update.d/osaka-kitty"
for u in osaka-auto.service osaka-auto.timer; do link "$REPO/osaka-auto/$u" "$HOME/.config/systemd/user/$u"; done
systemctl --user daemon-reload
systemctl --user enable --now osaka-auto.timer

echo "Kitty"
link "$REPO/extras/tab_bar.py" "$HOME/.config/kitty/tab_bar.py"
link "$REPO/extras/pass_keys.py" "$HOME/.config/kitty/pass_keys.py"
link "$REPO/extras/sessions" "$HOME/.config/kitty/sessions"
link "$REPO/extras/scripts" "$HOME/.config/kitty/scripts"
add_line "$HOME/.config/kitty/kitty.conf" "include $REPO/extras/kitty.conf" '^include .*/extras/kitty\.conf$'

echo "Hyprland"
link "$REPO/extras/hypr/osaka.lua" "$HOME/.config/hypr/osaka.lua"
add_line "$HOME/.config/hypr/hyprland.lua" 'require("hypr.osaka")' '^require\("hypr\.osaka"\)'

echo "Starship a fish"
link "$REPO/extras/starship.toml" "$HOME/.config/starship.toml"
cd "$REPO/extras/fish"
for f in config.fish fish_plugins conf.d/*.fish functions/*.fish; do link "$REPO/extras/fish/$f" "$HOME/.config/fish/$f"; done

cat <<EOF

Hotovo. Ještě ručně, podle potřeby:
  omarchy pkg add fish starship zoxide fzf eza bat fd ripgrep uv figlet bottom yazi ttf-jetbrains-mono v4l-utils
  fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update'
  osaka-auto on        # zapne Auto a hned nastaví motiv podle slunce
  osaka help           # nápověda k přepínači
  hyprctl reload       # pravidlo Hyprlandu
EOF
