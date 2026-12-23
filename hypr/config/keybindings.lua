---------------------
---- KEYBINDINGS ----
---------------------

local default = require("config.defaults")

local mainMod = "ALT_L"

-- Example binds, see https://wiki.hypr.land/configuring/core/binds/ for more
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(default.terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
-- hl.bind(mainMod .. " + M", hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(default.fileManager))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(default.browser))
hl.bind(mainMod .. " + F", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + SPACE", hl.dsp.exec_cmd(default.menu))
hl.bind(mainMod .. " + O", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + V", hl.dsp.layout("togglesplit"))    -- dwindle only
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("qs ipc call mainDrawer toggle"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("walker -m menus:wallpapers"), {
  description = "Pick a wallpaper",
})
hl.bind(mainMod .. " + S", hl.dsp.exec_cmd("hyprshot -m region --clipboard-only"), {
  description = "Screenshot selected region to clipboard",
})
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd("qs ipc call powerDrawer toggle"), {
  description = "Open power drawer menu",
})
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("qs ipc call tooltip toggle network"), {
  description = "Toggle network drawer",
})
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("qs ipc call tooltip toggle bluetooth"), {
  description = "Toggle bluetooth drawer",
})
hl.bind(mainMod .. " + SHIFT + CTRL + N", hl.dsp.exec_cmd("qs ipc call connectivity toggleWifi"), {
  description = "Toggle Wi-Fi on/off",
})
hl.bind(mainMod .. " + SHIFT + CTRL + B", hl.dsp.exec_cmd("qs ipc call connectivity toggleBluetooth"), {
  description = "Toggle Bluetooth on/off",
})
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("qs ipc call tooltip toggle notifications"), {
  description = "Toggle notifications drawer",
})
hl.bind(mainMod .. " + SHIFT + CTRL + M", hl.dsp.exec_cmd("qs ipc call notifications toggle"), {
  description = "Toggle notification popups (do not disturb)",
})

-- Move focus with mainMod + hjkl
hl.bind(mainMod .. " + h",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))

-- Move active window with mainMod + SHIFT + hjkl (vim directions)
hl.bind(mainMod .. " + SHIFT + h", hl.dsp.window.move({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + j", hl.dsp.window.move({ direction = "down" }))
hl.bind(mainMod .. " + SHIFT + k", hl.dsp.window.move({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + l", hl.dsp.window.move({ direction = "right" }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,             hl.dsp.focus({ workspace = i}))
    hl.bind(mainMod .. " + SHIFT + " .. key,     hl.dsp.window.move({ workspace = i }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + X",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.window.move({ workspace = "special:magic" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Jump back to the last used workspace with mainMod + TAB (press again to return)
hl.bind(mainMod .. " + TAB", hl.dsp.focus({ workspace = "previous" }))

-- Cycle through existing workspaces with mainMod + [ and ]
hl.bind(mainMod .. " + bracketleft",  hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + bracketright", hl.dsp.focus({ workspace = "e+1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })
