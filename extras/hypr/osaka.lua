-- Osaka (github.com/mastnacek/omarchy-osaka): ~/.config/hypr/osaka.lua → tenhle soubor,
-- v ~/.config/hypr/hyprland.lua na konci: require("hypr.osaka")

-- Kitty: průhledné pozadí bez rozmazání tapety. Na i5-2520M srazilo zátěž Hyprlandu
-- z 15–25 % na ~2 % CPU.
o.window("^(kitty)$", { no_blur = true })
