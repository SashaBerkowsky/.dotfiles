-- Kanagawa Dragon palette, kept in sync with quickshell/themes/Theme.qml

local M = {}

M.colors = {
    bgDarker    = "12120f", -- dragonBlack1
    bg          = "181616", -- dragonBlack3
    bgLight     = "282727", -- dragonBlack4
    bgHighlight = "393836", -- dragonBlack5
    border      = "625e5a", -- dragonBlack6

    fg          = "c5c9c5", -- dragonWhite
    fgMuted     = "C8C093", -- oldWhite
    fgDim       = "737c73", -- dragonAsh

    selection   = "393836", -- dragonBlack5
    blue        = "8ba4b0", -- dragonBlue2
    cyan        = "8ea4a2", -- dragonAqua
    green       = "87a987", -- dragonGreen
    yellow      = "c4b28a", -- dragonYellow
    orange      = "b6927b", -- dragonOrange
    red         = "c4746e", -- dragonRed
    purple      = "8992a7", -- dragonViolet
}

-- Hyprland colour string from a palette hex and an alpha byte ("ff" = opaque).
function M.rgba(hex, alpha)
    return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

M.fontFamily = "Roboto Condensed"

local c = M.colors

M.activeBorder   = { colors = { M.rgba(c.blue), M.rgba(c.purple) }, angle = 45 }
M.inactiveBorder = M.rgba(c.border, "aa")
M.shadow         = 0xb0000000 -- same as quickshell Theme.shadow

return M
