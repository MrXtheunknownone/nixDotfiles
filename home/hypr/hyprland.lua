-- hl.env("LIBVA_DRIVER_NAME", "nvidia")
-- hl.env("__GLX_VENDOR_LIBRARY_NAME", "nvidia")
-- hl.env("WLR_NO_HARDWARE_CURSORS", "1")
-- hl.env("GBM_BACKEND", "nvidia-drm")
-- hl.env("XCURSOR_SIZE", "24")
-- hl.env("GDK_SCALE", "2") TODO TL: Maybe set this?
-- hl.env("HYPRCURSOR_SIZE", "24")

local terminal = "kitty"
local menu = "wofi --show drun || pkill wofi"
local rofi_menu = "bash /home/tim/.config/rofi/lcars-launch.sh"

local master_monitor = "eDP-1"

-- Monitors

-- Ultrawide (home)
hl.monitor({
    output = "desc:Iiyama North America PL4580DQ 1222642810142",
    mode = "5120x1440@120",
    position = "0x0",
    scale = "1.3333333"
})

-- Office: Dell left (WS1)
hl.monitor({
    output = "desc:Dell Inc. DELL U2412M 0FFXD39E3GYL",
    mode = "1920x1200@59.95",
    position = "0x0",
    scale = "1.0"
})

-- Office: Dell middle (WS2)
hl.monitor({
    output = "desc:Dell Inc. DELL U2412M YPPY07A70P3L",
    mode = "1920x1200@59.95",
    position = "1920x0",
    scale = "1.0"
})

hl.monitor({
    output = "eDP-1", -- Laptop Display
    mode = "1920x1200@60",
    position = "auto",
    scale = "1.0"
})

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- Autostart

local function start_whatsapp_in_tray()
    local first_window
    first_window = hl.on("window.open", function(window)
        if not window.class:lower():find("whatsapp", 1, true) then return end
        first_window:remove()
        local address = window.address:find("^0x") and window.address or "0x" .. window.address
        hl.dispatch(hl.dsp.window.close({ window = "address:" .. address }))
    end)
    hl.exec_cmd("whatsapp-electron")
end

hl.on("hyprland.start", function()
    start_whatsapp_in_tray()
    -- hl.exec_cmd("nm-applet")
    hl.exec_cmd("swaync")
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprlock")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hypridle")
    hl.exec_cmd("bash /home/tim/.config/hypr/workspace-manager.sh daemon")
    hl.exec_cmd("bash /home/tim/.config/hypr/wallpaper-manager.sh daemon")
    hl.exec_cmd("wayscriber --daemon")
    -- hl.exec_cmd("hyprctl setcursor nordic_cursors_scalable 24")
end)

-- Design

hl.config({
    general = {
        gaps_in = 1,
        gaps_out = 3,

        border_size = 1,

        col = {
            active_border = "rgba(a7c080ee)",
            inactive_border = "rgba(595959aa)"
        },

        resize_on_border = false,

        allow_tearing = true,

        layout = "dwindle"
    },

    decoration = {
        rounding = 7,
        rounding_power = 10,

        active_opacity = 0.94,

        shadow = {
            enabled = true,
            range = 4,
            render_power = 5,
            color = "rgba(1a1a1aee)"
        },

        blur = {
            enabled = true,
            size = 2,
            passes = 4,
            vibrancy = 0.1696
        }
    },
    animations = {
        enabled = true
    }
})

hl.config({
    decoration = {
        inactive_opacity = 0.9,
    }
})

hl.curve("easeOutQuint", { type = "bezier", points = { { 0.23, 1 }, { 0.32, 1 } } })
hl.curve("easeInOutCubic", { type = "bezier", points = { { 0.65, 0.05 }, { 0.36, 1 } } })
hl.curve("linear", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })
hl.curve("almostLinear", { type = "bezier", points = { { 0.5, 0.5 }, { 0.75, 1 } } })
hl.curve("quick", { type = "bezier", points = { { 0.15, 0 }, { 0.1, 1 } } })

