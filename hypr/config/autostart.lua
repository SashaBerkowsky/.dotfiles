-------------------
---- AUTOSTART ----
-------------------

-- See https://wiki.hypr.land/configuring/core/autostart/

-- Autostart necessary processes (like notifications daemons, status bars, etc.)
-- Or execute your favorite apps at launch like this:
--
hl.on("hyprland.start", function ()
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("walker --gapplication-service")
    hl.exec_cmd("qs")
    hl.exec_cmd("udiskie --automount --notify") -- mounts USB drives and notifies through qs
    hl.exec_cmd("sleep 3 && arch-update --tray")
--   hl.exec_cmd("kitty")
--   hl.exec_cmd("nm-applet")
--   hl.exec_cmd("waybar & hyprpaper & firefox")
end)
