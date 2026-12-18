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

## Instalace

```sh
git clone https://github.com/mastnacek/omarchy-osaka ~/Projects/omarchy/themes
~/Projects/omarchy/themes/install.sh
```

`install.sh` všechno nalinkuje symlinky do repa (změny v repu platí hned), zapne časovač osaka-auto
a hooky Omarchy (`theme-set`, `post-update`), přidá `include` do `~/.config/kitty/kitty.conf` a `require("hypr.osaka")`
do `~/.config/hypr/hyprland.lua`. Dá se spustit opakovaně. Soubory, které už existují a nejsou
symlink, přesune do `~/.local/state/osaka-install/<čas>/`. Balíčky, pluginy fish a `osaka-auto on`
vypíše na konci jako další kroky.

## Auto podle slunce (`osaka-auto/`)

Stejné pravidlo jako Auto ve velin-herdr: nad -0,833° Day, pod -12° Night, mezi tím Dawn (ráno)
nebo Dusk (večer). Místo `OSAKA_LAT`/`OSAKA_LON`, výchozí Praha.

Ruční volbu pozná přes hook Omarchy `theme-set`, který běží po každé změně motivu (přepínač
Super+Ctrl+Shift+Space, `omarchy theme set`, …). Skript si před svým přepnutím poznamená, co nastavuje,
takže hook pozná, co bylo jeho a co tvoje:

- **ručně zvolený motiv Osaka** (třeba Day v noci) drží do další změny fáze, pak Auto pokračuje;
- **ručně zvolený jiný motiv** Auto vypne; zapne ho znovu výběr kteréhokoli motivu Osaka nebo `osaka-auto on`.

**Okamžité zapnutí Auto** (zruší i ruční volbu a hned nastaví motiv podle slunce):
- položka **Osaka Auto** ve výběru motivů (Super+Ctrl+Shift+Space): `~/.config/omarchy/themes/osaka-auto`
  je symlink na motiv, který teď platí (přesměruje ho každá kontrola), takže náhled sedí; po výběru
  ho hook `theme-set` hned přepne na skutečný `osaka-<fáze>`;
- `osaka on`, nebo `osaka-auto` spuštěné ručně z terminálu. Časovač (vstup `/dev/null`) jen kontroluje
  a ruční volbu respektuje.

Ruční volba vydrží nejvýš 20 hodin, takže ji nepodrží uspání přes celý den až do stejné fáze.

**Noční světlo.** Motivy ladí s oblohou (teplé svítání, modrá hodinka za soumraku), o modré světlo
večer se proto stará noční světlo Omarchy (`hyprsunset`) pro celou obrazovku: Day a Dawn vypnuté
(ráno modrá pomáhá probudit se), po západu slunce (Dusk, Night) 3000 K. Mění se jen při změně fáze a při
`osaka on`; ruční `omarchy toggle nightlight` tak vydrží do další fáze. Nechat ho na pokoji:
`OSAKA_NIGHTLIGHT=off` (pro časovač přes `systemctl --user edit osaka-auto.service`).

**Místo.** Fáze se počítají ze souřadnic, výchozí je Praha. Vlastní místo patří do
`~/.config/osaka-auto/place.conf` (mimo repozitář, platí pro časovač i terminál):

```
OSAKA_LAT=50.08
OSAKA_LON=14.44
```

**Motiv a noční světlo podle světla v místnosti.** Má-li zařízení kameru (`v4l2-ctl --info`: Video Capture),
poslouží jako světelné čidlo a měří při každé kontrole časovače; bez kamery platí jen slunce.
`osaka svetlo` změří hned, `osaka svetlo zap|vyp` rozhodne ručně (přednost před rozpoznáním kamery).
Místnost řídí motiv oběma směry; noční světlo po západu slunce řídí jen slunce:

| Místnost | Ve dne (slunce Day/Dawn) | Večer (slunce Dusk/Night) |
| --- | --- | --- |
| světlo (okno, lampa) | Day, noční světlo vypnuté | Day, 3000 K |
| šero | Dawn, vypnuté | Dusk, 3000 K |
| tma | Night, 3000 K | Night, 3000 K |

Večer s rozsvíceno tak motiv ladí s místností, ale teplota barev je po západu slunce vždy 3000 K:
modrá z obrazovky po setmění tlumí melatonin i v rozsvícené místnosti. V motivu Night je navíc
gama 80 % (`hyprctl hyprsunset gamma`): obraz se ztlumí, podsvícení displeje zůstane, jak je.

**Jas displeje podle motivu:** Day 100 %, Dawn a Dusk 30 %, Night 60 % (`omarchy brightness display`).
Nastaví se jen při změně motivu, takže ruční úprava widgetem v liště platí do další změny.
Vypnout: `OSAKA_BRIGHTNESS=off`.

