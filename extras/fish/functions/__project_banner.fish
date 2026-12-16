function __project_banner --description "Zobraz banner projektu pri vstupu"
    set -l path (pwd)
    set -l project_name (basename $path)
    set -l lang ""
    set -l icon ""
    set -l color ""
    set -l ver ""

    # Detekce jazyka
    if test -f "$path/Cargo.toml"
        set lang "RUST"
        set icon "🦀"
        set color "bryellow"
        command -q rustc; and set ver (rustc --version 2>/dev/null | awk '{print $2}')
    else if test -f "$path/pyproject.toml" -o -f "$path/requirements.txt" -o -f "$path/setup.py"
        set lang "PYTHON"
        set icon ""
        set color "yellow"
        command -q python3; and set ver (python3 --version 2>/dev/null | awk '{print $2}')
    else if test -f "$path/package.json"
        set lang "NODE"
        set icon ""
        set color "green"
        command -q node; and set ver (node --version 2>/dev/null)
    else if test -f "$path/go.mod"
        set lang "GO"
        set icon ""
        set color "cyan"
        command -q go; and set ver (go version 2>/dev/null | awk '{print $3}' | sed 's/go//')
    else if test -f "$path/Gemfile"
        set lang "RUBY"
        set icon ""
        set color "red"
        command -q ruby; and set ver (ruby --version 2>/dev/null | awk '{print $2}')
    else if test -f "$path/composer.json"
        set lang "PHP"
        set icon ""
        set color "magenta"
        command -q php; and set ver (php --version 2>/dev/null | head -1 | awk '{print $2}')
    else if test -f "$path/build.gradle" -o -f "$path/pom.xml"
        set lang "JAVA"
        set icon ""
        set color "brred"
        command -q java; and set ver (java --version 2>/dev/null | head -1 | awk '{print $2}')
    else if test -f "$path/pubspec.yaml"
        set lang "DART"
        set icon ""
        set color "brblue"
        command -q dart; and set ver (dart --version 2>/dev/null | awk '{print $4}')
    else if test -f "$path/Package.swift"
        set lang "SWIFT"
        set icon ""
        set color "bryellow"
        command -q swift; and set ver (swift --version 2>/dev/null | head -1 | awk '{print $4}')
    else if test -f "$path/deno.json" -o -f "$path/deno.jsonc"
        set lang "DENO"
        set icon "🦕"
        set color "brwhite"
        command -q deno; and set ver (deno --version 2>/dev/null | head -1 | awk '{print $2}')
    else if test -f "$path/zig.zon" -o -f "$path/build.zig"
        set lang "ZIG"
        set icon ""
        set color "bryellow"
        command -q zig; and set ver (zig version 2>/dev/null)
    else if test -f "$path/Makefile" -o -f "$path/CMakeLists.txt"
        set lang "C/C++"
        set icon ""
        set color "brblue"
        command -q gcc; and set ver (gcc --version 2>/dev/null | head -1 | awk '{print $NF}')
    else
        return 0
    end

    # Git info
    set -l git_branch ""
    set -l git_dirty ""
    set -l git_commits ""
    if test -d "$path/.git"
        set git_branch (git -C $path branch --show-current 2>/dev/null)
        set -l changes (git -C $path status --porcelain 2>/dev/null | wc -l | string trim)
        if test "$changes" -gt 0
            set git_dirty "±$changes"
        end
        set git_commits (git -C $path rev-list --count HEAD 2>/dev/null)
    end

    # venv info
    set -l venv_info ""
    if test -d "$path/.venv"
        set venv_info ".venv"
    end

    # Generuj ASCII art pres figlet + emoji
    set -l mascot ""
    switch $lang
        case "RUST";   set mascot "🦀"
        case "PYTHON"; set mascot "🐍"
        case "NODE";   set mascot "⬢"
        case "GO";     set mascot "🐹"
        case "RUBY";   set mascot "💎"
        case "PHP";    set mascot "🐘"
        case "JAVA";   set mascot "☕"
        case "DART";   set mascot "🎯"
        case "ZIG";    set mascot "⚡"
        case "SWIFT";  set mascot "🐦"
        case "C/C++";  set mascot "⚙️"
        case "DENO";   set mascot "🦕"
    end

    echo ""

    # Animovane vykresleni figlet artu
    set_color $color
    set -l art_lines (figlet -f slant $lang 2>/dev/null)
    for line in $art_lines
        echo "  $line"
        sleep 0.04
    end
    set_color normal

    # Info
    echo ""
    set_color brwhite; echo -n "    $icon $project_name"; set_color normal
    if test -n "$ver"
        set_color brblack; echo -n " · v$ver"; set_color normal
    end
    if test "$icon" != "$mascot"
        echo -n " $mascot"
    end
    if test -n "$venv_info"
        set_color green; echo -n " · $venv_info"; set_color normal
    end
    echo ""

    if test -n "$git_branch"
        set_color brblack; echo -n "     $git_branch"; set_color normal
        if test -n "$git_dirty"
            set_color red; echo -n " $git_dirty"; set_color normal
        end
        if test -n "$git_commits"
            set_color brblack; echo -n " · $git_commits commits"; set_color normal
        end
        echo ""
    end

    echo ""
end
