# Osaka – motivy podle denní doby

Čtyři motivy podle denní doby z palet a tapet [velin-herdr](https://github.com/mastnacek/velin-herdr):
stejná ulice ve dne, odpoledne, večer a v noci.

| Motiv | Paleta | Tapeta |
|---|---|---|
| Osaka Day | Solarized Light (světlý) | `day.jpg` |
| Osaka Dawn | Gruvbox, tmavý | `dawn.jpg` |
| Osaka Dusk | Catppuccin Macchiato, tmavý | `dusk.jpg` |
| Osaka Night | Osaka Jade, tmavý | `night.jpg` (MIT, viz `osaka-night/LICENSE-background.md`) |

Složky jsou symlinkované do `~/.config/omarchy/themes/osaka-*`.

## Auto podle slunce (`osaka-auto/`)

Stejné pravidlo jako Auto ve velin-herdr: nad -0,833° Day, pod -12° Night, mezi tím Dawn (ráno)
nebo Dusk (večer). Místo `OSAKA_LAT`/`OSAKA_LON`, výchozí Praha.

Ruční volbu pozná přes hook Omarchy `theme-set`, který běží po každé změně motivu (přepínač
Super+Ctrl+Shift+Space, `omarchy theme set`, …). Skript si před svým přepnutím poznamená, co nastavuje,
takže hook pozná, co bylo jeho a co tvoje:

- **ručně zvolený motiv Osaka** (třeba Day v noci) drží do další změny fáze, pak Auto pokračuje;
- **ručně zvolený jiný motiv** Auto vypne; zapne ho znovu výběr kteréhokoli motivu Osaka nebo `osaka-auto on`.

Časovač systemd kontroluje každých 5 minut (a po startu), stav je v `~/.local/state/osaka-auto.json`.

### Instalace

```sh
cd ~/Projects/omarchy/themes/osaka-auto
omarchy hook install theme-set theme-set-hook          # hlášení změn motivu
ln -sf $PWD/osaka-auto.{service,timer} ~/.config/systemd/user/
systemctl --user daemon-reload
systemctl --user enable --now osaka-auto.timer
ln -sf $PWD/osaka-auto ~/.local/bin/osaka-auto          # příkaz osaka-auto v PATH
osaka-auto on                                           # zapne Auto a hned nastaví motiv podle slunce
```

`osaka-auto status` ukáže stav, `osaka-auto off` Auto vypne, `osaka-auto --print` vypíše motiv podle slunce.
Odinstalace: `systemctl --user disable --now osaka-auto.timer`, smazat `~/.config/omarchy/hooks/theme-set.d/theme-set-hook`.
