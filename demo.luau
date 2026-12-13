local Basalt = loadstring(game:HttpGet("https://raw.githubusercontent.com/tintedslug/Basalt/main/UI/Basalt.luau"))()

local Window = Basalt:CreateWindow({
	Name = "Basalt",
	Icon = "layers",
	Theme = "Obsidian Black",
	ToggleKey = Enum.KeyCode.RightControl,
})

local Main = Window:CreateTab({
	Name = "Main",
	Icon = "layout-grid",
	Columns = 2,
})

local Toggles = Main:CreateSection({
	Name = "Feature Toggles",
	Icon = "sliders-horizontal",
	Column = 1,
})

Toggles:CreateToggle({
	Name = "Primary Module",
	Description = "Enable or disable the primary feature",
	Default = true,
	Flag = "PrimaryModule",
	Callback = function(enabled)
		Window:Notify({
			Title = "Primary Module",
			Content = if enabled then "Enabled" else "Disabled",
			Icon = "check",
			Duration = 1.8,
		})
	end,
})

Toggles:CreateToggle({
	Name = "Secondary Module",
	Description = "Auxiliary toggle example",
	Default = false,
	Flag = "SecondaryModule",
})

Toggles:CreateKeybind({
	Name = "Activation Keybind",
	Description = "Click pill to bind key or mouse button",
	Default = Enum.KeyCode.E,
	AllowMouse = true,
	Flag = "ActivationKey",
	Callback = function(key)
		Window:Notify("Keybind Updated", "Bound to " .. tostring(key.Name), "keyboard", 1.8)
	end,
})

local Selection = Main:CreateSection({
	Name = "Selection & Actions",
	Icon = "box",
	Column = 1,
})

Selection:CreateDropdown({
	Name = "Mode Preset",
	Options = { "Balanced", "Silent", "Responsive", "Custom" },
	Default = "Balanced",
	Flag = "ModePreset",
})

Selection:CreateDropdown({
	Name = "Filter Flags",
	Options = { "Alpha", "Beta", "Gamma", "Delta" },
	Default = { "Alpha", "Gamma" },
	Multi = true,
	Flag = "FilterFlags",
})

Selection:CreateButton({
	Name = "Run Action",
	Description = "Triggers a toast notification",
	Icon = "zap",
	Callback = function()
		Window:Notify("Action Triggered", "Button callback fired cleanly.", "check", 2.0)
	end,
})

local Tuning = Main:CreateSection({
	Name = "Value Tuning",
	Icon = "sliders-vertical",
	Column = 2,
})

Tuning:CreateSlider({
	Name = "Primary Scale",
	Min = 0,
	Max = 100,
	Step = 1,
	Default = 64,
	Suffix = "%",
	Flag = "PrimaryScale",
})

Tuning:CreateSlider({
	Name = "Precision Factor",
	Min = 0,
	Max = 5,
	Step = 0.1,
	Default = 1.5,
	Suffix = "x",
	Flag = "PrecisionFactor",
})

Tuning:CreateNumberInput({
	Name = "Offset Value",
	Description = "Click pill to type a numeric value",
	Min = -250,
	Max = 250,
	Step = 1,
	Default = 0,
	Suffix = " ms",
	Flag = "OffsetValue",
})

Tuning:CreateInput({
	Name = "Filter / Query",
	Placeholder = "Double-click sliders above or type here...",
	Flag = "Query",
	Callback = function(text)
		if #text > 0 then
			Window:Notify("Query Submitted", text, "search", 1.8)
		end
	end,
})

local Display = Main:CreateSection({
	Name = "Display & Notes",
	Icon = "palette",
	Column = 2,
})

Display:CreateColorPicker({
	Name = "Accent Swatch",
	Default = Color3.fromRGB(244, 244, 245),
	Flag = "AccentSwatch",
})

Display:CreateDivider()
Display:CreateLabel("Framework Notes")
Display:CreateParagraph({
	Title = "Direct Numeric Entry",
	Content = "Double-click any slider track to open the inline box. Press Enter to commit or Escape to cancel.",
})