-- Default springs
hl.curve("easy", { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "border", enabled = true, speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows", enabled = true, speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 4.1, spring = "easy", style = "popin 87%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.49, bezier = "linear", style = "popin 87%" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade", enabled = true, speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers", enabled = true, speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn", enabled = true, speed = 4, bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.5, bezier = "linear", style = "fade" })
hl.animation({ leaf = "fadeLayersIn", enabled = true, speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn", enabled = true, speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor", enabled = true, speed = 7, bezier = "quick" })

-- Rules


-- Tiling

hl.config({
    dwindle = {
        preserve_split = true,
    },
})

hl.config({
    master = {
        new_status = "master",
        orientation = "center",
        slave_count_for_center_master = 1,
        center_master_fallback = "left",
        always_keep_position = true
    },
})

hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})

-- Misc

hl.config({
    misc = {
        force_default_wallpaper = -1,
        disable_hyprland_logo   = false,
    },
})


-- Input

hl.config({
    input = {
        kb_layout    = "de",
        kb_variant   = "",
        kb_model     = "",
        kb_options   = "",
        kb_rules     = "",

        numlock_by_default = true,

        follow_mouse = 1,

        sensitivity  = 0.4, -- -1.0 - 1.0, 0 means no modification.

        natural_scroll = false,

        touchpad     = {
            natural_scroll = true,
            scroll_factor  = 0.3, -- TODO TL: This is device specific
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace"
})

hl.device({
    name        = "epic-mouse-v1",
    sensitivity = -0.5,
})

-- Keybindings

local mainMod = "SUPER"

hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.exec_cmd("hyprlock"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("systemctl suspend"))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())
hl.bind(mainMod .. " + SHIFT + M",
    hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + N", hl.dsp.exec_cmd("bash /home/tim/.config/hypr/workspace-manager.sh new"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("swaync-client --toggle-panel"))
hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
-- hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + Return", hl.dsp.exec_cmd(rofi_menu))
hl.bind(mainMod .. " + Space", hl.dsp.exec_cmd(rofi_menu .. " window"))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd("/home/tim/.config/waybar/launch.sh"))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd("vivaldi"))
hl.bind(mainMod .. " + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("pkill -9 waybar || waybar &"))

hl.bind(mainMod .. " + S", hl.dsp.exec_cmd('mkdir -p ~/images/screenshots && grim -g "$(slurp -d)" - | tee ~/images/screenshots/snippet_$(date +%d.%m.%Y_%H-%M-%S).png | wl-copy'))
hl.bind(mainMod .. " + ALT + S", hl.dsp.exec_cmd('grim -o "$(hyprctl monitors -j | jq -r \'.[] | select(.focused) | .name\')" - | swappy -f -'))
hl.bind(mainMod .. " + CTRL + S", hl.dsp.exec_cmd('pgrep -x wf-recorder && pkill -SIGINT wf-recorder || mkdir -p ~/Videos/recordings && wf-recorder -g "$(slurp)" -f ~/Videos/recordings/recording_$(date +%d.%m.%Y_%H-%M-%S).mp4'))

local TRANSPARENT_ACTIVE_OPACITY = 0.94
local TRANSPARENT_INACTIVE_OPACITY = 0.9
local function toggle_transparency()
    local isTransparent = hl.get_config("decoration.active_opacity") < 1.0
        or hl.get_config("decoration.inactive_opacity") < 1.0
    hl.config({
        decoration = {
            active_opacity = isTransparent and 1.0 or TRANSPARENT_ACTIVE_OPACITY,
            inactive_opacity = isTransparent and 1.0 or TRANSPARENT_INACTIVE_OPACITY
        }
    })
end

hl.bind(mainMod .. " + C", hl.dsp.exec_cmd("notify-send $(date +%T)"))
hl.bind(mainMod .. " + M", toggle_transparency)
hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("wayscriber --daemon-toggle"))
hl.bind(mainMod .. " + Z", hl.dsp.window.center())
hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ action = "toggle" }))

-- Move focus
hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))

