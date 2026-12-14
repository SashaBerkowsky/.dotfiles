-- Kanagawa palette, kept in sync with quickshell/themes/Theme.qml

local M = {}

M.colors = {
    bgDarker    = "16161D", -- sumiInk0
    bg          = "1F1F28", -- sumiInk3
    bgLight     = "2A2A37", -- sumiInk4
    bgHighlight = "363646", -- sumiInk5
    border      = "54546D", -- sumiInk6

    fg          = "DCD7BA", -- fujiWhite
    fgMuted     = "C8C093", -- oldWhite
    fgDim       = "727169", -- fujiGray

    selection   = "2D4F67", -- waveBlue2
    blue        = "7E9CD8", -- crystalBlue
    cyan        = "7AA89F", -- waveAqua2
    green       = "98BB6C", -- springGreen
    yellow      = "E6C384", -- carpYellow
    orange      = "FFA066", -- surimiOrange
    red         = "E46876", -- waveRed
    purple      = "957FB8", -- oniViolet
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
