hl.window_rule({
    match = {
        class = ".*",
    },
    suppress_event = "maximize",
})

hl.window_rule({
    match = {
        class = "^$",
        title = "^$",
        xwayland = 1,
        float = 1,
        fullscreen = 0,
        pin = 0,
    },
    suppress_event = "activate activatefocus",
    no_initial_focus = true,
})

hl.window_rule({
    match = {
        initial_class = "^(spotify)$",
    },
    workspace = "special:music",
})

hl.window_rule({
    name  = "kdeconnect-laserpointer",
    match = { class = "^org\\.kde\\.kdeconnect\\.daemon$" },

    float            = true,
    fullscreen_state = "0 2",
    move             = "0 0",
    size             = "monitor_w monitor_h",
    pin              = true,

    no_blur     = true,
    no_shadow   = true,
    no_dim      = true,
    no_anim     = true,
    no_focus    = true,
    border_size = 0,
    rounding    = 0,
})
