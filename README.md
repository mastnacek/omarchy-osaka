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

## Kitty: kurzor, průhlednost a pohodlné psaní (`extras/kitty.conf`)

Načítá se z uživatelského `~/.config/kitty/kitty.conf` přes `include` (změny v repu platí hned,
nic se nekopíruje) a platí pro všechny motivy (motiv Omarchy nese barvy, chování terminálu ne):

```sh
echo "include $PWD/extras/kitty.conf" >> ~/.config/kitty/kitty.conf
ln -sf $PWD/extras/tab_bar.py ~/.config/kitty/tab_bar.py
ln -sf $PWD/extras/pass_keys.py ~/.config/kitty/pass_keys.py
```

- kurzor: tlustá čárka (3 pt), v klidu obyčejně bliká (1 s), při psaní svítí. Plynulé „dýchání“
  (`2.0 ease-in-out`) kreslí okno pořád dokola: na i5-2520M stálo v klidu ~15 % CPU Hyprlandu
- shell v kitty je fish (`shell /usr/bin/fish`)
- vestavěná stopa kurzoru v barvě kurzoru, jen při skocích (`cursor_trail_start_threshold 2`)
- průhledné pozadí 0.8; rozmazání tapety za kitty vypíná pravidlo Hyprlandu (`~/.config/hypr/hyprland.lua`):
  `o.window("^(kitty)$", { no_blur = true })`. Na slabším stroji (i5-2520M) to srazilo zátěž
  Hyprlandu z 15–25 % na ~2 % CPU.
- lišta záložek nahoře jako stužky: výřez vlevo, ostrá šipka vpravo, číslo záložky, každá záložka
  v jiné barvě z palety motivu (`extras/tab_bar.py` → `~/.config/kitty/tab_bar.py`, `tab_bar_style custom`)
- rozdělování okna a Ctrl+H/J/K/L mezi okny kitty i Neovimu (`extras/pass_keys.py` → `~/.config/kitty/`),
  Ctrl+Shift+I historie v Neovimu, 10 000 řádků historie
- ligatury se pod kurzorem rozpadnou, řádkování 115 %, myš se při psaní schová, kontrast WCAG AA

Plamenná stopa jako u linkarzu (`custom_shaders cursor-trail-blaze`) je v souboru zakomentovaná:
potřebuje `shader-slang` a na starším stroji prodlouží každý start kitty asi o 0,5 s.

## Fish (`extras/fish/`)

Fish jako shell v kitty (`shell /usr/bin/fish` v `extras/kitty.conf`), přihlašovací shell zůstává bash.

- `config.fish`: Starship, zoxide jako `cd`, fzf (Ctrl+R, Ctrl+T), proměnné z Omarchy bashe
- `conf.d/mise-activate.fish`: záměrně prázdný, přebije `mise activate` z balíčku mise
  (~60 ms při startu a ~17 ms na každém promptu); nástroje mise jedou přes shimy v PATH
- `conf.d/omarchy-theme.fish`: barvy zvýraznění z aktuálního motivu Omarchy (z linkarzu-omarchy)
- `conf.d/omarchy-aliases.fish`: aliasy z Omarchy bashe (`ls`/`lt` přes eza, `..`, `g`, `cx`, …)
- `conf.d/fedora-extras.fish`: zkratky git/uv/docker/claude, `cat`→bat, `find`→fd, `grep`→rg,
  `top`→btm, auto `.venv`, banner projektu při vstupu do repa, `fh` nápověda, `rf` reload
- `functions/`: `__project_banner` (figlet + emoji jazyka), `get_directory_icon` (emoji složky pro prompt),
  `mkcd`, `sysinfo`, `pysetup`, `pyt`
- `fish_plugins` (fisher): autopair.fish (párové závorky), done (upozornění na dlouhý příkaz),
  fzf.fish (Ctrl+R historie, Ctrl+Alt+F soubory, Ctrl+Alt+L git log, Ctrl+Alt+S git status),
  fish-abbreviation-tips (připomene zkratku)

Starship (`extras/starship.toml` → `~/.config/starship.toml`): dvouřádkový prompt z dotfiles-wsl
(`┌─ uživatel@stroj in 📁 cesta on 🌿 větev 📝 via 🦀 verze took ⏱️ at 🕐` / `└─ ❯`), barvy z terminálu,
takže se mění s motivem.

```sh
omarchy pkg add fish starship zoxide fzf eza bat fd ripgrep uv figlet bottom yazi
cp -r extras/fish/. ~/.config/fish/
cp extras/starship.toml ~/.config/starship.toml
fish -c 'curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source && fisher update'
```

## Barva kurzoru

Každý motiv má v `colors.toml` vlastní klíč `cursor_accent` (malinová z noční tapety v odstínu motivu:
Day `#b0286c`, Dawn `#dda1b1`, Dusk `#f5bde6`, Night `#ea7c90`). Omarchy klíč `cursor` vždy přepíše
na `bright_foreground`, proto motiv nese vlastní `kitty.conf`, vygenerovaný ze šablony Omarchy
skriptem `tools/gen-kitty` (stejné barvy, jen kurzor jiný). Po změně barev nebo aktualizaci Omarchy
ho spusť znovu. Tvar kurzoru (tenká čárka bez blikání jako linkarzu) je v `extras/kitty.conf`.

## Ikony v docku

Barvy ikon bere z motivu sada ikon Omarchy, ne motiv: `omarchy icons set Papercraft` (nebo `Arcade`)
kreslí ikony v barvách právě nastaveného motivu, takže se mění s Day/Dawn/Dusk/Night. Sada `Original`
nechává ikony aplikací beze změny.
