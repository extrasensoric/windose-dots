local mod = "SUPER"

for i = 1, 9 do
    hl.bind(mod .. " + " .. i, hl.dsp.focus({
        workspace = i,
    }))

    hl.bind(mod .. " + SHIFT + " .. i, hl.dsp.window.move({
        workspace = i,
    }))
end

-- прокрутка рабочих столов
hl.bind("SUPER + mouse_down", hl.dsp.focus({
    workspace = "e+1",
}))

hl.bind("SUPER + mouse_up", hl.dsp.focus({
    workspace = "e-1",
}))

-- перемещение окна мышью
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), {
    mouse = true,
})

-- изменение размера окна мышью
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), {
    mouse = true,
})
