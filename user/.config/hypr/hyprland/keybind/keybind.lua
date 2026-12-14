-- ╭─────────────────────────────╮
-- │          Keybind            │
-- ╰─────────────────────────────╯

-- Super Key
local mainMod                       = "SUPER"

-- Terminal 
local terminal                      = "kitty"

-- File
local fileManager                   = "thunar"

-- Browser
local browser                       = "firefox"
local browser_shortcut              = "~/File/Script/shortcut/firefox-search.sh"

-- Lock
local lockscreen                    = "~/File/Script/hyprland/hyprlock/hyprlock-script.sh"
local lockidle                      = "~/File/Script/hyprland/hyprlock/hyprlock-idle.sh"

-- Menu
local menu                          = "wofi --show drun --insensitive"

-- Code
local code                          = "codium"

-- Vol
local volup                         = "~/File/Script/audio/vol.sh up"
local voldown                       = "~/File/Script/audio/vol.sh down"
local volmute                       = "~/File/Script/audio/vol.sh mute"

-- Mpvpaper
local mpvpaper                      = "~/File/Script/mpvpaper/mpvpaper.sh"

local mpvpaper_next                 = [[sh -c 'echo "{ \"command\": [\"playlist-next\"] }" | socat - /tmp/mpv-socket']]
local mpvpaper_prev                 = [[sh -c 'echo "{ \"command\": [\"playlist-prev\"] }" | socat - /tmp/mpv-socket']]
local mpvpaper_color                = [[sh -c 'echo "{ \"command\": [\"set_property\", \"saturation\", 70] }" | socat - /tmp/mpv-socket']]
local mpvpaper_reset                = [[sh -c 'echo "{ \"command\": [\"set_property\", \"saturation\", 0] }" | socat - /tmp/mpv-socket']]

local mpvpaper_menu                 = "~/File/Script/mpvpaper/mpvpaper-menu.sh"

-- Screenshot
local screenshot                    = "~/File/Script/screenshot/ss.sh fullss"
local screenshot_area               = "~/File/Script/screenshot/ss.sh cropss"

-- Workspace
local workspace_tran                = "~/File/Script/hyprland/workspace/workspacetransparant.sh"
local workspace_list                = "~/File/Script/hyprland/workspace/listworkspace.sh"

local workspace_zoom_reset          = "~/File/Script/hyprland/zoom/zoom-workspace.sh zoomreset"
local workspace_zoom_in             = "~/File/Script/hyprland/zoom/zoom-workspace.sh zoomin"
local workspace_zoom_out            = "~/File/Script/hyprland/zoom/zoom-workspace.sh zoomout"

-- Clipboard
local clipboard                     = "~/.config/quickshell/scripts/UwU-shell clipboard"

-- Task Manager
local taskmanager                   = "~/File/Script/hyprland/taskmanager/taskmanager.sh"


-- Quickshell
local qs_shell                      = "~/.config/quickshell/scripts/UwU-shell"

-- music bar
local music_bar                     = "foot -c \"$HOME/File/Software/App/foot/foot.ini\" --app-id=foot-music sh -c 'cava -p \"$HOME/File/Software/App/cava/kitty-music-config\"'"

-- Make every global bind active inside submaps automatically
local original_bind = hl.bind
hl.bind = function(keys, action, opts)
    opts = opts or {}
    if opts.submap_universal == nil then
        opts.submap_universal = true
    end
    return original_bind(keys, action, opts)
end

-- | A keybind |
-- Vol
hl.bind(mainMod .. " + CTRL + A",        hl.dsp.exec_cmd(volup), { submap_universal = true })
hl.bind(mainMod .. " + SHIFT + A", hl.dsp.exec_cmd(voldown), { submap_universal = true })
hl.bind(mainMod .. " + ALT + A",hl.dsp.exec_cmd(volmute), { submap_universal = true })





-- | B keybind |
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(qs_shell .. " quicksettings"), { submap_universal = true })





-- | C keybind |
-- codium
hl.bind(mainMod .. " + CTRL + C", hl.dsp.exec_cmd(code))

-- Special Hmm
hl.bind(mainMod .. " + C", hl.dsp.workspace.toggle_special("Hmm"), { submap_universal = true })
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.window.move({ workspace = "special:Hmm" }))

