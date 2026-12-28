--!strict

local KEY = "V"
local VIEWS = 3
local SETTLE_TICKS = 10

local target = 0
local settle = 0

local function log(text: string)
    vise.log("[map_m_view_v] " .. string.sub(text, 1, 200))
end

local function view(): number?
    for mode = 0, 7 do
        local ok, on = pcall(vise.native.call, "CAMERA::_IS_IN_GAMEPLAY_CAM_VIEW_MODE", "i32->b", mode)
        if ok and on == true then
            return mode
        end
    end
    return nil
end

vise.on_tick(function(_dt: number)
    if not vise.native.available() then
        return
    end
    if vise.input.just_pressed(KEY) then
        local from = target
        if settle == 0 then
            from = view() or target
        end
        target = (from + 1) % VIEWS
        settle = SETTLE_TICKS
        local ok, err = pcall(vise.native.call, "CAMERA::SET_FOLLOW_PED_CAM_VIEW_MODE", "i32->", target)
        if not ok then
            log("view call failed: " .. tostring(err))
        end
    elseif settle > 0 then
        settle -= 1
        if settle == 0 then
            local now = view()
            if now ~= target then
                log("sent view " .. tostring(target) .. ", game shows " .. tostring(now))
            end
        end
    end
end)

log("v1.0.0 loaded, camera on " .. KEY)
