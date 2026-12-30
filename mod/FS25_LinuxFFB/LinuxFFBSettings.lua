-- Force feedback settings in the game menu: Settings > General, section "Force Feedback (Linux)".
-- Saved in modSettings/FS25_LinuxFFB.xml and sent to ls25-ffb with every data line (field cfg).
-- The menu rows are copies of an existing row with new texts, as in many other FS25 mods.

LinuxFFBSettings = { controls = {}, values = {}, injected = false }

local ON_OFF = "onOff"

-- All values in percent. The order is also the order in the field cfg, see CFG_FIELDS in ls25-ffb.
LinuxFFBSettings.OPTIONS = {
    { id = "enabled", default = 1, kind = ON_OFF },
    { id = "strength", default = 35, max = 100, step = 5 },
    { id = "centering", default = 60, max = 100, step = 5 },
    { id = "centering_still", default = 8, max = 50, step = 2 },
    { id = "damping", default = 30, max = 100, step = 5 },
    { id = "engine_off", default = 70, max = 100, step = 5 },
    { id = "bumps", default = 60, max = 100, step = 5 },
    { id = "impacts", default = 60, max = 100, step = 5 },
    { id = "rough_ground", default = 30, max = 100, step = 5 },
    { id = "engine", default = 12, max = 50, step = 2 },
    { id = "invert", default = 0, kind = ON_OFF },
}

local function settingsFile()
    return getUserProfileAppPath() .. "modSettings/FS25_LinuxFFB.xml"
end

local function clampValue(opt, v)
    if type(v) ~= "number" or v ~= v then return opt.default end
    if opt.kind == ON_OFF then return v >= 1 and 1 or 0 end
    return math.max(0, math.min(opt.max, math.floor(v / opt.step + 0.5) * opt.step))
end

local function stateOf(opt, v)
    if opt.kind == ON_OFF then return v + 1 end
    return math.floor(v / opt.step + 0.5) + 1
end

local function valueOf(opt, state)
    if opt.kind == ON_OFF then return state - 1 end
    return (state - 1) * opt.step
end

function LinuxFFBSettings.updateLine()
    local t = {}
    for i, opt in ipairs(LinuxFFBSettings.OPTIONS) do
        t[i] = string.format("%d", LinuxFFBSettings.values[opt.id])
    end
    LinuxFFBSettings.line = "cfg=" .. table.concat(t, ",")
end

function LinuxFFBSettings.load()
    for _, opt in ipairs(LinuxFFBSettings.OPTIONS) do
        LinuxFFBSettings.values[opt.id] = opt.default
    end
    local path = settingsFile()
    if fileExists(path) then
        local xml = loadXMLFile("LinuxFFB", path)
        if xml ~= nil and xml ~= 0 then
            for _, opt in ipairs(LinuxFFBSettings.OPTIONS) do
                LinuxFFBSettings.values[opt.id] = clampValue(opt, getXMLInt(xml, "linuxFFB." .. opt.id .. "#value"))
            end
            delete(xml)
        end
    end
    LinuxFFBSettings.updateLine()
end

function LinuxFFBSettings.save()
    local xml = createXMLFile("LinuxFFB", settingsFile(), "linuxFFB")
    if xml == nil or xml == 0 then return end
    for _, opt in ipairs(LinuxFFBSettings.OPTIONS) do
        setXMLInt(xml, "linuxFFB." .. opt.id .. "#value", LinuxFFBSettings.values[opt.id])
    end
    saveXMLFile(xml)
    delete(xml)
end

-- Called by the menu on every change
function LinuxFFBSettings:onOptionChanged(state, element)
    for _, opt in ipairs(LinuxFFBSettings.OPTIONS) do
        if element ~= nil and element.id == "linuxFFB_" .. opt.id then
            LinuxFFBSettings.values[opt.id] = clampValue(opt, valueOf(opt, state))
            LinuxFFBSettings.updateLine()
            LinuxFFBSettings.save()
            return
        end
    end
end

local function newFocusIds(element)
    element.focusId = FocusManager:serveAutoFocusId()
    for _, child in pairs(element.elements or {}) do newFocusIds(child) end
end

