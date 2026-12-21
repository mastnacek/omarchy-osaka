-- Osaka (github.com/mastnacek/omarchy-osaka): ~/.config/hypr/osaka.lua → tenhle soubor,
-- v ~/.config/hypr/hyprland.lua na konci: require("hypr.osaka")

-- Kitty: průhledné pozadí bez rozmazání tapety. Na i5-2520M srazilo zátěž Hyprlandu
-- z 15–25 % na ~2 % CPU.
-- Motiv, který chce matné sklo, nastaví ve svém hyprland.lua osaka_kitty_frosted = true (načítá se dřív).
-- Načítá se jako poslední, takže blur zapne i přes přepínač Animations Off (ten ho vypíná).
if osaka_kitty_frosted then
  require("default.hypr.glass")()
else
  o.window("^(kitty)$", { no_blur = true })
end
osaka_kitty_frosted = nil -- ať příznak nepřežije reload do jiného motivu