Měření trvá ~4 s (kontrolka kamery svítí),
čte přímo přes V4L2 v rozlišení 160×120 (`v4l2-ctl` z `v4l-utils`, ~0,1 s procesoru, při automatice ~0,2 % jádra),
snímky se neukládají, z obrazu se spočítá jen průměrný jas a podíl černých a přepálených bodů.
Měření platí 5 min (obsazená kamera = zpět podle slunce). Kamera nemá ruční expozici, takže rozliší
spolehlivě tři stavy (kalibrace: den obraz 106–157 s přepálenými body, kapesník 38–74, prst 0–22; tma pod 30; šero pod 110, i se světlým oknem v záběru, je-li aspoň 25 % černých bodů). Před každým měřením nastaví kameře stejné hodnoty obrazu (jas 19, kontrast 9, gama 100, kompenzace protisvětla 1, síť 50 Hz proti blikání pod lampou), se kterými je kalibrace dělaná, aby je jiná aplikace nebo odpojení kamery nerozhodilo.

Časovač systemd kontroluje každou minutu podle hodin (`OnCalendar`, po probuzení z uspání hned)
a po startu, stav je v `~/.local/state/osaka-auto.json`. Instaluje ho `install.sh`, pak `osaka-auto on`.

Jiné místo než Praha: časovač nevidí proměnné ze shellu, nastav je ve službě:

```sh
systemctl --user edit osaka-auto.service
# [Service]
# Environment=OSAKA_LAT=49.19 OSAKA_LON=16.61
```

`osaka help` vypíše nápovědu, `osaka status` stav, `osaka off` Auto vypne, `osaka now` motiv podle slunce.
`osaka` je krátký název pro `osaka-auto` (symlink z `install.sh`); bez argumentů ukáže nápovědu,
zatímco `osaka-auto` bez argumentů přepne motiv (tak ho volá časovač).
Odinstalace: `systemctl --user disable --now osaka-auto.timer`, smazat `~/.config/omarchy/hooks/theme-set.d/theme-set-hook`
a `~/.local/bin/osaka`.

## Kitty: kurzor, průhlednost a pohodlné psaní (`extras/kitty.conf`)

Načítá se z uživatelského `~/.config/kitty/kitty.conf` přes `include` (změny v repu platí hned,
nic se nekopíruje) a platí pro všechny motivy (motiv Omarchy nese barvy, chování terminálu ne):

- kurzor: tlustá čárka (3 pt), po psaní plynule „dýchá“ (`2.0 ease-in-out`), po 10 s klidu svítí
  bez pohybu (`cursor_stop_blinking_after 10`): při čtení nic nebliká a v klidu nestojí CPU.
  Dýchání napořád kreslí okno pořád dokola, na i5-2520M ~15 % CPU Hyprlandu
- shell v kitty je fish (`shell /usr/bin/fish`)
- vestavěná stopa kurzoru v barvě kurzoru, jen při skocích (`cursor_trail_start_threshold 2`)
- průhledné pozadí podle motivu: `kitty_opacity` v `osaka-*/colors.toml` (výchozí 0.9; tapeta prosvítá, text drží kontrast i na slabém TN panelu). Po změně `tools/gen-kitty` a znovu použít motiv (`omarchy-theme-refresh`); rozmazání tapety za kitty vypíná pravidlo Hyprlandu
  `extras/hypr/osaka.lua` (→ `~/.config/hypr/osaka.lua`, načítá ho `require("hypr.osaka")`). Na slabším stroji (i5-2520M) to srazilo zátěž
  Hyprlandu z 15–25 % na ~2 % CPU.
- lišta záložek nahoře jako štítky: vlevo rovně, ostrá šipka vpravo, číslo záložky, každá záložka
  v jiné barvě z palety motivu (`extras/tab_bar.py` → `~/.config/kitty/tab_bar.py`, `tab_bar_style custom`)
- rozdělování okna a Ctrl+H/J/K/L mezi okny kitty i Neovimu (`extras/pass_keys.py` → `~/.config/kitty/`), když tím směrem žádné okno není, dostane klávesu shell (Ctrl+L tak v jediném okně dál maže obrazovku),
  Ctrl+Shift+I historie v Neovimu, 10 000 řádků historie
- ligatury se pod kurzorem rozpadnou, řádkování 115 %, myš se při psaní schová, kontrast WCAG AA
- skládání písma jako Neovide (`text_gamma`/`text_contrast`): `text_composition_strategy 1.3 30`,
  gamma zesílí tmavý text na světlém pozadí, kontrast 30 i světlý text v tmavých motivech
  (na TN panelu s kontrastem ~120:1 je jinak tenký); okraj 8 px kolem textu
