--------------------------------
------------ RULES -------------
--------------------------------

-- See https://wiki.hypr.land/configuring/core/rules/

-- Example window rules that are useful

hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.window_rule({
    name = "wow-forever",
    match = {
        title = "^World of Warcraft$",
    },
    fullscreen = true,
    content = "game",
    immediate = true,
    no_blur = true,
    no_shadow = true,
    no_anim = true,
    border_size = 0,
})

-- Moving a window to another workspace drops its fullscreen, and the rule above
-- only applies when WoW opens, so put it back once the move has settled.
local wowRefullscreenTimer
hl.on("window.move_to_workspace", function(moved)
    if not moved or moved.title ~= "World of Warcraft" then return end
    local address = moved.address
    wowRefullscreenTimer = hl.timer(function()
        for _, w in ipairs(hl.get_windows()) do
            if w.address == address and w.fullscreen ~= 2 then
                hl.dispatch(hl.dsp.window.fullscreen({ mode = "fullscreen", window = w }))
            end
        end
    end, { timeout = 100, type = "oneshot" })
end)

-- Tearing and NVIDIA support
-- See https://wiki.hypr.land/configuring/extra/tearing/
hl.config({
    general = {
        -- Needed for 'immediate = true' to cut input lag without V-Sync
        allow_tearing = true,
    },
    cursor = {
        -- Prevents the cursor flickering or vanishing over XWayland windows on NVIDIA
        no_hardware_cursors = true,
    },
})

-- Layer rules also return a handle.
-- local overlayLayerRule = hl.layer_rule({
--     name  = "no-anim-overlay",
--     match = { namespace = "^my-overlay$" },
--     no_anim = true,
-- })
-- overlayLayerRule:set_enabled(false)

hl.layer_rule({
    name  = "no-anim-qs-drawer",
    match = { namespace = "^qs-drawer-.*$" },
    no_anim = true,
})

-- Walker's layer covers the whole screen with its box in the middle, so popin
-- scales it from the center (a slide would move the whole screen-sized layer).
hl.layer_rule({
    name  = "popin-walker",
    match = { namespace = "^walker$" },
    animation = "popin 90%",
})

-- Ref https://wiki.hypr.land/configuring/core/rules/workspace-rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})

