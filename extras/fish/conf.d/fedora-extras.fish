# Převzato z Fedory (~/.config/fish/config.fish): zkratky, auto .venv, banner projektu, nápověda fh
status is-interactive; or return

# Soubory (ls/lt dělají aliasy v omarchy-aliases.fish)
abbr -a ll 'eza -l --icons --git'
abbr -a la 'eza -la --icons --git'
command -q bat; and abbr -a cat bat
command -q fd; and abbr -a find fd
command -q rg; and abbr -a grep rg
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
alias cc claude
alias ccc 'claude --continue'
alias ccr 'claude --resume'
alias ccy 'claude --dangerously-skip-permissions'

# Při vstupu do složky: auto .venv a banner projektu (jen v git repozitáři)
set -g __last_project_dir ""
function __on_pwd_change --on-variable PWD
    set -l p (pwd)
    if test "$__last_project_dir" = "$p"; return; end
    if test -n "$VIRTUAL_ENV"
        if not test -f ".venv/bin/activate.fish"; and not test -f "venv/bin/activate.fish"
            deactivate 2>/dev/null
        end
    end
    if test -f ".venv/bin/activate.fish"
        if test -z "$VIRTUAL_ENV" -o "$VIRTUAL_ENV" != "$p/.venv"
            source .venv/bin/activate.fish
        end
    end
    if test -d ".git"
        set -g __last_project_dir $p
        __project_banner
    end
end

alias rf 'source ~/.config/fish/config.fish; for f in ~/.config/fish/conf.d/*.fish; source $f; end; echo "Fish config reloaded!"'

function fh --description "Nápověda: zkratky fish a kitty"
    echo "
  === Fish zkratky & příkazy ===

  SOUBORY:
    ls/ll/la/lt  - eza s ikonami        cat  - bat
    find - fd    grep - rg    top - btm    yazi - správce souborů
    cd <část>    - zoxide (chytré cd)   mkcd <dir> - vytvoř a vstup
    ../.../....  - cd nahoru

  GIT:     g gs gl gco gp gpl ga gc gcm gcam gd gb
  PYTHON:  pysetup (uv .venv) · pyt (pip -> uv) · py uvr uva uvs activate
  DOCKER:  d dc dps dls
  CLAUDE:  cc ccc ccr ccy · cx (Omarchy: čistá obrazovka + auto mód)

  KITTY:
    Ctrl+Shift+-      - rozdělit vodorovně     Ctrl+Shift+\\  - svisle
    Ctrl+H/J/K/L      - přepnout okno (i z Neovimu)
    Ctrl+Shift+šipky  - přepnout okno
    Ctrl+Shift+R      - změna velikosti        Ctrl+Shift+Z - zoom
    Ctrl+Shift+A      - rozložení tall         Ctrl+Shift+T - nová záložka
    Ctrl+Shift+I      - historie v Neovimu     Ctrl+Shift+W - zavřít okno

  SYSTÉM:  sysinfo · rf (reload fish) · fh (tato nápověda)
"
end
