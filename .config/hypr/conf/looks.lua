-----------------------
---- LOOK AND FEEL ----
-----------------------

-- Dune amber, lit from the top left: windows and tabbed groups share it
local amberBorder = { colors = { "rgba(ffdfaeee)", "rgba(e0b070ee)", "rgba(8a5f28ee)" }, angle = 45 }

-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/
hl.config({
    general = {
        gaps_in  = 5,
        gaps_out = 10,

        border_size = 2,

        col = {
            active_border   = amberBorder,
            inactive_border = "rgba(595959aa)",
        },

        -- Set to true to enable resizing windows by clicking and dragging on borders and gaps
        resize_on_border = true,

        -- Please see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Tearing/ before you turn this on
        allow_tearing = true, -- only for windows with the "immediate" rule (games, below)

        layout = "dwindle",
    },

    decoration = {
        rounding = 12,
        rounding_power = 4, -- valid range 2-10
        dim_inactive = false,
        dim_strength = 0.25,
        active_opacity = 1,
        inactive_opacity = 0.85,
        fullscreen_opacity = 1,
        blur = {
            contrast = 1,
            vibrancy = 1,
            new_optimizations = true,
            ignore_opacity = true,
            popups = true,
            popups_ignorealpha = 0.97,
            input_methods = true,
            size = 4,
            passes = 3,
        },
        shadow = {
            enabled = false,
            range = 15,
            render_power = 3,
        },
        -- Amber halo around the focused window only
        glow = {
            enabled = true,
            range = 18,
            render_power = 3,
            color = "rgba(e0b07066)",
            color_inactive = "rgba(00000000)",
        },
        -- Windows bend a little while dragged or resized; damping stops them swinging for long
        wobble = {
            enabled = true,
            intensity = 0.15,
            damping = 14,
        },
    },

    -- Tabbed groups (Super+G): same colors as the window borders, tab bar hidden for a lone window
    group = {
        col = {
            border_active   = amberBorder,
            border_inactive = "rgba(595959aa)",
        },
        groupbar = {
            font_family       = "JetBrainsMono Nerd Font",
            font_size         = 11,
            height            = 18,
            gradients         = true,
            disable_when_only = true,
            col = {
                active   = "rgba(e0b07099)",
                inactive = "rgba(59595999)",
            },
        },
    },

    animations = {
        enabled = true,
    },
})

-- Default curves and animations except the workspace ones, see https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 238.1191, dampening = 24.21279333 })

hl.animation({ leaf = "global",        enabled = true,  speed = 10,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 4.79, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 4.1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 1.49, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 4,    bezier = "easeOutQuint", style = "slide" })
-- Scratchpads drop in from the top
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "easeOutQuint", style = "slidefadevert -50%" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only": a lone tiled window (or a fullscreen-1 workspace) fills the screen
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
hl.window_rule({
    name  = "no-gaps-wtv1",
    match = { float = false, workspace = "w[tv1]" },
    border_size = 0,
    rounding    = 0,
})
hl.window_rule({
    name  = "no-gaps-f1",
    match = { float = false, workspace = "f[1]" },
    border_size = 0,
    rounding    = 0,
})

-- See https://wiki.hypr.land/Configuring/Layouts/Dwindle-Layout/ for more
hl.config({
    dwindle = {
        preserve_split = true, -- You probably want this
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Master-Layout/ for more
hl.config({
    master = {
        new_status = "master",
    },
})

-- See https://wiki.hypr.land/Configuring/Layouts/Scrolling-Layout/ for more
hl.config({
    scrolling = {
        fullscreen_on_one_column = true,
    },
})
