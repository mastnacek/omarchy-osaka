function get_directory_icon --description "Get emoji icon based on current directory with extended icon set"
    if test "$PWD" = "$HOME"
        echo "🕳️"  # domov
        return
    end
    set -l current_dir (basename $PWD)
    
    # Specifické ikony pro složky v home
    switch $current_dir
        case "01_programovani" "01_programing" Projects projekty "100_projects"
            echo "💻"  # Programming
        case faktury_gui faktury_watchdog
            echo "📊"  # Applications/Projects
        case Documents Dokumenty
            echo "📄"  # Documents
        case Pictures Obrázky
            echo "🖼️"   # Pictures
        case Downloads Stažené
            echo "⬇️"   # Downloads
        case Desktop "Plocha"
            echo "🖥️"   # Desktop
        case Music Hudba
            echo "🎵"  # Music
        case Videos
            echo "🎬"  # Videos
        case ".config"
            echo "⚙️"   # Config
        case ".ssh"
            echo "🔐"  # SSH
        case ".git"
            echo "🌿"  # Git
        case node_modules
            echo "📦"  # Node modules
        case venv ".venv" env ".env"
            echo "🐍"  # Python virtual environment
        case ".cache"
            echo "🗄️"   # Cache
        case temp tmp
            echo "🗑️"   # Temporary
        case bin
            echo "⚡"  # Binaries
        case lib library
            echo "📚"  # Libraries
        case src source
            echo "📝"  # Source code
        case test tests
            echo "🧪"  # Tests
        case build dist
            echo "🔨"  # Build/Distribution
        case backup backups
            echo "💾"  # Backup
        case log logs
            echo "📋"  # Logs
        case scripts
            echo "📜"  # Scripts
        case assets static
            echo "🎨"  # Assets
        case public www
            echo "🌐"  # Public/Web
        case private
            echo "🔒"  # Private
        case "*"
            # Ikony podle typu složky nebo pozice
            if string match -q "*python*" $current_dir; or string match -q "*py*" $current_dir
                echo "🐍"  # Python
            else if string match -q "*node*" $current_dir; or string match -q "*js*" $current_dir
                echo "📦"  # Node.js
            else if string match -q "*docker*" $current_dir
                echo "🐳"  # Docker
            else if string match -q "*git*" $current_dir
                echo "🌿"  # Git
            else if string match -q "*web*" $current_dir; or string match -q "*www*" $current_dir
                echo "🌐"  # Web
            else if string match -q "*api*" $current_dir
                echo "🔌"  # API
            else if string match -q "*db*" $current_dir; or string match -q "*database*" $current_dir
                echo "🗃️"   # Database
            else if string match -q "*config*" $current_dir
                echo "⚙️"   # Config
            else if string match -q "*rust*" $current_dir
                echo "🦀"  # Rust
            else if string match -q "*go*" $current_dir
                echo "🐹"  # Go
            else if string match -q "*java*" $current_dir
                echo "☕"  # Java
            else if string match -q "*cpp*" $current_dir; or string match -q "*c++*" $current_dir
                echo "⚡"  # C++
            else if string match -q "*php*" $current_dir
                echo "🐘"  # PHP
            else if string match -q "*ruby*" $current_dir
                echo "💎"  # Ruby
            else if string match -q "*android*" $current_dir
                echo "🤖"  # Android
            else if string match -q "*ios*" $current_dir
                echo "📱"  # iOS
            else if string match -q "*server*" $current_dir
                echo "🖥️"   # Server
            else if string match -q "*client*" $current_dir
                echo "💻"  # Client
            else if string match -q "*frontend*" $current_dir; or string match -q "*ui*" $current_dir
                echo "🎨"  # Frontend/UI
            else if string match -q "*backend*" $current_dir
                echo "🔧"  # Backend
            else if string match -q "*admin*" $current_dir
                echo "👨‍💼"  # Admin
            else if string match -q "*user*" $current_dir
                echo "👤"  # User
            else if string match -q "*game*" $current_dir
                echo "🎮"  # Game
            else if string match -q "*tool*" $current_dir
                echo "🛠️"   # Tools
            else if string match -q "*util*" $current_dir
                echo "🔧"  # Utilities
            else if string match -q "*demo*" $current_dir; or string match -q "*example*" $current_dir
                echo "📋"  # Demo/Example
            else if string match -q "*tutorial*" $current_dir
                echo "📖"  # Tutorial
            else if string match -q "*work*" $current_dir
                echo "💼"  # Work
            else if string match -q "*personal*" $current_dir
                echo "👤"  # Personal
            else if string match -q "*school*" $current_dir; or string match -q "*study*" $current_dir
                echo "🎓"  # School/Study
            else if string match -q "*project*" $current_dir
                echo "🚀"  # Project
            # Detekce podle souborů v adresáři
            else if test -f package.json
                echo "📦"  # Node.js project
            else if test -f requirements.txt; or test -f setup.py; or test -f pyproject.toml
                echo "🐍"  # Python project
            else if test -f Dockerfile
                echo "🐳"  # Docker project
            else if test -f Cargo.toml
                echo "🦀"  # Rust project
            else if test -f go.mod
                echo "🐹"  # Go project
            else if test -f pom.xml; or test -f build.gradle
                echo "☕"  # Java project
            else if test -f Makefile
                echo "🔨"  # Make project
            else if test -f composer.json
                echo "🐘"  # PHP project
            else if test -f Gemfile
                echo "💎"  # Ruby project
            else if test -d .git
                echo "🌿"  # Git repository
            else if test -f README.md; or test -f README.rst; or test -f README.txt
                echo "📖"  # Documentation
            else
                echo "📁"  # Default folder
            end
    end
end
