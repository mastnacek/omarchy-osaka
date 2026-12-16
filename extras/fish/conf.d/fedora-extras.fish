# Převzato z Fedory (~/.config/fish/config.fish): zkratky, auto .venv, banner projektu, nápověda fh
status is-interactive; or return

# Soubory (ls/lsa/lt/lta dělají aliasy v omarchy-aliases.fish; fd a rg se píšou rovnou,
# zkratky find→fd a grep→rg by kvůli jiné syntaxi rozbíjely zvyklé příkazy)
command -q bat; and abbr -a cat bat
command -q btm; and abbr -a top btm

# Git
abbr -a gs 'git status'
abbr -a gl 'git log --oneline --graph'
abbr -a gco 'git checkout'
abbr -a gp 'git push'
abbr -a gpl 'git pull'
abbr -a ga 'git add'
abbr -a gc 'git commit'
abbr -a gd 'git diff'
abbr -a gb 'git branch'

# Python / uv
abbr -a py python
abbr -a py3 python3
abbr -a uvr 'uv run'
abbr -a uva 'uv add'
abbr -a uvs 'uv sync'
abbr -a activate 'source .venv/bin/activate.fish'

# Docker
abbr -a dc 'docker compose'
abbr -a dps 'docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
abbr -a dls 'docker images --format "table {{.Repository}}\t{{.Tag}}\t{{.Size}}"'

# Claude Code
# cl, ne cc: cc je překladač C
alias cl claude
alias ccc 'claude --continue'
alias ccr 'claude --resume'
alias ccy 'claude --dangerously-skip-permissions'

# Při změně složky: ikona pro prompt, auto .venv a banner projektu (jen v kořeni git repozitáře)
function __venv_root --description "Nejbližší složka nahoru s .venv (nebo nic)"
    set -l d $PWD
    while test -n "$d"
        test -f "$d/.venv/bin/activate.fish"; and echo $d; and return
        test "$d" = /; and return
        set d (path dirname $d)
    end
end

set -g __last_project_dir ""
function __on_pwd_change --on-variable PWD
    # ikona složky pro Starship (${env_var.DIR_ICON}); počítá se jen tady, ne při každém promptu
    set -gx DIR_ICON (get_directory_icon)

    # .venv: aktivní je ten z nejbližší nadřazené složky, i ve vnořených složkách projektu
    set -l root (__venv_root)
    if test -n "$root"
        if test "$VIRTUAL_ENV" != "$root/.venv"
            set -q VIRTUAL_ENV; and functions -q deactivate; and deactivate
            source "$root/.venv/bin/activate.fish"
        end
    else if set -q VIRTUAL_ENV; and functions -q deactivate
        # vypnout jen .venv, které jsme zapnuli sami (ne ručně zapnuté prostředí odjinud)
        string match -q '*/.venv' -- $VIRTUAL_ENV; and deactivate
    end

    # banner jen při vstupu do kořene repa, ne znovu při návratu do stejného
    if test -d .git; and test "$__last_project_dir" != "$PWD"
        set -g __last_project_dir $PWD
        __project_banner
    end
end
set -gx DIR_ICON (get_directory_icon)

alias rf 'exec fish'

function fh --description "Nápověda: zkratky fish a kitty"
    echo "
  === Fish zkratky & příkazy ===

  SOUBORY:
    ls/lsa/lt/lta - eza s ikonami       cat  - bat    top - btm
    fd · rg      - hledání souborů a textu    yazi - správce souborů
    cd <část>    - zoxide (chytré cd)   mkcd <dir> - vytvoř a vstup
    ../.../....  - cd nahoru

  GIT:     g gs gl gco gp gpl ga gc gcm gcam gd gb
  PYTHON:  pysetup (uv .venv, i migrace z pip) · py uvr uva uvs activate
  DOCKER:  d dc dps dls
  CLAUDE:  cl ccc ccr ccy · cx (Omarchy: čistá obrazovka + auto mód)

  KITTY:
    Ctrl+Shift+-      - rozdělit vodorovně     Ctrl+Shift+\\  - svisle
    Ctrl+H/J/K/L      - přepnout okno (i z Neovimu)
    Ctrl+Shift+šipky  - přepnout okno
    Ctrl+Shift+R      - změna velikosti        Ctrl+Shift+Z - zoom
    Ctrl+Shift+A      - rozložení tall         Ctrl+Shift+T - nová záložka
    Ctrl+Shift+I      - historie v Neovimu     Ctrl+Shift+W - zavřít okno

  SYSTÉM:  fastfetch · rf (nový fish s novou konfigurací) · fh (tato nápověda)
"
end
