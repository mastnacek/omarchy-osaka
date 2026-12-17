# Vygenerováno z tools/gen-banner (toilet -f pagga); nápisy jsou předkreslené, za běhu nic dalšího netřeba.
function __project_banner --description "Banner projektu při vstupu do kořene repa: jazyk, verze, stav gitu"
    set -l path (pwd)
    set -l lang; set -l icon; set -l color; set -l ver; set -l art
    if test -f "$path/Cargo.toml"
        set lang "RUST"; set icon ""; set color bryellow
        command -q rustc; and set ver (rustc --version 2>/dev/null | string split ' ' | sed -n 2p)
        set art ' █▀▄ █ █ █▀▀ ▀█▀' ' █▀▄ █ █ ▀▀█  █' ' ▀ ▀ ▀▀▀ ▀▀▀  ▀'
    else if test -f "$path/pyproject.toml" -o -f "$path/requirements.txt" -o -f "$path/setup.py"
        set lang "PYTHON"; set icon ""; set color yellow
        command -q python3; and set ver (python3 --version 2>/dev/null | string split ' ' | sed -n 2p)
        set art ' █▀█ █ █ ▀█▀ █ █ █▀█ █▀█' ' █▀▀  █   █  █▀█ █ █ █ █' ' ▀    ▀   ▀  ▀ ▀ ▀▀▀ ▀ ▀'
    else if test -f "$path/package.json"
        set lang "NODE"; set icon ""; set color green
        command -q node; and set ver (node --version 2>/dev/null | string trim -l -c v)
        set art ' █▀█ █▀█ █▀▄ █▀▀' ' █ █ █ █ █ █ █▀▀' ' ▀ ▀ ▀▀▀ ▀▀  ▀▀▀'
    else if test -f "$path/go.mod"
        set lang "GO"; set icon ""; set color cyan
        command -q go; and set ver (go env GOVERSION 2>/dev/null | string trim -l -c go)
        set art ' █▀▀ █▀█' ' █ █ █ █' ' ▀▀▀ ▀▀▀'
    else if test -f "$path/Gemfile"
        set lang "RUBY"; set icon ""; set color red
        command -q ruby; and set ver (ruby -e 'print RUBY_VERSION' 2>/dev/null)
        set art ' █▀▄ █ █ █▀▄ █ █' ' █▀▄ █ █ █▀▄  █' ' ▀ ▀ ▀▀▀ ▀▀   ▀'
    else if test -f "$path/composer.json"
        set lang "PHP"; set icon ""; set color magenta
        command -q php; and set ver (php -r 'echo PHP_VERSION;' 2>/dev/null)
        set art ' █▀█ █ █ █▀█' ' █▀▀ █▀█ █▀▀' ' ▀   ▀ ▀ ▀'
    else if test -f "$path/build.gradle" -o -f "$path/build.gradle.kts" -o -f "$path/pom.xml"
        set lang "JAVA"; set icon ""; set color brred
        command -q java; and set ver (java --version 2>/dev/null | head -1 | string split ' ' | sed -n 2p)
        set art ' ▀▀█ █▀█ █ █ █▀█' '   █ █▀█ ▀▄▀ █▀█' ' ▀▀  ▀ ▀  ▀  ▀ ▀'
    else if test -f "$path/pubspec.yaml"
        set lang "DART"; set icon ""; set color brblue
        command -q dart; and set ver (dart --version 2>&1 | string match -rg 'version: (\S+)')
        set art ' █▀▄ █▀█ █▀▄ ▀█▀' ' █ █ █▀█ █▀▄  █' ' ▀▀  ▀ ▀ ▀ ▀  ▀'
    else if test -f "$path/Package.swift"
        set lang "SWIFT"; set icon ""; set color bryellow
        command -q swift; and set ver (swift --version 2>/dev/null | string match -rg 'version (\S+)' | head -1)
        set art ' █▀▀ █ █ ▀█▀ █▀▀ ▀█▀' ' ▀▀█ █▄█  █  █▀▀  █' ' ▀▀▀ ▀ ▀ ▀▀▀ ▀    ▀'
    else if test -f "$path/deno.json" -o -f "$path/deno.jsonc"
        set lang "DENO"; set icon ""; set color brwhite
        command -q deno; and set ver (deno --version 2>/dev/null | head -1 | string split ' ' | sed -n 2p)
        set art ' █▀▄ █▀▀ █▀█ █▀█' ' █ █ █▀▀ █ █ █ █' ' ▀▀  ▀▀▀ ▀ ▀ ▀▀▀'
    else if test -f "$path/build.zig" -o -f "$path/build.zig.zon"
        set lang "ZIG"; set icon ""; set color bryellow
        command -q zig; and set ver (zig version 2>/dev/null)
        set art ' ▀▀█ ▀█▀ █▀▀' ' ▄▀   █  █ █' ' ▀▀▀ ▀▀▀ ▀▀▀'
    else if test -f "$path/CMakeLists.txt" -o -f "$path/Makefile" -o -f "$path/meson.build"
        set lang "C/C++"; set icon ""; set color brblue
        command -q gcc; and set ver (gcc -dumpfullversion 2>/dev/null)
        set art ' █▀▀   █ █▀▀' ' █   ▄▀  █   ▄█▄ ▄█▄' ' ▀▀▀ ▀   ▀▀▀  ▀   ▀'
    else
        return 0
    end

    echo
    set_color $color
    printf '  %s\n' $art
    set_color normal

    # projekt · verze · .venv
    set_color --bold $color; printf '  %s ' $icon; set_color normal
    set_color --bold brwhite; printf '%s' (basename $path); set_color normal
    test -n "$ver"; and begin; set_color brblack; printf ' · %s %s' (string lower -- $lang) $ver; set_color normal; end
    test -d "$path/.venv"; and begin; set_color green; printf ' · .venv'; set_color normal; end
    echo

    __project_banner_git $path
    echo
