-- Wallpaper switcher: `walker -m menus:wallpapers` (mainMod + Shift + W).
-- Lists ~/.dotfiles/wallpapers with a preview of the selected image; Enter sets
-- it with awww. Needs the elephant menus provider (AUR: elephant-menus).

Name = "wallpapers"
NamePretty = "Wallpapers"
Icon = "preferences-desktop-wallpaper"
Description = "Set a wallpaper from the dotfiles"
SearchName = true
-- Re-read the folder each time, so new wallpapers show up and the current one is marked.
Cache = false
Action = "awww img --transition-type grow --transition-pos 0.5,0.5 --transition-duration 1 --transition-fps 60 '%VALUE%'"

local dir = os.getenv("HOME") .. "/.dotfiles/wallpapers"

local function current()
    local handle = io.popen("awww query 2>/dev/null")
    if not handle then return "" end
    local out = handle:read("*a")
    handle:close()
    return out:match("image: ([^\n]+)") or ""
end

-- "a_tree_and_a_rock.png" -> "A tree and a rock"
local function pretty(file)
    local name = file:gsub("%.[^.]+$", ""):gsub("[_-]+", " ")
    return (name:gsub("^%l", string.upper))
end

function GetEntries()
    local entries = {}
    local active = current()
    local handle = io.popen("find '" .. dir .. "' -maxdepth 1 -type f \\( -iname '*.jpg' -o -iname '*.jpeg'"
        .. " -o -iname '*.png' -o -iname '*.webp' -o -iname '*.gif' -o -iname '*.bmp' \\) 2>/dev/null | sort")
    if not handle then return entries end

    for path in handle:lines() do
        local file = path:match("([^/]+)$")
        table.insert(entries, {
            Text = pretty(file),
            Subtext = path == active and "current" or file,
            Value = path,
            Icon = path,
            Preview = path,
            PreviewType = "file",
        })
    end
    handle:close()
    return entries
end
