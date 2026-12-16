function sysinfo --description "Informace o systemu"
    set_color cyan; echo "═══════════════════════════════"; set_color normal
    echo "  OS:     "(cat /etc/os-release | grep PRETTY_NAME | cut -d'"' -f2)
    echo "  Kernel: "(uname -r)
    echo "  RAM:    "(free -h | awk '/Mem:/{print $2}')
    echo "  Uptime: "(uptime -p)
    echo "  User:   $USER@"(hostname)
    if test -f /run/.containerenv
        echo "  Box:    $CONTAINER_ID"
    end
    set_color cyan; echo "═══════════════════════════════"; set_color normal
end