-- Hmm Music
hl.bind(mainMod .. " + ALT + C", hl.dsp.exec_cmd(music_bar))
hl.bind(mainMod .. " + ALT + C", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.window.resize({ window = \"class:music-mpv\", x = 1280, y = 720 })'"))
hl.bind(mainMod .. " + ALT + C", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.window.move({ window = \"class:music-mpv\", x = 100, y = 100 })'"))


-- | D keybind |
-- Special workspace
-- Toggle Hmph, then focus Term3 only when the workspace was just opened
hl.bind(mainMod .. " + D", function()
    hl.dispatch(hl.dsp.workspace.toggle_special("Hmph"))

    -- Small delay so the workspace state is updated before we check
    hl.timer(function()
        local w = hl.get_active_window()
        -- Opened: the active window lives in special:Hmph
        -- Closed: the active window is on a normal workspace, so skip
        if w ~= nil and w.workspace ~= nil and w.workspace.name == "special:Hmph" then
            hl.dispatch(hl.dsp.focus({ window = "class:^Term3$" }))
        end
    end, { timeout = 50, type = "oneshot" })
end, { submap_universal = true })
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.window.move({ workspace = "special:Hmph" }))

-- MPVPaper (Wallpaper)
hl.bind(mainMod .. " + CTRL + SHIFT + D",
    hl.dsp.exec_cmd(mpvpaper))

hl.bind("CTRL + ALT + D",
    hl.dsp.exec_cmd(mpvpaper_next))

hl.bind("CTRL + ALT + A",
    hl.dsp.exec_cmd(mpvpaper_prev))

hl.bind(mainMod .. " + CTRL + ALT + S",
    hl.dsp.exec_cmd(mpvpaper_color))

hl.bind(mainMod .. " + CTRL + ALT + W",
    hl.dsp.exec_cmd(mpvpaper_reset))

hl.bind(mainMod .. " + CTRL + D",
    hl.dsp.exec_cmd(mpvpaper_menu))





-- | E keybind |

-- File Manager
hl.bind(mainMod .. " + CTRL + E", hl.dsp.exec_cmd(fileManager))

-- Special workspace
hl.bind(mainMod .. " + E", hl.dsp.workspace.toggle_special("UwU"), { submap_universal = true })
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.window.move({ workspace = "special:UwU" }))





-- | F keybind |
-- Fullscreen
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen(), { submap_universal = true })

-- Firefox
hl.bind(mainMod .. " + CTRL + F",
    hl.dsp.exec_cmd(browser))

hl.bind(mainMod .. " + CTRL + SHIFT + F",
    hl.dsp.exec_cmd(browser_shortcut))





-- | G keybind |






-- | H keybind |





-- | I keybind |





-- | J keybind |






-- | K keybind |
-- #TEMP Tablet
hl.bind(mainMod .. " + K", hl.dsp.exec_cmd("~/File/Temp/tablet/lock.sh normal"))
hl.bind(mainMod .. " + CTRL + K", hl.dsp.exec_cmd("~/File/Temp/tablet/lock.sh idle"))





-- | L keybind |
-- Lockscreen
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(lockscreen), { submap_universal = true })
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd(lockidle), { submap_universal = true })






-- | M keybind |




-- | N keybind |





-- | O keybind |
hl.bind(mainMod .. " + O", hl.dsp.exec_cmd(qs_shell .. " overlays"), { submap_universal = true })



-- | P keybind |

-- #TEMP 
hl.bind(mainMod .. " + CTRL + SHIFT + P", hl.dsp.exec_cmd("~/File/Script/Temp/booting.sh"))




-- | Q keybind |
-- Close Window
hl.bind(mainMod .. " + ALT + Q", hl.dsp.window.close(), { submap_universal = true })





-- | R keybind |
-- Menu
-- | Quickshell |
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(qs_shell .. " launcher"), { submap_universal = true })
hl.bind(mainMod .. " + CTRL + R", hl.dsp.exec_cmd(qs_shell .. " dashboard toggle"), { submap_universal = true })





-- | S keybind |
-- Special workspace (magic)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"), { submap_universal = true })
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Screenshot
hl.bind(mainMod .. " + CTRL + SHIFT + S",
    hl.dsp.exec_cmd(screenshot), { submap_universal = true })

hl.bind(mainMod .. " + CTRL + S",
    hl.dsp.exec_cmd(screenshot_area), { submap_universal = true })





-- | T keybind |
-- Terminal
hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))

-- Transparant
hl.bind(mainMod .. " + SHIFT + T",
    hl.dsp.exec_cmd(workspace_tran))





-- | U keybind |





-- | V keybind |
-- Clipboard
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(clipboard), { submap_universal = true })

-- | W keybind |

hl.bind(mainMod .. " + CTRL + W", hl.dsp.exec_cmd(qs_shell .. " workspaces"), { submap_universal = true })

-- Empty workspace
hl.bind(mainMod .. " + W", hl.dsp.focus({ workspace = "empty" }), { submap_universal = true })
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.window.move({ workspace = "empty" }))

-- Monitor
hl.bind("ALT + CTRL + W", hl.dsp.focus({ monitor = "+1" }))