end

function __project_banner_git --argument-names path
    # jeden git status: větev, ↑↓ proti upstreamu, stash, soubory
    set -l st (git -C $path status --porcelain=v2 --branch --show-stash 2>/dev/null); or return
    set -l head; set -l oid; set -l upstream
    set -l ahead 0; set -l behind 0; set -l stash 0
    set -l staged 0; set -l changed 0; set -l untracked 0; set -l conflicts 0
    for l in $st
        switch $l
            case '# branch.head *'
                set head (string sub -s 15 -- $l)
            case '# branch.oid *'
                set oid (string sub -s 14 -l 7 -- $l)
            case '# branch.upstream *'
                set upstream (string sub -s 19 -- $l)
            case '# branch.ab *'
                set -l ab (string split ' ' -- $l)
                set ahead (string sub -s 2 -- $ab[3]); set behind (string sub -s 2 -- $ab[4])
            case '# stash *'
                set stash (string split ' ' -- $l)[3]
            case '1 *' '2 *'
                set -l xy (string sub -s 3 -l 2 -- $l)
                test (string sub -l 1 -- $xy) != .; and set staged (math $staged + 1)
                test (string sub -s 2 -l 1 -- $xy) != .; and set changed (math $changed + 1)
            case 'u *'
                set conflicts (math $conflicts + 1)
            case '? *'
                set untracked (math $untracked + 1)
        end
    end

    set_color magenta; printf '  \uf418 '
    if test "$head" = "(detached)"
        set_color --bold red; printf 'odpojený HEAD %s' $oid
    else
        set_color --bold magenta; printf '%s' $head
    end
    set_color normal
    if test -z "$upstream"
        set_color brblack; printf ' (bez upstreamu)'
    else
        test $ahead -gt 0; and begin; set_color green; printf ' ↑%s' $ahead; end
        test $behind -gt 0; and begin; set_color yellow; printf ' ↓%s' $behind; end
    end
    set_color normal

    set -l parts
    test $conflicts -gt 0; and set -a parts (set_color --bold red)"!$conflicts konflikt"(set_color normal)
    test $staged -gt 0; and set -a parts (set_color green)"+$staged připraveno"(set_color normal)
    test $changed -gt 0; and set -a parts (set_color yellow)"●$changed změněno"(set_color normal)
    test $untracked -gt 0; and set -a parts (set_color brblack)"?$untracked nové"(set_color normal)
    test $stash -gt 0; and set -a parts (set_color cyan)"≡$stash stash"(set_color normal)
    test (count $parts) -eq 0; and set parts (set_color green)"✓ čisto"(set_color normal)
    set_color brblack; printf ' · '; set_color normal
    printf '%s' (string join (set_color brblack)' · '(set_color normal) $parts)
    echo

    # poslední commit: kdy a co
    set -l last (git -C $path log -1 --format='%ct%x1f%s' 2>/dev/null)
    set_color brblack
    if test -z "$last"
        printf '    zatím žádný commit\n'
    else
        set -l p (string split \x1f -- $last)
        set -l age (math (date +%s) - $p[1])
        set -l when
        if test $age -lt 60; set when 'právě teď'
        else if test $age -lt 3600; set when 'před '(math -s0 $age / 60)' min'
        else if test $age -lt 86400; set when 'před '(math -s0 $age / 3600)' h'
        else if test $age -lt 172800; set when 'včera'
        else if test $age -lt 2592000; set when 'před '(math -s0 $age / 86400)' dny'
        else; set when 'před '(math -s0 $age / 2592000)' měs.'
        end
        set -l room (math $COLUMNS - (string length -- "    $when: ") - 2)
        test $room -lt 10; and set room 10
        printf '    %s: ' $when; set_color normal
        printf '%s\n' (string shorten -m $room -- $p[2])
    end
    set_color normal
end