-- Swap Windows
hl.bind(mainMod .. " + left", hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.window.swap({ direction = "down" }))

-- Resize
hl.bind(mainMod .. " + SHIFT + left", hl.dsp.window.resize({  x = -40, y = 0,   relative = true, repeating = true  }))
hl.bind(mainMod .. " + SHIFT + right", hl.dsp.window.resize({ x = 40,  y = 0,   relative = true, repeating = true  }))
hl.bind(mainMod .. " + SHIFT + up", hl.dsp.window.resize({    x = 0,   y = -40, relative = true, repeating = true  }))
hl.bind(mainMod .. " + SHIFT + down", hl.dsp.window.resize({  x = 0,   y = 40,  relative = true, repeating = true  }))

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
    local key = i % 10 -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + X", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + X", hl.dsp.window.move({ workspace = "special:magic" }))

-- Move active workspace to next/prev monitor
hl.bind(mainMod .. " + CTRL + right", hl.dsp.exec_cmd('bash -c \'hyprctl dispatch "hl.dsp.workspace.move({ workspace = $(hyprctl activeworkspace -j | jq .id), monitor = \\"+1\\" })"\' '))
hl.bind(mainMod .. " + CTRL + left",  hl.dsp.exec_cmd('bash -c \'hyprctl dispatch "hl.dsp.workspace.move({ workspace = $(hyprctl activeworkspace -j | jq .id), monitor = \\"-1\\" })"\' '))

-- Cycle workspaces
hl.bind(mainMod .. " + odiaeresis", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + adiaeresis", hl.dsp.focus({ workspace = "e-1" }))
-- Per-monitor workspace cycle (only cycles workspaces on the focused monitor)
hl.bind(mainMod .. " + ALT + H", hl.dsp.exec_cmd("bash /home/tim/.config/hypr/workspace-manager.sh cycle -1"))
hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd("bash /home/tim/.config/hypr/workspace-manager.sh cycle +1"))

local NORMAL_SCROLL_FACTOR = 1.0
local BOOSTED_SCROLL_FACTOR = 5.0
local function set_scroll_factor(factor)
    hl.config({ input = { scroll_factor = factor } })
    hl.exec_cmd("pkill -RTMIN+9 waybar")
end
set_scroll_factor(NORMAL_SCROLL_FACTOR)

hl.bind("SUPER_L", function() set_scroll_factor(BOOSTED_SCROLL_FACTOR) end, { non_consuming = true, ignore_mods = true, transparent = true })
hl.bind("SUPER_L", function() set_scroll_factor(NORMAL_SCROLL_FACTOR) end, { release = true, non_consuming = true, ignore_mods = true, transparent = true })

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
    { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
    { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })

-- Window rules

-- Wofi: let GTK CSS control shape (no compositor rounding) and keep fully opaque
hl.window_rule({
    name     = "wofi-no-rounding",
    match    = { class = "^wofi$" },
    rounding = 0,
})
hl.window_rule({
    name    = "wofi-opacity",
    match   = { class = "^wofi$" },
    opacity = "1.0 override 1.0 override",
})

-- Rofi is a Wayland layer surface (namespace: "rofi") — window_rule never fires.
-- Use layer_rule for what is controllable.
hl.layer_rule({
    name  = "rofi-noblur",
    match = { namespace = "rofi" },
    blur  = false,
})

hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },

    suppress_event = "maximize",
})

hl.window_rule({
    name    = "thunderbird_floats",
    match   = { class = "^thunderbird$", initial_title = "^Calendar Reminders$" },
    float = true,
    size = { 700, 500 },
})

hl.window_rule({
    name    = "file_browser",
    match   = { class = "^xdg-desktop-portal-gtk$" },
    float = true,
    size = { 1200, 750 },
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
    name     = "fix-xwayland-drags",
    match    = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },

    no_focus = true,
})

hl.config({
    xwayland = {
        -- This ensures xwayland does not scale because we want hyprland to do this
        force_zero_scaling = true
    }
})

-- Hyprland-run windowrule
hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },

    move  = "20 monitor_h-120",
    float = true,
})