local function text(key)
    return g_i18n:getText("linuxFFB_" .. key)
end

local function texts(opt)
    if opt.kind == ON_OFF then return { text("off"), text("on") } end
    local t = {}
    for v = 0, opt.max, opt.step do t[#t + 1] = string.format("%d %%", v) end
    return t
end

-- Explanation followed by the default value
local function info(opt)
    local value = texts(opt)[stateOf(opt, opt.default)]
    return text(opt.id .. "_info") .. " (" .. string.format(text("default"), value) .. ")"
end

function LinuxFFBSettings.getPage()
    local menu = g_gui ~= nil and g_gui.screenControllers[InGameMenu] or nil
    return menu ~= nil and menu.pageSettings or nil
end

function LinuxFFBSettings.inject()
    if LinuxFFBSettings.injected then return end
    LinuxFFBSettings.injected = true
    local page = LinuxFFBSettings.getPage()
    local layout = page ~= nil and page.generalSettingsLayout or nil
    local template = page ~= nil and page.multiVolumeVoiceBox or nil
    if layout == nil or template == nil then
        print("LinuxFFB: settings page not found, menu is missing")
        return
    end

    -- Both names must be equal, otherwise the FocusManager ignores the rows
    LinuxFFBSettings.name = page.name

    for _, elem in ipairs(layout.elements) do
        if elem.name == "sectionHeader" then
            local header = elem:clone(layout)
            header.id = "linuxFFB_header"
            header:setText(text("title"))
            newFocusIds(header)
            table.insert(page.controlsList, header)
            table.insert(LinuxFFBSettings.controls, header)
            break
        end
    end

    for _, opt in ipairs(LinuxFFBSettings.OPTIONS) do
        local box = template:clone(layout)
        box.id = "linuxFFB_" .. opt.id .. "Box"
        local option = box.elements[1]
        option.id = "linuxFFB_" .. opt.id
        option.target = LinuxFFBSettings
        option:setCallback("onClickCallback", "onOptionChanged")
        option:setDisabled(false)
        option.elements[1]:setText(info(opt))
        box.elements[2]:setText(text(opt.id))
        option:setTexts(texts(opt))
        option:setState(stateOf(opt, LinuxFFBSettings.values[opt.id]))
        box:setVisible(true)
        newFocusIds(box)
        table.insert(page.controlsList, box)
        table.insert(LinuxFFBSettings.controls, box)
        opt.element = option
    end
    layout:invalidateLayout()
    print("LinuxFFB: settings menu ready")
end

function LinuxFFBSettings.refresh()
    for _, opt in ipairs(LinuxFFBSettings.OPTIONS) do
        if opt.element ~= nil then opt.element:setState(stateOf(opt, LinuxFFBSettings.values[opt.id])) end
    end
end

local function guarded(f)
    return function(...)
        local ok, err = pcall(f, ...)
        if not ok and not LinuxFFBSettings.warned then
            LinuxFFBSettings.warned = true
            print("LinuxFFB: menu error: " .. tostring(err))
        end
    end
end

-- Makes the rows reachable with keyboard and controller
local function registerFocus(_, gui)
    if gui ~= "ingameMenuSettings" or not LinuxFFBSettings.injected then return end
    for _, control in ipairs(LinuxFFBSettings.controls) do
        if not control.focusId or not FocusManager.currentFocusData.idToElementMapping[control.focusId] then
            FocusManager:loadElementFromCustomValues(control, nil, nil, false, false)
        end
    end
    LinuxFFBSettings.getPage().generalSettingsLayout:invalidateLayout()
end

local okLoad, errLoad = pcall(LinuxFFBSettings.load)
if not okLoad then print("LinuxFFB: cannot read settings: " .. tostring(errLoad)) end
Mission00.loadMission00Finished = Utils.appendedFunction(Mission00.loadMission00Finished, guarded(LinuxFFBSettings.inject))
InGameMenuSettingsFrame.onFrameOpen = Utils.appendedFunction(InGameMenuSettingsFrame.onFrameOpen, guarded(LinuxFFBSettings.refresh))
FocusManager.setGui = Utils.appendedFunction(FocusManager.setGui, guarded(registerFocus))
