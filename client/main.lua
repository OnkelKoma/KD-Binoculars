--[[ KD-Binoculars · client · Koma Development ]]

local BASE_FOV = 50.0
local active = false
local current = nil        -- item name in use
local busy = false         -- opening / closing transition

local CTRL = {
    LOOK_X = 1, LOOK_Y = 2, AIM = 25, ATTACK = 24, ZOOM_IN = 241, ZOOM_OUT = 242,
    SPRINT = 21, MODE = 38, HIDE = 74, PAUSE = 200, PAUSE_ALT = 199, BACK = 177,
}
local DISABLE = {
    1, 2, 14, 15, 16, 17, 21, 22, 23, 24, 25, 30, 31, 32, 33, 34, 35, 36, 37, 38, 44, 45, 47, 58, 74, 75,
    140, 141, 142, 143, 177, 199, 200, 241, 242, 257, 263, 264, 81, 82, 83, 84, 85, 99, 100, 115, 116, 261, 262,
}

local function clamp(v, a, b) if v < a then return a elseif v > b then return b end return v end

local function rotToDir(rot)
    local z, x = math.rad(rot.z), math.rad(rot.x)
    local c = math.abs(math.cos(x))
    return vector3(-math.sin(z) * c, math.cos(z) * c, math.sin(x))
end

local function blocked(ped)
    local b = Config.Block
    if b.dead and (IsEntityDead(ped) or IsPedFatallyInjured(ped)) then return true end
    if b.swimming and (IsPedSwimming(ped) or IsPedSwimmingUnderWater(ped)) then return true end
    if b.ragdoll and (IsPedRagdoll(ped) or IsPedFalling(ped) or IsPedClimbing(ped) or GetPedParachuteState(ped) > 0) then return true end
    if b.driver then
        local veh = GetVehiclePedIsIn(ped, false)
        if veh ~= 0 and GetPedInVehicleSeat(veh, -1) == ped then return true end
    end
    return false
end

local function load(request, loaded, asset)
    request(asset)
    local timeout = GetGameTimer() + 3000
    while not loaded(asset) do
        if GetGameTimer() > timeout then return false end
        Wait(0)
    end
    return true
end

-- ─────────────────────────────────────────────────────────────
-- Prop & animation
-- ─────────────────────────────────────────────────────────────
local prop, lastWeapon = nil, nil

local function playAnim(ped)
    TaskPlayAnim(ped, Config.Anim.dict, Config.Anim.name, 3.0, 3.0, -1, Config.Anim.flag, 0, false, false, false)
end

local function equip(ped)
    if Config.HolsterWeapon then
        local w = GetSelectedPedWeapon(ped)
        if w ~= `WEAPON_UNARMED` then lastWeapon = w; SetCurrentPedWeapon(ped, `WEAPON_UNARMED`, true) end
    end
    if load(RequestModel, HasModelLoaded, Config.Prop.model) then
        local c = GetEntityCoords(ped)
        prop = CreateObject(Config.Prop.model, c.x, c.y, c.z + 0.2, true, true, false)
        SetEntityCollision(prop, false, false)
        local o, r = Config.Prop.offset, Config.Prop.rot
        AttachEntityToEntity(prop, ped, GetPedBoneIndex(ped, Config.Prop.bone), o.x, o.y, o.z, r.x, r.y, r.z, true, true, false, true, 1, true)
        SetModelAsNoLongerNeeded(Config.Prop.model)
    end
    if load(RequestAnimDict, HasAnimDictLoaded, Config.Anim.dict) then playAnim(ped) end
end

local function unequip(ped)
    if prop and DoesEntityExist(prop) then DetachEntity(prop, true, false); DeleteEntity(prop) end
    prop = nil
    StopAnimTask(ped, Config.Anim.dict, Config.Anim.name, 2.0)
    RemoveAnimDict(Config.Anim.dict)
    if lastWeapon then SetCurrentPedWeapon(ped, lastWeapon, true); lastWeapon = nil end
end

-- ─────────────────────────────────────────────────────────────
-- The view
-- ─────────────────────────────────────────────────────────────
local function rangefind(from, dir, ped)
    local to = from + dir * Config.Rangefinder.maxDistance
    local ray = StartExpensiveSynchronousShapeTestLosProbe(from.x, from.y, from.z, to.x, to.y, to.z, -1, ped, 7)
    local _, hit, coords, _, entity = GetShapeTestResult(ray)
    if hit ~= 1 then return nil, 'none' end
    local dist = #(coords - GetEntityCoords(ped))
    local kind = 'ground'
    if entity and entity ~= 0 and DoesEntityExist(entity) then
        local t = GetEntityType(entity)
        kind = t == 1 and 'ped' or t == 2 and 'vehicle' or t == 3 and 'object' or 'ground'
    end
    if Config.Rangefinder.unit == 'yd' then dist = dist * 1.09361 end
    return dist, kind
