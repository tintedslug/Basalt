# Basalt

A Fully Open-Source Roblox Luau UI Framework.

Basalt is a single-file, zero-gradient monochrome UI library for Roblox Luau featuring a collapsible icon rail, built-in **Home** dashboard and **Settings** tabs, live theme reskinning, monochrome particle sliders with double-click numeric entry, and full [Lucide](https://github.com/notpoiu/lucide-roblox-direct) icon support.

---

## Features

- **Zero-Gradient Monochrome Design:** Clean 8px spatial grid, 1px hairline borders, symmetric 10px rounded corners, and 4 built-in live-reskinning themes (`Obsidian Black`, `Slate Gray`, `Graphite`, `Ash`).
- **Built-in `Home` & `Settings` Tabs:** Live server stats (`Players`, `Maximum Players`, `Latency`, `Server Region`, `Runtime`), executor badge, live `Friends` status, rebindable UI toggle keybind, theme switcher, file-backed **Configs** manager (`Save`, `Load`, `Overwrite`, `Autoload`, `Autosave`, and confirmed `Delete Config`), and clean `Unload / Close UI` teardown.
- **User-Defined Tabs & Sections:** Add any number of 1-column or 2-column tabs with Toggles, Particle Sliders (drag + double-click inline entry), Number Inputs (direct numeric pill entry), Keybind Pickers, Single/Multi Dropdowns, Text Inputs, Buttons, Flat Color Pickers, Labels, Paragraphs, and Dividers.
- **Smooth Motion:** Symmetric shrink-to-vanish close and appear-then-enlarge reopen, collapsible sidebar rail, and toast notifications.

---

## Quick Start

```lua
local Basalt = loadstring(game:HttpGet("https://raw.githubusercontent.com/tintedslug/Basalt/main/UI/Basalt.luau"))()

local Window = Basalt:CreateWindow({
	Name = "My Hub",
	Icon = "sparkles",
	Theme = "Obsidian Black",
	ToggleKey = Enum.KeyCode.RightControl,
})

local Main = Window:CreateTab({
	Name = "Main",
	Icon = "layout-grid",
	Columns = 2,
})

local Controls = Main:CreateSection({
	Name = "Controls",
	Icon = "sliders-horizontal",
	Column = 1,
})

Controls:CreateToggle({
	Name = "Auto Action",
	Description = "Toggles the module state",
	Default = false,
	Flag = "AutoAction",
	Callback = function(enabled)
		print("AutoAction:", enabled)
	end,
})

Controls:CreateSlider({
	Name = "Speed",
	Min = 0,
	Max = 100,
	Step = 1,
	Default = 50,
	Suffix = "%",
	Flag = "Speed",
	Callback = function(value)
		print("Speed:", value)
	end,
})

Controls:CreateButton({
	Name = "Notify",
	Icon = "zap",
	Callback = function()
		Window:Notify({
			Title = "Basalt",
			Content = "Hello from Basalt!",
			Icon = "check",
		})
	end,
})
```

See [`demo.luau`](./demo.luau) for a complete showcase of every control.

---

## API Reference

### `Basalt:CreateWindow(config)`
| Option | Type | Default | Description |
| --- | --- | --- | --- |
| `Name` | `string` | `"Basalt"` | Titlebar name and `Home` greeting subtitle (`<Username> - <Name>`). |
| `Subtitle` | `string?` | `nil` | Optional muted tag beside the titlebar name. |
| `Icon` | `string` | `"layers"` | Lucide icon name for the titlebar badge. |
| `Theme` | `string` | `"Obsidian Black"` | Initial theme: `"Obsidian Black"`, `"Slate Gray"`, `"Graphite"`, or `"Ash"`. |
| `ToggleKey` | `Enum.KeyCode` | `Enum.KeyCode.RightControl` | Keybind that opens/closes the window. |
| `HomeTab` | `boolean` | `true` | Includes the built-in `Home` dashboard tab. |
| `SettingsTab` | `boolean` | `true` | Includes the built-in `Settings` tab (pinned to bottom). |

### `Window` Methods
- `Window:CreateTab({ Name, Icon?, Columns? })` — Creates a custom tab (`Columns` is `1` or `2`, default `2`).
- `Window:SelectTab(name)` — Switches to a tab by name.
- `Window:SetTheme(themeName, silent?)` — Reskins the entire UI live.
- `Window:SetVisible(visible, silent?)` — Plays the open/close scale animation.
- `Window:SetSidebarExpanded(expanded)` — Expands or collapses the left rail.
- `Window:Notify({ Title, Content, Icon?, Duration? })` — Shows a bottom-right toast.
- `Window:Destroy()` — Disconnects all connections and destroys the `ScreenGui`.
- `Window:SaveConfig(name, overwrite?)` — Saves all flagged controls, theme, and toggle key to `BasaltConfigs/<WindowName>/<name>.json`.
- `Window:LoadConfig(name)` — Loads a saved config by name and applies all restored flag values.
- `Window:DeleteConfig(name)` — Permanently deletes a saved config file.
- `Window:ListConfigs()` — Returns a sorted array of saved config names.
- `Window.Flags` — Lookup table of control handles registered with `Flag = "..."` (each exposes `.Get()` and `.Set(value)`; dropdowns also expose `.SetOptions(options, default?)`).

### `Tab` & `Section` Methods
- `Tab:CreateSection({ Name, Icon?, Column? })` — Adds a section card (auto-alternates columns if `Column` is omitted).
- `Section:CreateToggle({ Name, Description?, Default?, Flag?, Callback? })`
- `Section:CreateSlider({ Name, Min, Max, Step?, Default?, Suffix?, Flag?, Callback? })`
- `Section:CreateKeybind({ Name, Description?, Default?, AllowMouse?, Flag?, Callback? })`
- `Section:CreateDropdown({ Name, Options, Default?, Multi?, Flag?, Callback? })`
- `Section:CreateInput({ Name, Placeholder?, Default?, Flag?, Callback? })`
- `Section:CreateNumberInput({ Name, Description?, Min?, Max?, Step?, Default?, Suffix?, Placeholder?, Flag?, Callback? })`
- `Section:CreateButton({ Name, Description?, Icon?, Callback? })`
- `Section:CreateColorPicker({ Name, Default?, Flag?, Callback? })`
- `Section:CreateDivider()`
- `Section:CreateLabel(text)`
- `Section:CreateParagraph({ Title, Content })`

---

## Credits

- Icons powered by [notpoiu/lucide-roblox-direct](https://github.com/notpoiu/lucide-roblox-direct).
