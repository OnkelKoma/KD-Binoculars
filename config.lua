Config = {}

Config.Locale = 'da'                 -- 'en' | 'da'

-- Each item is its own pair of binoculars. Add as many as you like.
--   zoom        = { min, max } magnification (×)
--   modes       = vision modes you can cycle with E: 'normal', 'night', 'thermal'
--   rangefinder = laser distance + target type in the view
Config.Items = {
    binoculars = {
        zoom = { 2.0, 10.0 },
        modes = { 'normal' },
        rangefinder = false,
    },
    binoculars_pro = {
        zoom = { 2.0, 16.0 },
        modes = { 'normal', 'night', 'thermal' },
        rangefinder = true,
    },
}

-- Command for servers without an inventory (or for testing). false = off.
-- With requireItem = true the player must carry one of the items above (checked on the server).
Config.Command = { name = 'kikkert', item = 'binoculars', requireItem = true }

Config.Controls = {
    zoomSpeed    = 1.18,   -- magnification multiplier per scroll step
    smoothing    = 8.0,    -- how quickly the zoom glides to the target (higher = snappier)
    sensitivity  = 6.0,    -- mouse look speed at 1× (it slows down automatically when zoomed)
    maxPitch     = 70.0,   -- how far up/down you can look
}

-- Hand sway. It grows with magnification. Hold SHIFT to steady your breath for a few seconds.
Config.Sway = {
    enabled    = true,
    amount     = 0.35,
    holdBreath = 4.0,      -- seconds you can hold your breath
    recover    = 3.0,      -- seconds to recover fully
}

Config.Hud = {
    color  = '#ff4a3a',    -- LED colour of the readouts
    reticle = true,        -- centre reticle + mil scale
    compass = true,        -- heading tape at the top
}

Config.Rangefinder = {
    maxDistance = 1500.0,  -- metres
    unit        = 'm',     -- 'm' | 'yd'
}

Config.Block = {
    driver     = true,     -- drivers can't use binoculars (passengers can)
    swimming   = true,
    ragdoll    = true,
    dead       = true,
}

Config.Prop = {
    model = `prop_binoc_01`,
    bone  = 28422,
    offset = vec3(0.0, 0.0, 0.0),
    rot    = vec3(0.0, 0.0, 0.0),
}

Config.Anim = {
    dict = 'amb@world_human_binoculars@male@idle_b',
    name = 'idle_f',
    flag = 49,             -- upper body + loop
}

Config.HolsterWeapon = true -- put the current weapon away while looking