end

local function setMode(mode)
    SetNightvision(mode == 'night')
    SetSeethrough(mode == 'thermal')
    SendNUIMessage({ a = 'mode', mode = mode })
end

local function view(cfg)
    local ped = PlayerPedId()
    local radarWasHidden = IsRadarHidden()
    local rot = GetGameplayCamRot(2)
    rot = vector3(clamp(rot.x, -Config.Controls.maxPitch, Config.Controls.maxPitch), 0.0, rot.z)
    local mag, target = cfg.zoom[1], cfg.zoom[1]
    local modeIdx, hudHidden = 1, false
    local breath, gasp, t = Config.Sway.holdBreath, 0.0, 0.0
    local nextRange, nextItemCheck, nextSend = 0, GetGameTimer() + 1500, 0
    local lastSent = {}

    local cam = CreateCam('DEFAULT_SCRIPTED_CAMERA', true)
    SetCamFov(cam, BASE_FOV / mag)
    local head = GetPedBoneCoords(ped, 31086, 0.0, 0.0, 0.0)
    SetCamCoord(cam, head.x, head.y, head.z)
    SetCamRot(cam, rot.x, rot.y, rot.z, 2)
    RenderScriptCams(true, false, 0, true, false)
    DisplayRadar(false)
    setMode(cfg.modes[1])

    while active do
        local dt = GetFrameTime()
        ped = PlayerPedId()
        if blocked(ped) then break end

        for i = 1, #DISABLE do DisableControlAction(0, DISABLE[i], true) end
        DisablePlayerFiring(PlayerId(), true)
        HideHudAndRadarThisFrame()
        HideHelpTextThisFrame()

        -- put away
        if IsDisabledControlJustPressed(0, CTRL.AIM) or IsDisabledControlJustPressed(0, CTRL.PAUSE)
            or IsDisabledControlJustPressed(0, CTRL.PAUSE_ALT) or IsDisabledControlJustPressed(0, CTRL.BACK) then
            break
        end

        -- zoom
        if IsDisabledControlJustPressed(0, CTRL.ZOOM_IN) and target < cfg.zoom[2] then
            target = math.min(cfg.zoom[2], target * Config.Controls.zoomSpeed)
            SendNUIMessage({ a = 'tick' })
        elseif IsDisabledControlJustPressed(0, CTRL.ZOOM_OUT) and target > cfg.zoom[1] then
            target = math.max(cfg.zoom[1], target / Config.Controls.zoomSpeed)
            SendNUIMessage({ a = 'tick' })
        end
        mag = mag + (target - mag) * math.min(1.0, dt * Config.Controls.smoothing)
        local fov = BASE_FOV / mag

        -- vision mode / hide display
        if #cfg.modes > 1 and IsDisabledControlJustPressed(0, CTRL.MODE) then
            modeIdx = modeIdx % #cfg.modes + 1
            setMode(cfg.modes[modeIdx])
        end
        if IsDisabledControlJustPressed(0, CTRL.HIDE) then
            hudHidden = not hudHidden
            SendNUIMessage({ a = 'hud', hidden = hudHidden })
        end

        -- look (slower the further you zoom)
        local mx, my = GetDisabledControlNormal(0, CTRL.LOOK_X), GetDisabledControlNormal(0, CTRL.LOOK_Y)
        if not IsUsingKeyboard(0) then mx, my = mx * dt * 12.0, my * dt * 12.0 end
        local sens = Config.Controls.sensitivity * (fov / BASE_FOV) * 1.6
        rot = vector3(clamp(rot.x - my * sens, -Config.Controls.maxPitch, Config.Controls.maxPitch), 0.0, (rot.z - mx * sens) % 360.0)

        -- hand sway + holding your breath
        local sx, sy, holding = 0.0, 0.0, false
        if Config.Sway.enabled then
            local S = Config.Sway
            if IsDisabledControlPressed(0, CTRL.SPRINT) and breath > 0.0 then
                breath = breath - dt
                holding = true
                if breath <= 0.0 then gasp = 1.5 end
            elseif not IsDisabledControlPressed(0, CTRL.SPRINT) then
                breath = math.min(S.holdBreath, breath + dt * (S.holdBreath / S.recover))
            end
            gasp = math.max(0.0, gasp - dt)
            t = t + dt
            local amp = S.amount * (holding and 0.06 or 1.0) * (1.0 + gasp)
            sx = (math.sin(t * 0.9) + math.sin(t * 2.3 + 0.7) * 0.35) * amp
            sy = (math.sin(t * 1.3 + 1.1) * 0.7 + math.sin(t * 3.1) * 0.2) * amp
        end
        local aim = vector3(clamp(rot.x + sy, -89.0, 89.0), 0.0, rot.z + sx)

        -- camera sits just in front of the eyes
        local dir = rotToDir(aim)
        local eye = GetPedBoneCoords(ped, 31086, 0.0, 0.0, 0.0) + dir * 0.3
        SetCamCoord(cam, eye.x, eye.y, eye.z)
        SetCamRot(cam, aim.x, aim.y, aim.z, 2)
        SetCamFov(cam, fov)
        if mag > 2.5 then OverrideLodscaleThisFrame(math.min(4.0, mag * 0.35)) end

        -- body follows where you look (others see you turn)
        if not IsPedInAnyVehicle(ped, false) then
            SetEntityHeading(ped, rot.z)
            if not IsEntityPlayingAnim(ped, Config.Anim.dict, Config.Anim.name, 3) then playAnim(ped) end
        end

        local now = GetGameTimer()
        if cfg.rangefinder and now >= nextRange then
            nextRange = now + 120
            local dist, kind = rangefind(eye, rotToDir(rot), ped)
            if dist ~= lastSent.dist or kind ~= lastSent.kind then
                lastSent.dist, lastSent.kind = dist, kind
                SendNUIMessage({ a = 'range', dist = dist and math.floor(dist + 0.5) or nil, kind = kind })
            end
        end
        if now >= nextSend then
            nextSend = now + 33
            SendNUIMessage({
                a = 'u', mag = math.floor(mag * 10 + 0.5) / 10, hd = (360.0 - rot.z) % 360.0, pt = rot.x,
                br = Config.Sway.enabled and breath / Config.Sway.holdBreath or 1.0, hold = holding,
            })
        end
        if now >= nextItemCheck then
            nextItemCheck = now + 1500
            if Bridge.hasItem(current) == false then break end
        end
        Wait(0)
    end

    -- lower the binoculars
    active = false
    busy = true
    SendNUIMessage({ a = 'close' })
    local t0 = GetGameTimer()
    while GetGameTimer() - t0 < 160 do
        DisableControlAction(0, CTRL.PAUSE, true); DisableControlAction(0, CTRL.PAUSE_ALT, true)
        HideHudAndRadarThisFrame()
        Wait(0)
    end
    SetNightvision(false)
    SetSeethrough(false)
    RenderScriptCams(false, false, 0, true, false)
    DestroyCam(cam, false)
    if not radarWasHidden then DisplayRadar(true) end
    unequip(PlayerPedId())
    LocalPlayer.state:set('binoculars', false, true)
    -- swallow the ESC release so the pause menu doesn't pop up
    for _ = 1, 15 do DisableControlAction(0, CTRL.PAUSE, true); DisableControlAction(0, CTRL.PAUSE_ALT, true); Wait(0) end
    SendNUIMessage({ a = 'done' })
    current = nil
    busy = false
