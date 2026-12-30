-- FS25 Linux Force Feedback: writes one line of vehicle data per frame (up to 100 per second)
-- to modSettings/FS25_LinuxFFB.txt. The Linux program ls25-ffb reads it and drives the wheel.
--
-- Modelled on FS22_WheelFFB (egeSlop, MIT). Field names were checked against the FS25 scripts in
-- sdk/debugger/gameSource.zip: WheelPhysics.lua, VehicleMotor.lua, Motorized.lua, Drivable.lua.
-- The mod only reads data. Savegame and vehicles are not changed.

LinuxFFB = {}

local SEND_MS = 10      -- less than one frame at 60 fps, otherwise every second frame is skipped
local IDLE_MS = 200
local MAX_LINES = 1800

local ctx = { file = nil, path = nil, acc = 0, retry = 0, seq = 0, warned = false, started = false, lines = 0, canFlush = true, errors = 0 }

local function finite(v)
    return type(v) == "number" and v == v and v > -1e9 and v < 1e9
end

local function add(parts, key, v)
    if finite(v) then
        parts[#parts + 1] = string.format("%s=%.5g", key, v)
    end
end

local function currentVehicle()
    if g_localPlayer == nil or g_localPlayer.getCurrentVehicle == nil then return nil end
    local v = g_localPlayer:getCurrentVehicle()
    if v == nil or v.spec_drivable == nil or v.spec_wheels == nil then return nil end
    return v
end

local function isPaused()
    if g_currentMission == nil or g_currentMission.paused == true then return true end
    return g_gui ~= nil and g_gui.getIsGuiVisible ~= nil and g_gui:getIsGuiVisible()
end

-- Same classification as in the game (WheelPhysics:getSurfaceSoundAttributes, updateFriction)
local function surfaceOf(p)
    if p.hasSnowContact then return "snow" end
    if p.hasWaterContact then return "mud" end
    if p.hasGroundContact == false then return "air" end
    if WheelContactType ~= nil and p.contact == WheelContactType.OBJECT then return "road" end
    if FieldGroundType ~= nil and p.densityType ~= nil and p.densityType ~= FieldGroundType.NONE then return "field" end
    local depth = p.groundDepth
    if finite(depth) then
        if depth < 0.1 then return "road" end
        if depth > 0.8 then return "soft" end
    end
    return "hard"
end

local function autoSteering(vehicle)
    if vehicle.getIsAIActive ~= nil and vehicle:getIsAIActive() then return true end
    if vehicle.getAIAutomaticSteeringState ~= nil and AIAutomaticSteering ~= nil
        and AIAutomaticSteering.STATE ~= nil and AIAutomaticSteering.STATE.ACTIVE ~= nil then
        return vehicle:getAIAutomaticSteeringState() == AIAutomaticSteering.STATE.ACTIVE
    end
    return false
end

function LinuxFFB.buildLine()
    ctx.seq = (ctx.seq + 1) % 1000000
    local parts = { "seq=" .. ctx.seq }
    if LinuxFFBSettings ~= nil and LinuxFFBSettings.line ~= nil then parts[2] = LinuxFFBSettings.line end

    local vehicle = currentVehicle()
    if vehicle == nil or isPaused() then
        parts[#parts + 1] = "active=0"
        return table.concat(parts, "|"), false
    end
    parts[#parts + 1] = "active=1"

    if vehicle.getLastSpeed ~= nil then add(parts, "speed", vehicle:getLastSpeed()) end

    local okAuto, auto = pcall(autoSteering, vehicle)
    parts[#parts + 1] = "auto=" .. ((okAuto and auto) and 1 or 0)

    local mot = vehicle.spec_motorized
    if mot ~= nil and mot.motor ~= nil then
        local on = vehicle.getIsMotorStarted ~= nil and vehicle:getIsMotorStarted()
        parts[#parts + 1] = "engine=" .. (on and 1 or 0)
        add(parts, "rpm", mot.motor:getLastModulatedMotorRpm())
        add(parts, "load", mot.motor:getSmoothLoadPercentage())
    end

    local comp = vehicle.components ~= nil and vehicle.components[1] or nil
    if comp ~= nil and comp.node ~= nil and comp.node ~= 0 then
        local vx, vy, vz = getLinearVelocity(comp.node)
        if finite(vx) and finite(vy) and finite(vz) then
            local _, ly, lz = worldDirectionToLocal(comp.node, vx, vy, vz)
            add(parts, "vup", ly)
            add(parts, "vfwd", lz)
        end
    end

    -- Per wheel: side, steered, suspension position, surface
    local wheels = {}
    for i, wheel in ipairs(vehicle.spec_wheels.wheels or {}) do
        if i > 10 then break end
        local p = wheel.physics
        if p ~= nil and p.netInfo ~= nil and finite(p.netInfo.y) then
            local lock = math.max(math.abs(p.rotMax or 0), math.abs(p.rotMin or 0))
            wheels[#wheels + 1] = string.format("%s,%d,%.4f,%s",
                (p.positionX or 0) >= 0 and "L" or "R", lock > 0.001 and 1 or 0, p.netInfo.y, surfaceOf(p))
        end
    end
    parts[#parts + 1] = "wheels=" .. table.concat(wheels, ";")
    return table.concat(parts, "|"), true
end

local function closeFile()
    if ctx.file ~= nil then
        pcall(ctx.file.close, ctx.file)
        ctx.file = nil
    end
end

local function openFile()
    if ctx.path == nil then
        local dir = getUserProfileAppPath() .. "modSettings/"
        createFolder(dir)
        ctx.path = dir .. "FS25_LinuxFFB.txt"
    end
    local f = io.open(ctx.path, "w")
    if f ~= nil then
        ctx.file = f
        ctx.lines = 0
        if not ctx.started then
            ctx.started = true
            print("LinuxFFB: writing to " .. ctx.path)
        end
    end
end

-- FS25 files only offer write, flush and close, no seek. So lines are appended, and the file is started
-- again after MAX_LINES to keep it small. The number at the start and the end of each line lets the
-- reader detect lines that are not complete yet.
local function writeLine(line)
    if ctx.lines >= MAX_LINES then
        closeFile()
        openFile()
        if ctx.file == nil then return end
    end
    local ok, err = ctx.file:write(line .. "|end=" .. ctx.seq .. "\n")
    if ok == false or err ~= nil then error(err or "write") end
    ctx.lines = ctx.lines + 1
    if ctx.canFlush and not pcall(function() ctx.file:flush() end) then
        ctx.canFlush = false
        print("LinuxFFB: no flush, closing the file after every line")
    end
    if not ctx.canFlush then
        ctx.lines = MAX_LINES       -- the next line opens the file again
        pcall(ctx.file.close, ctx.file)
    end
end

function LinuxFFB:update(dt)
    if g_dedicatedServer ~= nil then return end
    ctx.acc = ctx.acc + dt
    ctx.retry = ctx.retry - dt
    if ctx.acc < (ctx.driving and SEND_MS or IDLE_MS) then return end
    ctx.acc = 0

    if ctx.file == nil then
        if ctx.retry > 0 then return end
        ctx.retry = 5000
        pcall(openFile)
        if ctx.file == nil then return end
    end

    local ok, line, driving = pcall(LinuxFFB.buildLine)
    if not ok then
        if not ctx.warned then
            ctx.warned = true
            print("LinuxFFB: cannot read vehicle data: " .. tostring(line))
        end
        line, driving = "seq=" .. ctx.seq .. "|active=0", false
    end
    ctx.driving = driving

    local okWrite, err = pcall(writeLine, line)
    if not okWrite then
        ctx.errors = ctx.errors + 1
        if ctx.errors <= 3 then print("LinuxFFB: cannot write data: " .. tostring(err)) end
        closeFile()
    end
end

function LinuxFFB:deleteMap()
    if ctx.file ~= nil then
        ctx.seq = ctx.seq + 1
        pcall(writeLine, "seq=" .. ctx.seq .. "|active=0")
    end
    closeFile()
    ctx.driving = false
end

addModEventListener(LinuxFFB)
