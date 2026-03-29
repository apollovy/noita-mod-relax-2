-- Idle pause via NoitaPatcher: engine pause bitfield without ESC menu (value 32 per API docs).
dofile_once("mods/noita-mod-relax-2/NoitaPatcher/load.lua")

local np = nil
local load_ok = pcall(function()
	np = require("noitapatcher")
end)

if not load_ok or np == nil then
	print_error("[noita-mod-relax-2] NoitaPatcher не загрузился. Проверьте папку mods/noita-mod-relax-2/NoitaPatcher и unsafe mods.")
end

local MOD_ID = "noita-mod-relax-2"

-- Pause state: 0 = running; 4 = ESC menu; >=32 = paused, no GUI (Documentation/noitapatcher.lua).
local IDLE_PAUSE_VALUE = 32

local state = {
	game_paused_ui = false,
	inventory_pause = false,
	we_hold_idle_pause = false,
	idle_streak = 0,
	last_mouse_x = nil,
	last_mouse_y = nil,
}

local function mod_get_bool(id, default)
	local ok, v = pcall(ModSettingGet, MOD_ID .. "." .. id)
	if ok and v ~= nil then
		return v
	end
	return default
end

local function mod_get_float(id, default)
	local ok, v = pcall(ModSettingGet, MOD_ID .. "." .. id)
	if ok and v ~= nil then
		local n = tonumber(v)
		if n ~= nil then return n end
	end
	return default
end

local function mod_get_int(id, default)
	return math.floor(mod_get_float(id, default) + 0.5)
end

local function get_player()
	local e = EntityGetWithTag("player_unit")
	if e ~= nil and #e > 0 then return e[1] end
	return nil
end

local function mouse_moved()
	local x, y = InputGetMousePosOnScreen()
	if state.last_mouse_x == nil then
		state.last_mouse_x = x
		state.last_mouse_y = y
		return false
	end
	local eps = mod_get_float("mouse_epsilon", 2.0)
	local dx = x - state.last_mouse_x
	local dy = y - state.last_mouse_y
	state.last_mouse_x = x
	state.last_mouse_y = y
	return (dx * dx + dy * dy) > (eps * eps)
end

local function any_mouse_button()
	for b = 0, 4 do
		if InputIsMouseButtonDown(b) then return true end
	end
	return false
end

local function joystick_active()
	for ji = 0, 3 do
		if InputIsJoystickConnected(ji) then
			local lx, ly = InputGetJoystickAnalogStick(ji, 0)
			local rx, ry = InputGetJoystickAnalogStick(ji, 1)
			local dead = 0.2
			if math.abs(lx) > dead or math.abs(ly) > dead or math.abs(rx) > dead or math.abs(ry) > dead then
				return true
			end
			for btn = 0, 15 do
				if InputIsJoystickButtonDown(ji, btn) then return true end
			end
			if InputGetJoystickAnalogButton(ji, 0) > 0.1 or InputGetJoystickAnalogButton(ji, 1) > 0.1 then
				return true
			end
		end
	end
	return false
end

local function any_key_down()
	if not mod_get_bool("key_scan", true) then return false end
	for k = 0, 512 do
		if InputIsKeyDown(k) then return true end
	end
	return false
end

local function player_moving(pe)
	if pe == nil or pe == 0 then return true end
	local thr = mod_get_float("velocity_threshold", 2.0)
	local vx, vy = GameGetVelocityCompVelocity(pe)
	return (vx * vx + vy * vy) > (thr * thr)
end

local function should_count_as_input()
	if mouse_moved() then return true end
	if any_mouse_button() then return true end
	if joystick_active() then return true end
	if player_moving(get_player()) then return true end
	if any_key_down() then return true end
	return false
end

local function clear_idle_pause()
	if np ~= nil and state.we_hold_idle_pause then
		np.SetPauseState(0)
		state.we_hold_idle_pause = false
	end
end

local function apply_idle_pause()
	if np ~= nil and not state.we_hold_idle_pause then
		np.SetPauseState(IDLE_PAUSE_VALUE)
		state.we_hold_idle_pause = true
	end
end

function OnPausedChanged(is_paused, is_inventory_pause)
	state.game_paused_ui = is_paused or false
	state.inventory_pause = is_inventory_pause or false
	if is_paused or is_inventory_pause then
		clear_idle_pause()
	end
	state.idle_streak = 0
end

function OnPausePreUpdate()
	-- При engine-paused кадры часто идут сюда, а не в OnWorldPreUpdate — иначе нельзя разбудить по вводу.
	if np == nil or not mod_get_bool("enabled", true) then return end
	if not state.we_hold_idle_pause then return end
	if state.game_paused_ui or state.inventory_pause then return end
	if should_count_as_input() then
		state.idle_streak = 0
		clear_idle_pause()
	end
end

function OnWorldPreUpdate()
	if np == nil then return end
	if not mod_get_bool("enabled", true) then
		if state.we_hold_idle_pause then clear_idle_pause() end
		return
	end

	if state.game_paused_ui or state.inventory_pause then
		return
	end

	if GameIsInventoryOpen() then
		if state.we_hold_idle_pause then clear_idle_pause() end
		state.idle_streak = 0
		return
	end

	if should_count_as_input() then
		state.idle_streak = 0
		if state.we_hold_idle_pause then clear_idle_pause() end
		return
	end

	state.idle_streak = state.idle_streak + 1
	local need = mod_get_int("idle_frames", 45)
	if state.idle_streak >= need then
		apply_idle_pause()
	end
end

function OnWorldPostUpdate()
	if np == nil then return end
	if state.we_hold_idle_pause then
		local ps = np.GetPauseState()
		if ps == 0 or ps == 4 then
			state.we_hold_idle_pause = false
		end
	end
end
