function pysetup --description "Vytvor/aktivuj Python .venv pres uv"
    set -l path (pwd)

    # Detekce python projektu
    if not test -f "$path/pyproject.toml" -o -f "$path/requirements.txt" -o -f "$path/setup.py"
        if test (count (find "$path" -maxdepth 1 -name "*.py" 2>/dev/null)) -eq 0
            echo "Zadny Python projekt nenalezen"
            return 1
        end
    end

    # Zjisti jmeno projektu
    set -l project_name (basename $path)
    if test -f "$path/pyproject.toml"
        set -l name_line (grep -m1 'name.*=' "$path/pyproject.toml" | sed 's/.*=\s*["'\'']\(.*\)["'\'']/\1/')
        if test -n "$name_line"
            set project_name $name_line
        end
    end

    echo ""
    set_color cyan; echo "  UV ENV SETUP — $project_name"; set_color normal
    echo ""

    # .venv uz existuje — aktivuj
    if test -d "$path/.venv"
        if test -n "$VIRTUAL_ENV" -a "$VIRTUAL_ENV" = "$path/.venv"
            set_color green; echo "  .venv uz je aktivni"; set_color normal
        else
            set_color blue; echo "  Aktivuji .venv..."; set_color normal
            source "$path/.venv/bin/activate.fish"
        end
        return 0
    end

    # Stary venv/ — nabidni migraci
    if test -d "$path/venv"
        set_color yellow; echo "  Nalezen stary venv/ (pip)"; set_color normal
        read -P "  Migrovat na uv? (y/n): " response
        if test "$response" = y -o "$response" = ano
            rm -rf "$path/venv"
        else
            source "$path/venv/bin/activate.fish" 2>/dev/null
            return 0
        end
    end

    # Vytvor pyproject.toml pokud chybi
    if not test -f "$path/pyproject.toml"
        set_color blue; echo "  Vytvarim pyproject.toml..."; set_color normal
        uv init --name $project_name 2>/dev/null

        # Importuj deps z requirements.txt
        if test -f "$path/requirements.txt"
            set_color blue; echo "  Importuji zavislosti z requirements.txt..."; set_color normal
            for dep in (grep -E '^[a-zA-Z]' "$path/requirements.txt" | string trim)
                set_color brblack; echo "    + $dep"; set_color normal
                uv add $dep 2>/dev/null
            end
        end

        # Dev deps
        if test -f "$path/requirements-dev.txt"
            set_color blue; echo "  Importuji dev zavislosti..."; set_color normal
            for dep in (grep -E '^[a-zA-Z]' "$path/requirements-dev.txt" | string trim)
                set_color brblack; echo "    + $dep (dev)"; set_color normal
                uv add --dev $dep 2>/dev/null
            end
        end
    end

    # uv sync
    set_color blue; echo "  uv sync — vytvarim .venv..."; set_color normal
    uv sync
    or begin
        set_color red; echo "  uv sync selhal"; set_color normal
        return 1
    end

    # Aktivace
    if test -f "$path/.venv/bin/activate.fish"
        source "$path/.venv/bin/activate.fish"
    end

    echo ""
    set_color green; echo "  Prostredi pripraveno! ($project_name)"; set_color normal
    echo "  uv add <pkg> | uv remove <pkg> | uv sync"
    echo ""
end