-- | X keybind |
-- Float
hl.bind(mainMod .. " + CTRL + X", hl.dsp.window.float({ action = "toggle" }))

-- Special terminal
hl.bind(mainMod .. " + X", hl.dsp.workspace.toggle_special("UxU"), { submap_universal = true })
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.window.move({ workspace = "special:UxU" }))





-- | Y keybind |





-- | Z keybind |
-- Zoom
hl.bind(mainMod .. " + CTRL + Z",
    hl.dsp.exec_cmd(workspace_zoom_in), { submap_universal = true })

hl.bind(mainMod .. " + CTRL + SHIFT + Z",
    hl.dsp.exec_cmd(workspace_zoom_out ), { submap_universal = true })

hl.bind(mainMod .. " + Z",
    hl.dsp.exec_cmd(workspace_zoom_reset ), { submap_universal = true })









-- | Special keybind |
-- Task Manager
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd(taskmanager), { submap_universal = true })

-- Arrow
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- workspace switch 1-10
for i = 1, 10 do
    local key = i % 10

    hl.bind(mainMod .. " + " .. key,
        hl.dsp.focus({ workspace = i }))

    hl.bind(mainMod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i }))
end


-- workspace switch 11-15
for i = 1, 5 do
    local key = i

    hl.bind(mainMod .. " + CTRL + " .. key,
        hl.dsp.focus({ workspace = i + 10 }))

    hl.bind(mainMod .. " + CTRL + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i + 10 }))
end


-- workspace switch 16-20
for i = 1, 5 do
    local key = i

    hl.bind(mainMod .. " + ALT + " .. key,
        hl.dsp.focus({ workspace = i + 15 }))

    hl.bind(mainMod .. " + ALT + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = i + 15 }))
end

-- workspace scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e+1" }))

-- workspace key
hl.bind("ALT + CTRL + Tab", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("ALT + CTRL + SHIFT + Tab", hl.dsp.focus({ workspace = "e-1" }))

-- alt + tab
hl.bind("ALT + Tab", hl.dsp.window.cycle_next({ next = true }), { submap_universal = true })
hl.bind("ALT + SHIFT + Tab", hl.dsp.window.cycle_next({ next = false }), { submap_universal = true })

-- WINDOW DRAG / RESIZE
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Submap
-- Helper: switch to a submap and send a notification
local function enter_submap(name, label)
    return function()
        hl.dispatch(hl.dsp.submap(name))
        hl.dispatch(hl.dsp.exec_cmd("notify-send 'Submap' 'Entered: " .. label .. "'"))
    end
end

-- Helper: send a shortcut to the active window
local function send(mods, key)
    return hl.dsp.send_shortcut({ mods = mods, key = key })
end

-- Restore the normal hl.bind before defining submaps
hl.bind = original_bind

-- Enter the intermediate submap with SUPER + J
hl.bind("SUPER + G", enter_submap("m_menu", "m_menu"))

-- Intermediate submap: only registered keys work, everything else is blocked
hl.define_submap("m_menu", function()
    -- X: enter the "x_mode" submap
    hl.bind("x", enter_submap("x_mode", "x_mode"))

    -- Y: enter the "y_mode" submap
    hl.bind("y", enter_submap("y_mode", "y_mode"))

    -- Exit with SUPER + ESC
    hl.bind("SUPER + escape", hl.dsp.submap("reset"))

    -- Any other key: block it and notify (keep this LAST)
    hl.bind("catchall", hl.dsp.exec_cmd("notify-send 'Submap m_menu' 'Key not registered'"))
end)

-- Target submap for X (excalidraw)
hl.define_submap("x_mode", function()
    -- Remapped keys
    hl.bind("s", send("CTRL", "equal"), { repeating = true })  -- s -> Ctrl + + (hold to repeat)
    hl.bind("a", send("CTRL", "minus"), { repeating = true })  -- a -> Ctrl + - (hold to repeat)
    hl.bind("d", send("CTRL", "0"))       -- d -> Ctrl + 0
    hl.bind("b", send("", "p"))           -- b -> p

    -- Exit with SUPER + ESC
    hl.bind("SUPER + escape", hl.dsp.submap("reset"))
end)

-- Y mode: normal keys keep working, only WASD is remapped to arrows
hl.define_submap("y_mode", function()
    -- repeating = true so holding the key keeps moving
    hl.bind("w", send("", "Up"),    { repeating = true })
    hl.bind("s", send("", "Down"),  { repeating = true })
    hl.bind("a", send("", "Left"),  { repeating = true })
    hl.bind("d", send("", "Right"), { repeating = true })

    -- Exit with SUPER + ESC
    hl.bind("SUPER + escape", hl.dsp.submap("reset"))

    -- No catchall here on purpose: unregistered keys pass through normally
end)