end

-- ─────────────────────────────────────────────────────────────
-- Public
-- ─────────────────────────────────────────────────────────────
function Open(item)
    if busy then return end
    if active then active = false; return end
    item = item or 'binoculars'
    local cfg = Config.Items[item]
    if not cfg then return end
    local ped = PlayerPedId()
    if blocked(ped) then return Bridge.notify(L('blocked'), 'error') end

    busy = true
    current = item
    equip(ped)
    SendNUIMessage({
        a = 'open', color = Config.Hud.color, reticle = Config.Hud.reticle, compass = Config.Hud.compass,
        rangefinder = cfg.rangefinder, modes = cfg.modes, zoom = cfg.zoom, unit = Config.Rangefinder.unit,
        sway = Config.Sway.enabled, loc = LocaleTable(),
    })
    Wait(380)          -- the lens fades in while the binoculars come up
    LocalPlayer.state:set('binoculars', item, true)
    active = true
    busy = false
    CreateThread(function() view(cfg) end)
end

function Close() if active then active = false end end

exports('Open', Open)
exports('Close', Close)
exports('IsActive', function() return active end)

-- ox_inventory: client = { export = 'kd_binoculars.useItem' }
exports('useItem', function(data)
    local name = type(data) == 'table' and data.name or data
    Open(name)
end)

RegisterNetEvent('kd_binoculars:use', function(item) Open(item) end)
RegisterNetEvent('kd_binoculars:close', Close)
RegisterNetEvent('kd_binoculars:notify', function(key) Bridge.notify(L(key), 'error') end)

if Config.Command and Config.Command.name then
    RegisterCommand(Config.Command.name, function()
        if active then return Close() end
        if Config.Command.requireItem then TriggerServerEvent('kd_binoculars:command')
        else Open(Config.Command.item) end
    end, false)
end

AddEventHandler('onResourceStop', function(res)
    if res ~= GetCurrentResourceName() then return end
    if active or prop then
        SetNightvision(false); SetSeethrough(false)
        RenderScriptCams(false, false, 0, true, false)
        DisplayRadar(true)
        unequip(PlayerPedId())
    end
end)
