-- Pull in the wezterm API
local wezterm = require("wezterm")
local mux = wezterm.mux
local action = wezterm.action

local config = wezterm.config_builder()

config.color_scheme = "tokyonight"
config.font = wezterm.font("MesloLGS Nerd Font Mono")
config.font_size = 15

config.enable_tab_bar = true
config.hide_tab_bar_if_only_one_tab = true
config.window_decorations = "RESIZE"

config.default_workspace = "projects"

-- simulate tmux leader key
config.leader = { key = "b", mods = "CTRL", timeout_milliseconds = 2000 }

-- Register a callback to be executed on the "gui-startup" event.
wezterm.on("gui-startup", function(cmd)
	-- Spawn a new window using any provided startup command line arguments.
	local _, _, window = mux.spawn_window(cmd or {})
	-- Maximize the GUI window associated with the spawned window.
	window:gui_window():maximize()
end)

-- Define constants for repeated string literals
local LEADER = "LEADER"
local CURRENT_PANE_DOMAIN = "CurrentPaneDomain"

local function getKeyBindings()
	local keys = {
		-- CTRL-b|: Split the current pane horizontally
		{
			key = "|",
			mods = LEADER,
			action = action.SplitHorizontal({ domain = CURRENT_PANE_DOMAIN }),
		},

		-- CTRL-b-: Split the current pane vertically
		{
			key = "-",
			mods = LEADER,
			action = action.SplitVertical({ domain = CURRENT_PANE_DOMAIN }),
		},

		-- CTRL-bw: Fuzzy workspace switcher
		{
			key = "w",
			mods = LEADER,
			action = wezterm.action.ShowLauncherArgs({ flags = "FUZZY|WORKSPACES" }),
		},

		-- CTRL-bc: Create a new tab in the current workspace
		{
			key = "c",
			mods = LEADER,
			action = action.SpawnTab(CURRENT_PANE_DOMAIN),
		},

		-- CTRL-bn: Create a new window in a new workspace (prompt for name)
		{
			key = "n",
			mods = LEADER,
			action = wezterm.action.PromptInputLine({
				description = "Enter name for new workspace",
				action = wezterm.action_callback(function(window, pane, line)
					if line and line:match("^%s*(.-)%s*$") ~= "" then
						window:perform_action(
							wezterm.action.SwitchToWorkspace({
								name = line,
							}),
							pane
						)
					else
						window:toast_notification("Error", "Workspace name cannot be empty", nil, 4000)
					end
				end),
			}),
		},

		-- CTRL-bz: Toggle zoom state of the current pane
		{
			key = "z",
			mods = LEADER,
			action = action.TogglePaneZoomState,
		},

		-- activate copy mode or vim mode
		{
			key = "Enter",
			mods = LEADER,
			action = wezterm.action.ActivateCopyMode,
		},
	}

	-- CTRL-b1..9: Switch to tab 1..9
	for i = 1, 9 do
		table.insert(keys, {
			key = tostring(i),
			mods = LEADER,
			action = action.ActivateTab(i - 1),
		})
	end

	return keys
end

-- add the key bindings to the config
config.keys = getKeyBindings()

-- smart-splits.nvim: CTRL-hjkl moves and META-hjkl resizes across Neovim
-- windows and WezTerm panes (appends its own bindings to config.keys)
local smart_splits = wezterm.plugin.require("https://github.com/smart-splits-nvim/backend-wezterm")
smart_splits.apply_to_config(config)

-- and finally, return the configuration to wezterm
return config
