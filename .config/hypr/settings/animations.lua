-- gothic curves

hl.curve("gothic", {
    type = "bezier",
    points = {
        { 0.16, 1.0 },
        { 0.3, 1.0 },
    },
})

hl.curve("smooth", {
    type = "bezier",
    points = {
        { 0.25, 0.1 },
        { 0.25, 1.0 },
    },
})

-- window animations

hl.animation({
    leaf = "windows",
    enabled = true,
    speed = 5,
    bezier = "gothic",
    style = "slide",
})

hl.animation({
    leaf = "windowsIn",
    enabled = true,
    speed = 5,
    bezier = "gothic",
    style = "popin 90%",
})

hl.animation({
    leaf = "windowsOut",
    enabled = true,
    speed = 4,
    bezier = "smooth",
    style = "popin 90%",
})

hl.animation({
    leaf = "windowsMove",
    enabled = true,
    speed = 5,
    bezier = "smooth",
})

-- fade

hl.animation({
    leaf = "fade",
    enabled = true,
    speed = 3,
    bezier = "smooth",
})

-- workspaces

hl.animation({
    leaf = "workspaces",
    enabled = true,
    speed = 5,
    bezier = "gothic",
    style = "slide",
})

-- borders

hl.animation({
    leaf = "border",
    enabled = true,
    speed = 3,
    bezier = "smooth",
})
