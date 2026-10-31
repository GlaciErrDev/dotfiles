-- Run Automator application ToggleLightDarkTheme
hs.hotkey.bind({}, "f6", function()
  hs.application.launchOrFocus("ToggleLightDarkTheme")
end)

-- Run "Toggle Sony WH-1000XM3" shortcut on F10 press
hs.hotkey.bind({}, "f10", function()
    hs.task.new("/usr/bin/shortcuts", nil, {"run", "Toggle Sony WH-1000XM3"}):start()
end)
