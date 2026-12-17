<div align="center">

# 🔭 KD-Binoculars

**Free, realistic binoculars for FiveM: a real lens view, smooth zoom, a rangefinder, night vision and thermal.**

Use the item and your character lifts a pair of binoculars to their eyes. Scroll to zoom, look around with the mouse, and hold your breath to steady your hands.

![FiveM](https://img.shields.io/badge/FiveM-cerulean-f40552?style=flat-square)
![Lua](https://img.shields.io/badge/Lua-5.4-2C2D72?style=flat-square&logo=lua)
![ox_inventory](https://img.shields.io/badge/ox__inventory-supported-1e1e1e?style=flat-square)
![QBox](https://img.shields.io/badge/QBox-supported-6c5ce7?style=flat-square)
![QBCore](https://img.shields.io/badge/QBCore-supported-d63031?style=flat-square)
![ESX](https://img.shields.io/badge/ESX-supported-0984e3?style=flat-square)
![Standalone](https://img.shields.io/badge/Standalone-supported-636e72?style=flat-square)
![License](https://img.shields.io/badge/license-MIT-green?style=flat-square)

<img src="docs/images/preview_en.jpg" alt="Looking through KD-Binoculars: the double lens view with compass, reticle, zoom bar and rangefinder" width="820">

<sub>The pro binoculars at 7.4× with the rangefinder locked on a vehicle 243 m away.</sub>

</div>

---

## ✨ Features

- **A real binocular view.** Two lenses merge into one view with soft edges and shading, and the screen fades to black while the binoculars come up.
- **Prop and animation.** Your character holds `prop_binoc_01` up to their eyes and turns with the camera, so other players see exactly where you're looking.
- **Smooth zoom** with the scroll wheel. It glides between steps and makes a soft mechanical click. Mouse speed drops as you zoom in, so aiming stays precise at 16×.
- **Hand sway.** The view shakes slightly, like real hands do. Hold **SHIFT** to hold your breath and steady it for a few seconds. Hold it too long and you'll gasp.
- **Rangefinder** with distance and target type (person, vehicle, object, terrain).
- **Night vision and thermal**, switched with **E**.
- **Display:** compass tape with heading, mil-scale reticle, zoom bar, pitch angle and magnification. Pick any LED colour, or press **H** to hide it all.
- **Higher detail at a distance.** Buildings and objects far away stay sharp while you're zoomed in.
- **Two items included:** normal binoculars (2–10×) and pro binoculars (2–16× with rangefinder, night vision and thermal). Add as many of your own as you like in the config.
- **Works with ox_inventory, QBCore, Qbox, ESX and standalone.** No dependencies.
- **Safe:** blocked for drivers (passengers can use them), when swimming, ragdolling or dead. The binoculars are put away if the item leaves your inventory.
- **Locales:** English and Danish included.

---

## 📦 Requirements

| | |
|---|---|
| **Required** | Nothing |
| **Optional** | [ox_inventory](https://github.com/overextended/ox_inventory) · [qb-core](https://github.com/qbcore-framework/qb-core) · [qbx_core](https://github.com/Qbox-project/qbx_core) · [es_extended](https://github.com/esx-framework/esx_core) · [ox_lib](https://github.com/overextended/ox_lib) (notifications) |

---

## 🚀 Installation

1. **Download** the [latest release](../../releases/latest) and extract it.
2. Rename the folder to `kd_binoculars` if needed and drop it into your `resources` folder.
3. Add it to your `server.cfg` **after** your framework and inventory:
   ```cfg
   ensure kd_binoculars
   ```
4. Add the items to your inventory (below) and copy `install/images/*.png` into your inventory's image folder.
5. Restart your server and use the item.

> [!NOTE]
> The resource folder must be named `kd_binoculars`, because the ox_inventory item calls `kd_binoculars.useItem`.

### ox_inventory (ESX, QBCore, Qbox)

Add to `ox_inventory/data/items.lua` (also in [`install/ox_inventory.lua`](install/ox_inventory.lua)):

```lua
['binoculars'] = {
    label = 'Binoculars',
    weight = 700,
    stack = false,
    close = true,
    consume = 0,
    client = { export = 'kd_binoculars.useItem' },
},

['binoculars_pro'] = {
    label = 'Pro Binoculars',
    weight = 900,
    stack = false,
    close = true,
    consume = 0,
    client = { export = 'kd_binoculars.useItem' },
},
```

### QBCore without ox_inventory

Add the lines from [`install/qb-core.lua`](install/qb-core.lua) to `qb-core/shared/items.lua`. The items are registered as usable automatically.

### ESX without ox_inventory

Run [`install/esx.sql`](install/esx.sql). The items are registered as usable automatically.

### Standalone

Use the `/kikkert` command (rename it in the config). Set `requireItem = false` if you have no inventory at all.

---

## 🎮 Controls

| Action | Key |
|---|---|
| Zoom in / out | **Scroll wheel** |
| Look around | **Mouse** |
| Switch vision mode (pro) | **E** |
| Hold your breath | **SHIFT** (hold) |
| Hide the display | **H** |
| Put the binoculars away | **Right mouse button**, **ESC** or **Backspace**, or use the item again |

---

## ⚙️ Configuration

Everything is in [`config.lua`](config.lua).

```lua
Config.Locale = 'en'                 -- 'en' | 'da'

Config.Items = {
    binoculars = {
        zoom = { 2.0, 10.0 },        -- min / max magnification
        modes = { 'normal' },        -- 'normal' | 'night' | 'thermal'
        rangefinder = false,
    },
    binoculars_pro = {
        zoom = { 2.0, 16.0 },
        modes = { 'normal', 'night', 'thermal' },
        rangefinder = true,
    },
}

Config.Command = { name = 'kikkert', item = 'binoculars', requireItem = true }   -- false = no command
```

### Feel

```lua
Config.Controls = {
    zoomSpeed   = 1.18,    -- magnification multiplier per scroll step
    smoothing   = 8.0,     -- how quickly the zoom glides
    sensitivity = 6.0,     -- mouse speed at 1× (slows down automatically when zoomed)
    maxPitch    = 70.0,
}

Config.Sway = {
    enabled    = true,
    amount     = 0.35,     -- degrees of hand sway
    holdBreath = 4.0,      -- seconds you can hold your breath
    recover    = 3.0,
}
```

### Display

```lua
Config.Hud = {
    color   = '#ff4a3a',   -- LED colour of the readouts
    reticle = true,
    compass = true,
}

Config.Rangefinder = { maxDistance = 1500.0, unit = 'm' }   -- 'm' | 'yd'
```

The prop, bone, offsets, animation and blocked situations can be changed in `Config.Prop`, `Config.Anim` and `Config.Block`.

---

## 🔌 API

### Client exports

```lua
exports.kd_binoculars:Open('binoculars_pro')   -- open a specific pair (toggles if already open)
exports.kd_binoculars:Close()
exports.kd_binoculars:IsActive()               -- true while looking through them
```

### Server → client

```lua
TriggerClientEvent('kd_binoculars:use', source, 'binoculars')
TriggerClientEvent('kd_binoculars:close', source)
```

### State bag

```lua
-- false, or the item name while a player is using binoculars (replicated to everyone)
Player(source).state.binoculars
```

Handy for police scripts ("someone is watching"), stealth missions or blocking other actions while a player is looking.

---

## 🧪 Structure

```
kd_binoculars/
├── client/      camera, zoom, sway, rangefinder, prop + animation, framework bridge
├── server/      usable items (ESX / QBCore) and the command item check
├── locales/     da, en
├── shared/      locale helper
├── web/         lens overlay (vanilla JS/CSS/SVG, no build step)
├── install/     item snippets + inventory images
└── config.lua
```

> **Tip:** open `web/index.html?preview=1` in your browser to preview the overlay and your colour without joining the server.

---

## ❓ FAQ

<details>
<summary><b>The item does nothing in ox_inventory</b></summary>

Check that the item has `client = { export = 'kd_binoculars.useItem' }` and that the resource folder is named exactly `kd_binoculars`.
</details>

<details>
<summary><b>Can I use them in a car?</b></summary>

Yes, as a passenger. Drivers are blocked by default (`Config.Block.driver`).
</details>

<details>
<summary><b>Pressing ESC opens the pause menu</b></summary>

It shouldn't. KD-Binoculars swallows the key while closing. If another script forces the pause menu open, use right click to put the binoculars away instead.
</details>

<details>
<summary><b>Can I add a scope for sniper scouts or police with different zoom?</b></summary>

Yes. Add a new entry to `Config.Items` with its own zoom, modes and rangefinder, and add the item to your inventory the same way.
</details>

---

## 📝 License

[MIT](LICENSE). Use it, modify it, ship it. Credit is appreciated but not required.

<div align="center">

If you like it, a ⭐ on GitHub is much appreciated!

<sub>Made by <a href="https://komadev.dk">Koma Development</a> · <a href="https://discord.gg/komadev">discord.gg/komadev</a></sub>

</div>

## What's new in 1.0.1

- Built-in update check: the server console and admins are told when a new version is out
