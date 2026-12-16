function pyt --description "Migrace Python projektu pip -> uv"
    set -l path (pwd)
    set -l project_name (basename $path)

    echo ""
    set_color cyan; echo "  PYT — Migrace na uv: $project_name"; set_color normal
    echo ""

    # Deaktivuj aktivni venv
    if test -n "$VIRTUAL_ENV"
        set_color yellow; echo "  Deaktivuji stavajici venv..."; set_color normal
        deactivate 2>/dev/null
    end

    # Smaz stary venv
    if test -d "$path/venv"
        set_color yellow; echo "  Mazu stary venv/..."; set_color normal
        rm -rf "$path/venv"
    end
    if test -d "$path/.venv"
        set_color yellow; echo "  Mazu stary .venv/..."; set_color normal
        rm -rf "$path/.venv"
    end

    # Vytvor pyproject.toml
    if not test -f "$path/pyproject.toml"
        set_color blue; echo "  Vytvarim pyproject.toml..."; set_color normal
        uv init --name $project_name 2>/dev/null

        if test -f "$path/requirements.txt"
            set_color blue; echo "  Importuji zavislosti..."; set_color normal
            for dep in (grep -E '^[a-zA-Z]' "$path/requirements.txt" | string trim)
                set_color brblack; echo "    + $dep"; set_color normal
                uv add $dep 2>/dev/null
            end
        end

        if test -f "$path/requirements-dev.txt"
            for dep in (grep -E '^[a-zA-Z]' "$path/requirements-dev.txt" | string trim)
                set_color brblack; echo "    + $dep (dev)"; set_color normal
                uv add --dev $dep 2>/dev/null
            end
        end
    else
        set_color green; echo "  pyproject.toml uz existuje"; set_color normal
    end

    # uv sync
    set_color blue; echo "  uv sync..."; set_color normal
    uv sync
    or begin
        set_color red; echo "  uv sync selhal"; set_color normal
        return 1
    end

    # Aktivuj
    if test -f "$path/.venv/bin/activate.fish"
        source "$path/.venv/bin/activate.fish"
    end

    echo ""
    set_color green; echo "  Projekt '$project_name' migrovan na uv"; set_color normal
    echo "  uv add <pkg> | uv remove <pkg> | uv sync"
    echo ""
end
