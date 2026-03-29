dofile("data/scripts/lib/mod_settings.lua")

local mod_id = "noita-mod-relax-2"

mod_settings_version = 1
mod_settings = {
	{
		id = "_",
		ui_name = "Relax 2",
		not_setting = true,
	},
	{
		id = "enabled",
		ui_name = "Пауза при простое",
		ui_description = "Включить остановку симуляции (как пауза), когда нет ввода.",
		value_default = true,
		scope = MOD_SETTING_SCOPE_RUNTIME,
	},
	{
		id = "idle_frames",
		ui_name = "Кадров простоя до паузы",
		ui_description = "Сколько подряд кадров без ввода нужно, чтобы включилась пауза (60 ≈ 1 с при 60 FPS).",
		value_default = 45,
		value_min = 1,
		value_max = 600,
		value_display_multiplier = 1,
		value_display_rounding = 0,
		scope = MOD_SETTING_SCOPE_RUNTIME,
	},
	{
		id = "mouse_epsilon",
		ui_name = "Порог движения мыши (пикс.)",
		ui_description = "Движение курсора меньше этого не считается вводом.",
		value_default = 2.0,
		value_min = 0.0,
		value_max = 32.0,
		value_display_multiplier = 1,
		value_display_rounding = 1,
		scope = MOD_SETTING_SCOPE_RUNTIME,
	},
	{
		id = "velocity_threshold",
		ui_name = "Порог скорости игрока",
		ui_description = "Скорость выше этого (пикс/с) считается активностью.",
		value_default = 2.0,
		value_min = 0.0,
		value_max = 32.0,
		value_display_multiplier = 1,
		value_display_rounding = 1,
		scope = MOD_SETTING_SCOPE_RUNTIME,
	},
	{
		id = "key_scan",
		ui_name = "Учитывать клавиши",
		ui_description = "Перебор кодов клавиш (дороже по CPU). Отключите, если используете только мышь/геймпад.",
		value_default = true,
		scope = MOD_SETTING_SCOPE_RUNTIME,
	},
}

function ModSettingsUpdate(init_scope)
	mod_settings_update(mod_id, mod_settings, init_scope)
end

function ModSettingsGuiCount()
	return mod_settings_gui_count(mod_id, mod_settings)
end

function ModSettingsGui(gui, in_main_menu, im_id, im_x, im_y, is_pause_menu)
	mod_settings_gui(mod_id, mod_settings, gui, in_main_menu, im_id, im_x, im_y, is_pause_menu)
end

function ModSettingsTranslateUi(name)
	return name
end