- písmo JetBrains Mono **Medium** (tučné Bold, kurzíva Medium Italic) z balíku `ttf-jetbrains-mono`:
  tenké tahy Regular při 12 b na 1366×768 nedosáhnou plné barvy, Medium přidá ~8 % inkoustu

Plamenná stopa jako u linkarzu (`custom_shaders cursor-trail-blaze`) je v souboru zakomentovaná:
potřebuje `shader-slang` a na starším stroji prodlouží každý start kitty asi o 0,5 s.

## Fish (`extras/fish/`)

Fish jako shell v kitty (`shell /usr/bin/fish` v `extras/kitty.conf`), přihlašovací shell zůstává bash.

- `config.fish`: Starship, zoxide jako `cd`, fzf (Ctrl+R, Ctrl+T), proměnné z Omarchy bashe
- `conf.d/mise-activate.fish`: záměrně prázdný, přebije `mise activate` z balíčku mise
  (~60 ms při startu a ~17 ms na každém promptu); nástroje mise jedou přes shimy v PATH
- `conf.d/omarchy-theme.fish`: barvy zvýraznění z aktuálního motivu Omarchy (z linkarzu-omarchy),
  soubor motivu čte jednou bez dalších procesů, nastavuje i zbytek výchozího motivu fish
- `functions/fish_config.fish`: fish_config z fish, jen přeskočí načítání výchozího motivu
  při každém startu (~10 ms); barvy jsou v `omarchy-theme.fish`
- `conf.d/omarchy-aliases.fish`: aliasy z Omarchy bashe (`ls`/`lt` přes eza, `..`, `g`, `cx`, …)
- `conf.d/fedora-extras.fish`: zkratky git/uv/docker/claude (`cl` = claude), `cat`→bat,
  `top`→btm, auto `.venv` (i ve vnořených složkách projektu), banner projektu při vstupu do kořene
  repa, emoji složky pro prompt (`$DIR_ICON`, počítá se jen při změně složky), `fh` nápověda,
  `rf` (`exec fish`)
- `functions/`: `__project_banner` (předkreslený blokový nápis jazyka, verze a stav gitu: větev, ↑↓, připravené/změněné/nové, konflikty, stash, poslední commit; nápisy generuje `tools/gen-banner` přes toilet), `get_directory_icon` (emoji složky pro prompt),
  `mkcd`, `pysetup` (uv `.venv`, i migrace ze starého `venv/`)
- `fish_plugins` (fisher): autopair.fish (párové závorky),
  fzf.fish (Ctrl+R historie, Ctrl+Alt+F soubory, Ctrl+Alt+L git log, Ctrl+Alt+S git status).
  Pluginy instaluje a aktualizuje fisher (`fisher update`), soubory pluginů nejsou v repu
  a nekopírují se ručně; autopair je zamčený na 1.0.4 (hlavní větev nefunguje s fish 4.9)

Starship (`extras/starship.toml` → `~/.config/starship.toml`): dvouřádkový prompt z dotfiles-wsl
(`┌─ uživatel@stroj in 📁 cesta on 🌿 větev 📝 via 🦀 verze took ⏱️` / `└─ ❯`), barvy z terminálu,
takže se mění s motivem. Prompt trvá ~12 ms, start fish ~35 ms (i5-2520M).

## Barva kurzoru

Každý motiv má v `colors.toml` vlastní klíč `cursor_accent` (malinová z noční tapety v odstínu motivu:
Day `#b0286c`, Dawn `#dda1b1`, Dusk `#f5bde6`, Night `#ea7c90`). Omarchy klíč `cursor` vždy přepíše
na `bright_foreground`, proto motiv nese vlastní `kitty.conf`, vygenerovaný ze šablony Omarchy
skriptem `tools/gen-kitty` (stejné barvy, jen kurzor jiný). Po změně `colors.toml` ho spusť znovu.
Tvar kurzoru (tenká čárka, po psaní dýchá, pak svítí) je v `extras/kitty.conf`.

Aktualizaci Omarchy hlídá hook `post-update` (`osaka-auto/post-update-hook`, instaluje `install.sh`):
když se změnila šablona kitty, přegeneruje `osaka-*/kitty.conf`, obnoví aktuální motiv (Auto to nebere
jako ruční volbu) a pošle oznámení, ať změny v repu commitneš. Když šablonu nejde použít (nový
neznámý token), pošle oznámení s chybou. Ručně: `tools/gen-kitty --check`, stav je i v `osaka-auto status`.

## Ikony v docku

Barvy ikon bere z motivu sada ikon Omarchy, ne motiv: `omarchy icons set Papercraft` (nebo `Arcade`)
kreslí ikony v barvách právě nastaveného motivu, takže se mění s Day/Dawn/Dusk/Night. Sada `Original`
nechává ikony aplikací beze změny.
