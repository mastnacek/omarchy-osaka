# Fish v kitty (podle linkarzu-omarchy: Starship + zoxide, barvy z motivu Omarchy)

if status is-interactive
    set -g fish_greeting

    # Proměnné, které Omarchy nastavuje jen v bashi (default/bash/envs)
    set -gx EDITOR "omarchy-launch-editor --inline"
    set -gx SUDO_EDITOR $EDITOR
    set -gx BAT_THEME ansi
    set -gx MANPAGER "sh -c 'col -bx | bat -l man -p'"
    set -gx MANROFFOPT -c

    # Starship prompt (barvy z palety terminálu = z motivu)
    if command -q starship
        starship init fish --print-full-init | source
    end

    # zoxide: chytré cd (jako Omarchy v bashi)
    if command -q zoxide
        zoxide init fish --cmd cd | source
    end

    # fzf: obstarává plugin fzf.fish (fisher): Ctrl+R historie, Ctrl+Alt+F soubory, Ctrl+Alt+L git log,
    # Ctrl+Alt+S git status, Ctrl+Alt+P procesy, Ctrl+V proměnné
end
