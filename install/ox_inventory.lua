-- Add to ox_inventory/data/items.lua
-- Copy install/images/*.png to ox_inventory/web/images/

['binoculars'] = {
    label = 'Kikkert',            -- 'Binoculars'
    weight = 700,
    stack = false,
    close = true,
    consume = 0,
    description = 'Se langt væk. Scroll for at zoome.',
    client = { export = 'kd_binoculars.useItem' },
},

['binoculars_pro'] = {
    label = 'Pro-kikkert',        -- 'Pro Binoculars'
    weight = 900,
    stack = false,
    close = true,
    consume = 0,
    description = 'Med afstandsmåler, nattesyn og termisk syn.',
    client = { export = 'kd_binoculars.useItem' },
},
