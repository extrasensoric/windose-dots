local mainMod = "SUPER"
local function set_power(profile, fx)
  os.execute("powerprofilesctl set " .. profile .. " &")
  hl.config({
    animations = { enabled = fx },
    decoration = {
      blur = { enabled = fx },
      shadow = { enabled = fx },
    },
  })
  os.execute('notify-send -t 1200 "Power" "' .. profile .. '" &')
end

hl.bind("SUPER + F2", function() set_power("power-saver", false) end)
hl.bind("SUPER + F3", function() set_power("balanced", true) end)
hl.bind("SUPER + F4", function() set_power("performance", false) end)


local terminal = "kitty"
local browser = "firefox"
local fileManager = "thunar"
local menu = os.getenv("HOME") .. "/.local/bin/app-menu"

hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-lock"))


hl.bind(mainMod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q", hl.dsp.window.close())

hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(menu))

hl.bind(mainMod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.exit())
hl.bind(mainMod .. " + SHIFT + R", hl.dsp.reload_config())
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-snip"))
hl.bind("Print", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-snip"))

hl.bind(mainMod .. " + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

os.execute("pkill -f 'cliphist store' || true")
os.execute("wl-paste --type text --watch cliphist store &")
os.execute("wl-paste --type image --watch cliphist store &")

hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/clip-pick"))
hl.bind("CTRL + SHIFT + Escape", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-taskmgr"))
hl.bind("SUPER + N", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-memo"))
hl.bind("SUPER + G", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-pet"))
hl.bind("SUPER + M", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-clicker"))
hl.bind("SUPER + H", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-keys"))
hl.bind("SUPER + code:133", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-winmenu"), { release = true })
hl.bind("SUPER + SPACE", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-winmenu"))
hl.bind("SUPER + W", hl.dsp.exec_cmd(os.getenv("HOME") .. "/.local/bin/windose-wave"))
