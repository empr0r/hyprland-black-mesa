-- Black Mesa desktop: migrated from hyprland.conf for Hyprland 0.57+.
-- Original bindings and amber theme: github.com/empr0r/hyprland-black-mesa
local mod = "SUPER"
local terminal = "kitty"
local launcher = "wofi --show drun"

hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
        sensitivity = 0,
        touchpad = { disable_while_typing = false },
    },
    general = {
        gaps_in = 6,
        gaps_out = 12,
        border_size = 2,
        layout = "dwindle",
        col = {
            active_border = { colors = { "rgb(fa9c1e)", "rgb(ffcc66)" }, angle = 45 },
            inactive_border = "rgb(1a1a1a)",
        },
    },
    decoration = {
        rounding = 6,
        blur = { enabled = false },
    },
    animations = { enabled = true },
    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
    },
})

hl.curve("ease", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1.0 } } })
hl.animation({ leaf = "windows",    enabled = true, speed = 6, bezier = "ease" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "ease" })
hl.animation({ leaf = "border",     enabled = true, speed = 5, bezier = "ease" })
hl.animation({ leaf = "fade",       enabled = true, speed = 5, bezier = "ease" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "ease" })

-- Runs once per session, not each time the config is reloaded.
hl.on("hyprland.start", function()
    hl.exec_cmd('bash "$HOME/.config/hypr/scripts/autostart.sh"')
end)

-- Launch / session. Super+E retains your Thunar choice from the Lua config.
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + Space", hl.dsp.exec_cmd(launcher))
hl.bind(mod .. " + E", hl.dsp.exec_cmd("thunar"))
hl.bind(mod .. " + SHIFT + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + R", hl.dsp.reload_config())

-- IJKL focus and window movement.
for key, direction in pairs({ J = "left", L = "right", I = "up", K = "down" }) do
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ direction = direction }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ direction = direction }))
end

-- Old "fullscreen, 1" means maximize while retaining gaps and the bar.
hl.bind(mod .. " + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.float({ action = "toggle" }))

for workspace = 1, 10 do
    local key = tostring(workspace % 10)
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = workspace }))
    hl.bind(mod .. " + SHIFT + " .. key,
        hl.dsp.window.move({ workspace = workspace, follow = true }))
end

-- Screenshots: selection cancellation does not open an empty Swappy window.
hl.bind("Print", hl.dsp.exec_cmd('bash "$HOME/.config/hypr/scripts/screenshot.sh" full'))
hl.bind("SHIFT + Print", hl.dsp.exec_cmd('bash "$HOME/.config/hypr/scripts/screenshot.sh" region'))

-- PipeWire volume. Only volume changes repeat when held; mute toggles once.
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%+"), { repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), { repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"))
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))

hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
