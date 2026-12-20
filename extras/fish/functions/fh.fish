function fh --description "Nápověda: zkratky fish a kitty"
    # Řádek "# Nadpis" začíná blok, ostatní jsou "klávesa|popis". Popisy do ~30 znaků,
    # aby se blok vešel i do polovičního okna (~60 sloupců).
    set -l data \
        "# 📁 Soubory" \
        "ls · lsa|výpis (lsa i skryté)" \
        "lt · lta|strom do 2 úrovní" \
        "cat|bat se zvýrazněním" \
        "top|btm" \
        "fd · rg|hledání souborů · textu" \
        "ff|fzf s náhledem souboru" \
        "yazi|správce souborů" \
        "cd <část>|zoxide: chytré cd" \
        "mkcd <dir>|vytvoř složku a vstup" \
        ".. ... ....|o 1–3 úrovně výš" \
        "# 🌿 Git" \
        "g|git" \
        "gs · gd · gb|status · diff · branch" \
        "gl|log --oneline --graph" \
        "ga · gc|add · commit" \
        "gcm · gcam|commit -m · commit -a -m" \
        "gcad|commit -a --amend" \
        "gco|checkout" \
        "gp · gpl|push · pull" \
        "# 🔍 Hledání (fzf)" \
        "Ctrl+R|historie příkazů" \
        "Ctrl+Alt+F|soubory" \
        "Ctrl+Alt+L · S|git log · git status" \
        "Ctrl+Alt+P · Ctrl+V|procesy · proměnné" \
        "# 🐍 Python a kontejnery" \
        "pysetup|uv .venv (i migrace z pip)" \
        "activate|zapni .venv ručně" \
        "py · py3|python · python3" \
        "uvr · uva · uvs|uv run · add · sync" \
        "d · dc|docker · docker compose" \
        "dps · dls|kontejnery · obrazy" \
        "# 🤖 Claude a ostatní" \
        "cl|claude" \
        "ccc · ccr|--continue · --resume" \
        "ccy|bez ptaní na oprávnění" \
        "cx|čistá obrazovka + auto mód" \
        "h · t|herdr · tmux" \
        "rf|nový fish s novou konfigurací" \
        "fastfetch|informace o systému" \
        "# 🐱 Kitty" \
        "Ctrl+Shift+-|nové okno pod" \
        "Ctrl+Shift+\\|nové okno vedle" \
        "Ctrl+H/J/K/L|přepnout okno (i z Neovimu)" \
        "Ctrl+Shift+šipky|přepnout okno" \
        "Ctrl+Shift+R|změnit velikost okna" \
        "Ctrl+Shift+Z|zoom okna" \
        "Ctrl+Shift+A|rozložení tall" \
        "Ctrl+Shift+T · W|nová záložka · zavřít okno" \
        "Ctrl+Shift+I|historie v Neovimu" \
        "# 🗂 Kitty sessions (Ctrl+Space, pak…)" \
        "S|výběr session" \
        "Z|session ze složky (zoxide)" \
        "L|předchozí session" \
        "W|uložit okna jako session" \
        "X|zavřít session"

    set -l dim (set_color brblack)
    set -l key (set_color cyan)
    set -l off (set_color normal)

    # 1. průchod: rozdělit na bloky, šířka kláves a celého bloku zvlášť pro každý blok
    set -l titles
    set -l kws
    set -l widths
    set -l nb 0
    for line in $data
        if string match -q '# *' -- $line
            set nb (math $nb + 1)
            set -a titles (string sub -s 3 -- $line)
            set -a kws 0
            set -a widths (math (string length -V -- $titles[$nb]) + 2)
            set -g __fh_raw$nb
            continue
        end
        set -a __fh_raw$nb $line
        set -l kv (string split -m1 '|' -- $line)
        set -l kl (string length -V -- $kv[1])
        test $kl -gt $kws[$nb]; and set kws[$nb] $kl
    end
    for b in (seq $nb)
        set -l raw __fh_raw$b
        for line in $$raw
            set -l kv (string split -m1 '|' -- $line)
            set -l w (math 2 + $kws[$b] + 3 + (string length -V -- $kv[2]))
            test $w -gt $widths[$b]; and set widths[$b] $w
        end
    end

    # 2. průchod: obarvené řádky bloku (nadpis, linka, klávesa · popis)
    for b in (seq $nb)
        set -l raw __fh_raw$b
        set -g __fh_b$b "  "(set_color -o blue)$titles[$b]$off
        set -a __fh_b$b "  "$dim(string repeat -n (math $widths[$b] - 2) ─)$off
        for line in $$raw
            set -l kv (string split -m1 '|' -- $line)
            set -l k (string pad -r -w $kws[$b] -- $kv[1])
            set k (string replace -a ' · ' "$dim · $key" -- $k)
            set -l d (string replace -a ' · ' "$dim · $off" -- $kv[2])
            set -a __fh_b$b "  $key$k$off   $d"
        end
        set -e __fh_raw$b
    end

    # vedle sebe, když se vejdou dva nejširší bloky, jinak pod sebou
    set -l maxw (math "max("(string join , $widths)")")
    set -l gap 4
    echo
    echo "  "(set_color -o yellow)"💡 Zkratky fish a kitty"$off$dim"   (fh)"$off
    echo
    if test $COLUMNS -ge (math "2 * $maxw + $gap")
        for i in (seq 1 2 $nb)
            set -l lname __fh_b$i
            set -l rname __fh_b(math $i + 1)
            set -l left $$lname
            set -l right
            set -q $rname; and set right $$rname
            set -l n (math "max("(count $left)", "(count $right)")")
            for r in (seq $n)
                set -l l ""
                test $r -le (count $left); and set l $left[$r]
                set -l rr ""
                test $r -le (count $right); and set rr $right[$r]
                set -l pad (math $maxw - (string length -V -- "$l") + $gap)
                printf '%s%s%s\n' "$l" (string repeat -n $pad ' ') "$rr"
            end
            echo
        end
    else
        for i in (seq $nb)
            set -l b __fh_b$i
            printf '%s\n' $$b
            echo
        end
    end
    for i in (seq $nb)
        set -e __fh_b$i
    end
end
