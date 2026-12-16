function mkcd --description "Vytvor slozku a vstup do ni"
    if test (count $argv) -eq 0
        echo "Zadej nazev slozky"
        return 1
    end
    mkdir -p $argv[1] && cd $argv[1]
end
