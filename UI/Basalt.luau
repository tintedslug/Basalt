--!nonstrict

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Stats = game:GetService("Stats")
local LocalizationService = game:GetService("LocalizationService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local GLOBAL_ENV = (type(getgenv) == "function" and getgenv()) or _G

local THEMES = {
	["Obsidian Black"] = {
		Canvas = Color3.fromRGB(10, 10, 11),
		Chrome = Color3.fromRGB(14, 14, 16),
		Card = Color3.fromRGB(19, 19, 22),
		Tile = Color3.fromRGB(25, 25, 29),
		Hover = Color3.fromRGB(32, 32, 38),
		ActivePill = Color3.fromRGB(39, 39, 46),
		SliderEdge = Color3.fromRGB(82, 82, 91),
		Border = Color3.fromRGB(36, 36, 41),
		BorderHover = Color3.fromRGB(56, 56, 64),
		BorderStrong = Color3.fromRGB(113, 113, 122),
		InlineInput = Color3.fromRGB(9, 9, 11),
		White = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(244, 244, 245),
		TextSecondary = Color3.fromRGB(161, 161, 170),
		TextMuted = Color3.fromRGB(113, 113, 122),
	},
	["Slate Gray"] = {
		Canvas = Color3.fromRGB(20, 21, 25),
		Chrome = Color3.fromRGB(26, 28, 33),
		Card = Color3.fromRGB(33, 36, 43),
		Tile = Color3.fromRGB(41, 45, 54),
		Hover = Color3.fromRGB(50, 55, 66),
		ActivePill = Color3.fromRGB(59, 65, 79),
		SliderEdge = Color3.fromRGB(107, 114, 128),
		Border = Color3.fromRGB(52, 57, 69),
		BorderHover = Color3.fromRGB(75, 82, 99),
		BorderStrong = Color3.fromRGB(139, 147, 164),
		InlineInput = Color3.fromRGB(16, 17, 21),
		White = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(248, 250, 252),
		TextSecondary = Color3.fromRGB(180, 188, 200),
		TextMuted = Color3.fromRGB(126, 134, 150),
	},
	["Graphite"] = {
		Canvas = Color3.fromRGB(27, 27, 29),
		Chrome = Color3.fromRGB(34, 34, 37),
		Card = Color3.fromRGB(42, 42, 46),
		Tile = Color3.fromRGB(51, 51, 56),
		Hover = Color3.fromRGB(61, 61, 67),
		ActivePill = Color3.fromRGB(72, 72, 80),
		SliderEdge = Color3.fromRGB(122, 122, 133),
		Border = Color3.fromRGB(63, 63, 70),
		BorderHover = Color3.fromRGB(87, 87, 97),
		BorderStrong = Color3.fromRGB(148, 148, 160),
		InlineInput = Color3.fromRGB(20, 20, 22),
		White = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(244, 244, 245),
		TextSecondary = Color3.fromRGB(196, 196, 204),
		TextMuted = Color3.fromRGB(142, 142, 152),
	},
	["Ash"] = {
		Canvas = Color3.fromRGB(38, 38, 41),
		Chrome = Color3.fromRGB(46, 46, 50),
		Card = Color3.fromRGB(54, 54, 59),
		Tile = Color3.fromRGB(64, 64, 70),
		Hover = Color3.fromRGB(75, 75, 82),
		ActivePill = Color3.fromRGB(88, 88, 97),
		SliderEdge = Color3.fromRGB(142, 142, 153),
		Border = Color3.fromRGB(80, 80, 88),
		BorderHover = Color3.fromRGB(107, 107, 118),
		BorderStrong = Color3.fromRGB(166, 166, 178),
		InlineInput = Color3.fromRGB(29, 29, 32),
		White = Color3.fromRGB(255, 255, 255),
		TextPrimary = Color3.fromRGB(250, 250, 250),
		TextSecondary = Color3.fromRGB(212, 212, 220),
		TextMuted = Color3.fromRGB(158, 158, 169),
	},
}

local RADIUS = {
	Window = UDim.new(0, 10),
	Card = UDim.new(0, 8),
	Control = UDim.new(0, 6),
	Badge = UDim.new(0, 4),
	Full = UDim.new(1, 0),
}

local LAYOUT = {
	TitlebarHeight = 42,
	SidebarCollapsed = 56,
	SidebarExpanded = 170,
	WindowNormal = Vector2.new(740, 480),
	WindowCompact = Vector2.new(610, 400),
	PagePadding = 16,
	CardGap = 12,
	TileGap = 8,
}

local TWEEN = {
	Fast = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
	Standard = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out),
}

local VISIBILITY_DURATION = 0.22
local TWEEN_CLOSE = TweenInfo.new(VISIBILITY_DURATION, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
local TWEEN_OPEN = TweenInfo.new(VISIBILITY_DURATION, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

local function makeFont(weight: Enum.FontWeight): Font
	if type(Font) == "table" or type(Font) == "userdata" then
		local ok, fontObj = pcall(function()
			return Font.new("rbxasset://fonts/families/GothamSSm.json", weight, Enum.FontStyle.Normal)
		end)
		if ok and fontObj then
			return fontObj
		end
	end
	return Font.fromEnum(Enum.Font.Gotham)
end

local FONTS = {
	Bold = makeFont(Enum.FontWeight.Bold),
	SemiBold = makeFont(Enum.FontWeight.SemiBold),
	Medium = makeFont(Enum.FontWeight.Medium),
	Regular = makeFont(Enum.FontWeight.Regular),
}

local LUCIDE_URL = "https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua"
local LucideModule: any = nil

local function ensureLucide()
	if LucideModule then
		return LucideModule
	end
	local ok, result = pcall(function()
		local source = game:HttpGet(LUCIDE_URL)
		if type(source) ~= "string" or #source == 0 then
			return nil
		end
		local chunk = loadstring(source)
		if type(chunk) ~= "function" then
			return nil
		end
		return chunk()
	end)
	if ok and type(result) == "table" and type(result.GetAsset) == "function" then
		LucideModule = result
	end
	return LucideModule
end

local function applyLucideIcon(imageLabel: ImageLabel, iconName: string): boolean
	local mod = ensureLucide()
	if not mod then
		return false
	end
	local ok, asset = pcall(mod.GetAsset, iconName)
	if ok and type(asset) == "table" and asset.Url then
		imageLabel.Image = asset.Url
		if asset.ImageRectSize then
			imageLabel.ImageRectSize = asset.ImageRectSize
		end
		if asset.ImageRectOffset then
			imageLabel.ImageRectOffset = asset.ImageRectOffset
		end
		return true
	end
	return false
end

local function getGuiParent(): Instance
	if type(gethui) == "function" then
		local ok, container = pcall(gethui)
		if ok and container then
			return container
		end
	end
	local okCore, coreGui = pcall(function()
		return game:GetService("CoreGui")
	end)
	if okCore and coreGui then
		local canParent = pcall(function()
			local probe = Instance.new("Folder")
			probe.Name = "_BasaltProbe"
			probe.Parent = coreGui
			probe:Destroy()
		end)
		if canParent then
			return coreGui
		end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local function detectExecutorName(): string
	if type(identifyexecutor) == "function" then
		local ok, name = pcall(identifyexecutor)
		if ok and type(name) == "string" and #name > 0 then
			return name
		end
	end
	if type(getexecutorname) == "function" then
		local ok, name = pcall(getexecutorname)
		if ok and type(name) == "string" and #name > 0 then
			return name
		end
	end
	return "Unknown Executor"
end

local function formatDuration(seconds: number): string
	local total = math.max(0, math.floor(seconds))
	local h = math.floor(total / 3600)
	local m = math.floor((total % 3600) / 60)
	local s = total % 60
	return string.format("%02d:%02d:%02d", h, m, s)
end

local function formatKeyName(inputCode: any): string
	if inputCode == nil then
		return "None"
	end
	local raw = (type(inputCode) == "string" and inputCode) or (inputCode.Name or tostring(inputCode))
	local map = {
		RightControl = "RCtrl",
		LeftControl = "LCtrl",
		RightShift = "RShift",
		LeftShift = "LShift",
		RightAlt = "RAlt",
		LeftAlt = "LAlt",
		MouseButton1 = "LMB",
		MouseButton2 = "RMB",
		MouseButton3 = "MMB",
		Backspace = "Bksp",
		Escape = "Esc",
		Return = "Enter",
	}
	return map[raw] or raw
end

local function color3ToHex(c: Color3): string
	local r = math.clamp(math.floor(c.R * 255 + 0.5), 0, 255)
	local g = math.clamp(math.floor(c.G * 255 + 0.5), 0, 255)
	local b = math.clamp(math.floor(c.B * 255 + 0.5), 0, 255)
	return string.format("#%02X%02X%02X", r, g, b)
end

local function quantize(value: number, minVal: number, maxVal: number, step: number): number
	local clamped = math.clamp(value, minVal, maxVal)
	if step and step > 0 then
		clamped = minVal + math.floor(((clamped - minVal) / step) + 0.5) * step
		clamped = math.clamp(clamped, minVal, maxVal)
	end
	return math.floor(clamped * 10000 + 0.5) / 10000
end

local function formatNumber(val: number, step: number): string
	if step and step < 1 then
		local decimals = math.max(1, math.ceil(-math.log10(step)))
		return string.format("%." .. tostring(decimals) .. "f", val)
	end
	return tostring(math.floor(val + 0.5))
end

local COLOR_PROPS = {
	BackgroundColor3 = true,
	TextColor3 = true,
	ImageColor3 = true,
	Color = true,
	PlaceholderColor3 = true,
	ScrollBarImageColor3 = true,
}

local Basalt = {
	Version = "1.0.0",
	Themes = THEMES,
}

function Basalt:CreateWindow(config: {
	Name: string?,
	Subtitle: string?,
	Icon: string?,
	Theme: string?,
	ToggleKey: Enum.KeyCode?,
	HomeTab: boolean?,
	SettingsTab: boolean?,
}?)
	local cfg = config or {}
	local windowName = cfg.Name or "Basalt"
	local windowSubtitle = cfg.Subtitle
	local windowIcon = cfg.Icon or "layers"
	local initialTheme = if cfg.Theme and THEMES[cfg.Theme] then cfg.Theme else "Obsidian Black"
	local includeHome = cfg.HomeTab ~= false
	local includeSettings = cfg.SettingsTab ~= false

	if type(GLOBAL_ENV) == "table" then
		GLOBAL_ENV._BasaltWindows = GLOBAL_ENV._BasaltWindows or {}
		local prevCleanup = GLOBAL_ENV._BasaltWindows[windowName]
		if type(prevCleanup) == "function" then
			pcall(prevCleanup)
			GLOBAL_ENV._BasaltWindows[windowName] = nil
		end
	end

	local THEME: { [string]: Color3 } = {}
	for k, v in pairs(THEMES[initialTheme]) do
		THEME[k] = v
	end

	local State = {
		Destroyed = false,
		Visible = true,
		Minimized = false,
		Compact = false,
		SidebarExpanded = false,
		ActiveTab = "",
		ToggleKey = cfg.ToggleKey or Enum.KeyCode.RightControl,
		CapturingKeybind = false,
		LastCaptureEndedAt = 0,
		SelectedTheme = initialTheme,
		SessionStart = os.clock(),
	}

	local Connections: { RBXScriptConnection } = {}
	local ActiveTweens: { Tween } = {}
	local ThemeBindings: { { Inst: Instance, Prop: string, Key: string } } = {}
	local ParticleSliders: { any } = {}
	local StatefulControls: { any } = {}
	local Flags: { [string]: any } = {}
	local TabRegistry: { [string]: any } = {}
	local TabOrderCounter = 10
	local notifyConfigChange: ((string?) -> ())? = nil

	local function track(conn: RBXScriptConnection): RBXScriptConnection
		table.insert(Connections, conn)
		return conn
	end

	local function tweenProp(inst: Instance, info: TweenInfo, props: { [string]: any }): Tween
		-- Let Roblox TweenService merge independent property tweens on the same Instance without cancelling unrelated ones
		local tw = TweenService:Create(inst, info, props)
		table.insert(ActiveTweens, tw)
		tw:Play()
		return tw
	end

	local function findThemeToken(c: any, prop: string): string?
		if typeof(c) ~= "Color3" then
			return nil
		end
		local r = math.floor(c.R * 255 + 0.5)
		local g = math.floor(c.G * 255 + 0.5)
		local b = math.floor(c.B * 255 + 0.5)
		-- Disambiguate BorderStrong vs TextMuted when they share RGB in a palette
		if prop == "Color" then
			local bs = THEME.BorderStrong
			if bs and math.floor(bs.R * 255 + 0.5) == r and math.floor(bs.G * 255 + 0.5) == g and math.floor(bs.B * 255 + 0.5) == b then
				return "BorderStrong"
			end
		end
		for key, val in pairs(THEME) do
			if
				key ~= "BorderStrong"
				and math.floor(val.R * 255 + 0.5) == r
				and math.floor(val.G * 255 + 0.5) == g
				and math.floor(val.B * 255 + 0.5) == b
			then
				return key
			end
		end
		return nil
	end

	local function create(className: string, props: { [string]: any }, children: { Instance }?): any
		local inst = Instance.new(className)
		local parent = props.Parent
		local instName = tostring(props.Name or "")
		local skipBgBind = (instName == "Swatch") or (string.sub(instName, 1, 7) == "Preset_")
		for k, v in pairs(props) do
			if k ~= "Parent" then
				(inst :: any)[k] = v
				if COLOR_PROPS[k] and not (skipBgBind and k == "BackgroundColor3") then
					local tokenKey = findThemeToken(v, k)
					if tokenKey then
						table.insert(ThemeBindings, { Inst = inst, Prop = k, Key = tokenKey })
					end
				end
			end
		end
		if children then
			for _, child in ipairs(children) do
				child.Parent = inst
			end
		end
		if parent ~= nil then
			inst.Parent = parent
		end
		return inst
	end

	local function addCorner(parent: Instance, radius: UDim): UICorner
		return create("UICorner", { CornerRadius = radius, Parent = parent })
	end

	local function addStroke(parent: Instance, color: Color3?, thickness: number?): UIStroke
		return create("UIStroke", {
			Color = color or THEME.Border,
			Thickness = thickness or 1,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Parent = parent,
		})
	end

	local function addPadding(parent: Instance, top: number, right: number?, bottom: number?, left: number?): UIPadding
		local r = right or top
		local b = bottom or top
		local l = left or r
		return create("UIPadding", {
			PaddingTop = UDim.new(0, top),
			PaddingRight = UDim.new(0, r),
			PaddingBottom = UDim.new(0, b),
			PaddingLeft = UDim.new(0, l),
			Parent = parent,
		})
	end

	local function createIcon(iconName: string, sizePx: number, color: Color3?, parent: Instance?): ImageLabel
		local img = create("ImageLabel", {
			Name = "Icon_" .. iconName,
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(sizePx, sizePx),
			ImageColor3 = color or THEME.TextSecondary,
			ScaleType = Enum.ScaleType.Fit,
			Parent = parent,
		})
		applyLucideIcon(img, iconName)
		return img
	end

	local function bindHoverSurface(button: GuiButton, surface: GuiObject, stroke: UIStroke?, restBg: Color3, hoverBg: Color3)
		local restKey = findThemeToken(restBg, "BackgroundColor3")
		local hoverKey = findThemeToken(hoverBg, "BackgroundColor3")
		track(button.MouseEnter:Connect(function()
			tweenProp(surface, TWEEN.Fast, { BackgroundColor3 = if hoverKey then THEME[hoverKey] else hoverBg })
			if stroke then
				tweenProp(stroke, TWEEN.Fast, { Color = THEME.BorderHover })
			end
		end))
		track(button.MouseLeave:Connect(function()
			tweenProp(surface, TWEEN.Fast, { BackgroundColor3 = if restKey then THEME[restKey] else restBg })
			if stroke then
				tweenProp(stroke, TWEEN.Fast, { Color = THEME.Border })
			end
		end))
	end

	local guiName = "Basalt_" .. windowName:gsub("%s+", "")
	local guiParent = getGuiParent()
	local existingGui = guiParent:FindFirstChild(guiName)
	if existingGui then
		pcall(function()
			existingGui:Destroy()
		end)
	end

	local ScreenGui = create("ScreenGui", {
		Name = guiName,
		ResetOnSpawn = false,
		IgnoreGuiInset = true,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = guiParent,
	})

	local ToastHost = create("Frame", {
		Name = "ToastHost",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.fromOffset(300, 260),
		BackgroundTransparency = 1,
		ZIndex = 100,
		Parent = ScreenGui,
	})

	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = ToastHost,
	})

	local toastCounter = 0

	local function Notify(arg1: any, arg2: any?, arg3: any?, arg4: any?)
		if State.Destroyed then
			return
		end
		local title, message, iconName, stayTime
		if type(arg1) == "table" then
			title = tostring(arg1.Title or windowName)
			message = tostring(arg1.Content or arg1.Message or "")
			iconName = arg1.Icon or "info"
			stayTime = arg1.Duration or 2.6
		else
			title = tostring(arg1 or windowName)
			message = tostring(arg2 or "")
			iconName = arg3 or "info"
			stayTime = arg4 or 2.6
		end

		toastCounter += 1
		local card = create("Frame", {
			Name = "Toast_" .. tostring(toastCounter),
			LayoutOrder = toastCounter,
			Size = UDim2.new(1, 0, 0, 56),
			BackgroundColor3 = THEME.Card,
			BackgroundTransparency = 1,
			ClipsDescendants = true,
			ZIndex = 101,
			Parent = ToastHost,
		})
		addCorner(card, RADIUS.Card)
		local stroke = addStroke(card, THEME.BorderHover, 1)
		stroke.Transparency = 1

		local inner = create("Frame", {
			Name = "Inner",
			Position = UDim2.fromOffset(14, 0),
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			ZIndex = 102,
			Parent = card,
		})
		addPadding(inner, 10, 12, 10, 12)

		local badge = create("Frame", {
			Name = "IconBadge",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(28, 28),
			BackgroundColor3 = THEME.Tile,
			ZIndex = 103,
			Parent = inner,
		})
		addCorner(badge, RADIUS.Control)
		addStroke(badge, THEME.Border, 1)

		local icon = createIcon(iconName, 14, THEME.TextPrimary, badge)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.ZIndex = 104

		create("TextLabel", {
			Name = "Title",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(38, 1),
			Size = UDim2.new(1, -38, 0, 16),
			FontFace = FONTS.SemiBold,
			Text = title,
			TextColor3 = THEME.TextPrimary,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 103,
			Parent = inner,
		})

		create("TextLabel", {
			Name = "Body",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(38, 18),
			Size = UDim2.new(1, -38, 0, 16),
			FontFace = FONTS.Regular,
			Text = message,
			TextColor3 = THEME.TextSecondary,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			ZIndex = 103,
			Parent = inner,
		})

		tweenProp(card, TWEEN.Standard, { BackgroundTransparency = 0 })
		tweenProp(stroke, TWEEN.Standard, { Transparency = 0 })
		tweenProp(inner, TWEEN.Standard, { Position = UDim2.fromOffset(0, 0) })

		task.delay(stayTime, function()
			if State.Destroyed or not card.Parent then
				return
			end
			tweenProp(card, TWEEN.Fast, { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0) })
			tweenProp(stroke, TWEEN.Fast, { Transparency = 1 })
			task.delay(0.18, function()
				if card and card.Parent then
					card:Destroy()
				end
			end)
		end)
	end

	local function getTargetWindowSize(): Vector2
		local base = if State.Compact then LAYOUT.WindowCompact else LAYOUT.WindowNormal
		local cam = workspace and workspace.CurrentCamera
		if cam and cam.ViewportSize and cam.ViewportSize.X > 100 and cam.ViewportSize.Y > 100 then
			local maxW = math.max(360, cam.ViewportSize.X - 32)
			local maxH = math.max(260, cam.ViewportSize.Y - 32)
			return Vector2.new(math.min(base.X, maxW), math.min(base.Y, maxH))
		end
		return base
	end

	local initialSize = getTargetWindowSize()

	local MainFrame = create("Frame", {
		Name = "MainFrame",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(initialSize.X, initialSize.Y),
		BackgroundColor3 = THEME.Canvas,
		ClipsDescendants = true,
		Active = true,
		ZIndex = 1,
		Parent = ScreenGui,
	})
	addCorner(MainFrame, RADIUS.Window)
	local MainStroke = addStroke(MainFrame, THEME.Border, 1)

	local WindowScale = create("UIScale", {
		Scale = 1,
		Parent = MainFrame,
	})

	create("UISizeConstraint", {
		MinSize = Vector2.new(360, LAYOUT.TitlebarHeight),
		MaxSize = Vector2.new(1100, 760),
		Parent = MainFrame,
	})

	local Titlebar = create("Frame", {
		Name = "Titlebar",
		Size = UDim2.new(1, 0, 0, LAYOUT.TitlebarHeight),
		BackgroundColor3 = THEME.Chrome,
		Active = true,
		ZIndex = 10,
		Parent = MainFrame,
	})
	addCorner(Titlebar, RADIUS.Window)

	local TitlebarBottomSquare = create("Frame", {
		Name = "BottomSquareFill",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 10),
		BackgroundColor3 = THEME.Chrome,
		BorderSizePixel = 0,
		ZIndex = 10,
		Parent = Titlebar,
	})

	local TitlebarBottomDivider = create("Frame", {
		Name = "BottomDivider",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 1),
		BackgroundColor3 = THEME.Border,
		BorderSizePixel = 0,
		ZIndex = 11,
		Parent = Titlebar,
	})

	local TitleLeft = create("Frame", {
		Name = "LeftGroup",
		Position = UDim2.fromOffset(12, 0),
		Size = UDim2.new(0.65, 0, 1, 0),
		BackgroundTransparency = 1,
		ZIndex = 11,
		Parent = Titlebar,
	})

	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = TitleLeft,
	})

	local AppIconBadge = create("Frame", {
		Name = "AppIconBadge",
		LayoutOrder = 1,
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = THEME.Tile,
		ZIndex = 12,
		Parent = TitleLeft,
	})
	addCorner(AppIconBadge, RADIUS.Control)
	addStroke(AppIconBadge, THEME.Border, 1)

	local AppIcon = createIcon(windowIcon, 14, THEME.TextPrimary, AppIconBadge)
	AppIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	AppIcon.Position = UDim2.fromScale(0.5, 0.5)
	AppIcon.ZIndex = 13

	create("TextLabel", {
		Name = "BrandTitle",
		LayoutOrder = 2,
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 20),
		BackgroundTransparency = 1,
		FontFace = FONTS.Bold,
		Text = windowName,
		TextColor3 = THEME.TextPrimary,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 12,
		Parent = TitleLeft,
	})

	if type(windowSubtitle) == "string" and #windowSubtitle > 0 then
		create("TextLabel", {
			Name = "BrandTag",
			LayoutOrder = 3,
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 16),
			BackgroundTransparency = 1,
			FontFace = FONTS.Regular,
			Text = windowSubtitle,
			TextColor3 = THEME.TextMuted,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 12,
			Parent = TitleLeft,
		})
	end

	local TitleControls = create("Frame", {
		Name = "WindowControls",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 0),
		Size = UDim2.fromOffset(92, 26),
		BackgroundTransparency = 1,
		ZIndex = 11,
		Parent = Titlebar,
	})

	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Horizontal,
		HorizontalAlignment = Enum.HorizontalAlignment.Right,
		VerticalAlignment = Enum.VerticalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 6),
		Parent = TitleControls,
	})

	local function makeWindowButton(name: string, iconName: string, order: number)
		local btn = create("TextButton", {
			Name = name,
			LayoutOrder = order,
			Size = UDim2.fromOffset(26, 26),
			BackgroundColor3 = THEME.Tile,
			Text = "",
			AutoButtonColor = false,
			ZIndex = 12,
			Parent = TitleControls,
		})
		addCorner(btn, RADIUS.Control)
		local stroke = addStroke(btn, THEME.Border, 1)
		local icon = createIcon(iconName, 13, THEME.TextSecondary, btn)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.Position = UDim2.fromScale(0.5, 0.5)
		icon.ZIndex = 13

		bindHoverSurface(btn, btn, stroke, THEME.Tile, THEME.Hover)
		track(btn.MouseEnter:Connect(function()
			tweenProp(icon, TWEEN.Fast, { ImageColor3 = THEME.TextPrimary })
		end))
		track(btn.MouseLeave:Connect(function()
			tweenProp(icon, TWEEN.Fast, { ImageColor3 = THEME.TextSecondary })
		end))
		return btn, icon
	end

	local MinimizeBtn = makeWindowButton("MinimizeButton", "minus", 1)
	local CompactBtn, CompactIcon = makeWindowButton("CompactButton", "maximize-2", 2)
	local CloseBtn = makeWindowButton("CloseButton", "x", 3)

	do
		local dragging = false
		local dragStart: Vector3? = nil
		local startPos: UDim2? = nil

		track(Titlebar.InputBegan:Connect(function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = true
				dragStart = input.Position
				startPos = MainFrame.Position
			end
		end))

		track(UserInputService.InputChanged:Connect(function(input: InputObject)
			if not dragging or not dragStart or not startPos then
				return
			end
			if
				input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch
			then
				local delta = input.Position - dragStart
				MainFrame.Position = UDim2.new(
					startPos.X.Scale,
					startPos.X.Offset + delta.X,
					startPos.Y.Scale,
					startPos.Y.Offset + delta.Y
				)
			end
		end))

		track(UserInputService.InputEnded:Connect(function(input: InputObject)
			if
				input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch
			then
				dragging = false
			end
		end))
	end

	local BodyFrame = create("Frame", {
		Name = "Body",
		Position = UDim2.fromOffset(0, LAYOUT.TitlebarHeight),
		Size = UDim2.new(1, 0, 1, -LAYOUT.TitlebarHeight),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 2,
		Parent = MainFrame,
	})

	local Sidebar = create("Frame", {
		Name = "Sidebar",
		Size = UDim2.new(0, LAYOUT.SidebarCollapsed, 1, 0),
		BackgroundColor3 = THEME.Chrome,
		ClipsDescendants = true,
		ZIndex = 5,
		Parent = BodyFrame,
	})
	addCorner(Sidebar, RADIUS.Window)

	create("Frame", {
		Name = "TopSquareFill",
		Size = UDim2.new(1, 0, 0, 10),
		BackgroundColor3 = THEME.Chrome,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = Sidebar,
	})
	create("Frame", {
		Name = "RightSquareFill",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 10, 1, 0),
		BackgroundColor3 = THEME.Chrome,
		BorderSizePixel = 0,
		ZIndex = 5,
		Parent = Sidebar,
	})

	create("Frame", {
		Name = "RightDivider",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.new(0, 1, 1, 0),
		BackgroundColor3 = THEME.Border,
		BorderSizePixel = 0,
		ZIndex = 6,
		Parent = Sidebar,
	})

	local SidebarInner = create("Frame", {
		Name = "SidebarInner",
		Size = UDim2.new(1, -1, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 6,
		Parent = Sidebar,
	})
	addPadding(SidebarInner, 10, 8, 10, 8)

	local SidebarToggleBtn = create("TextButton", {
		Name = "SidebarToggle",
		Size = UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = THEME.Tile,
		Text = "",
		AutoButtonColor = false,
		ClipsDescendants = true,
		ZIndex = 7,
		Parent = SidebarInner,
	})
	addCorner(SidebarToggleBtn, RADIUS.Control)
	local SidebarToggleStroke = addStroke(SidebarToggleBtn, THEME.Border, 1)
	bindHoverSurface(SidebarToggleBtn, SidebarToggleBtn, SidebarToggleStroke, THEME.Tile, THEME.Hover)

	local SidebarToggleIcon = createIcon("panel-left-open", 15, THEME.TextSecondary, SidebarToggleBtn)
	SidebarToggleIcon.AnchorPoint = Vector2.new(0.5, 0.5)
	SidebarToggleIcon.Position = UDim2.fromScale(0.5, 0.5)
	SidebarToggleIcon.ZIndex = 8

	local SidebarToggleLabel = create("TextLabel", {
		Name = "Label",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(36, 0),
		Size = UDim2.new(1, -42, 1, 0),
		FontFace = FONTS.Medium,
		Text = "Collapse",
		TextColor3 = THEME.TextSecondary,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTransparency = 1,
		Visible = false,
		ZIndex = 8,
		Parent = SidebarToggleBtn,
	})

	local NavList = create("ScrollingFrame", {
		Name = "NavList",
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -96),
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 0,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		ZIndex = 7,
		Parent = SidebarInner,
	})

	create("UIListLayout", {
		FillDirection = Enum.FillDirection.Vertical,
		HorizontalAlignment = Enum.HorizontalAlignment.Center,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
		Parent = NavList,
	})

	local SidebarProfile = create("Frame", {
		Name = "SidebarProfile",
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 7,
		Parent = SidebarInner,
	})

	local SidebarAvatarFrame = create("Frame", {
		Name = "AvatarFrame",
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 2, 0.5, 0),
		Size = UDim2.fromOffset(36, 36),
		BackgroundColor3 = THEME.Tile,
		ClipsDescendants = true,
		ZIndex = 8,
		Parent = SidebarProfile,
	})
	addCorner(SidebarAvatarFrame, RADIUS.Card)
	addStroke(SidebarAvatarFrame, THEME.Border, 1)

	local SidebarAvatarImg = create("ImageLabel", {
		Name = "AvatarImage",
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		ScaleType = Enum.ScaleType.Crop,
		ZIndex = 9,
		Parent = SidebarAvatarFrame,
	})
	addCorner(SidebarAvatarImg, RADIUS.Card)

	local SidebarUserLabel = create("TextLabel", {
		Name = "UsernameLabel",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(46, 0),
		Size = UDim2.new(1, -48, 1, 0),
		FontFace = FONTS.Medium,
		Text = LocalPlayer and LocalPlayer.DisplayName or "Player",
		TextColor3 = THEME.TextSecondary,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		TextTransparency = 1,
		Visible = false,
		ZIndex = 8,
		Parent = SidebarProfile,
	})

	local ContentHost = create("Frame", {
		Name = "ContentHost",
		Position = UDim2.fromOffset(LAYOUT.SidebarCollapsed, 0),
		Size = UDim2.new(1, -LAYOUT.SidebarCollapsed, 1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		ZIndex = 3,
		Parent = BodyFrame,
	})

	local function SelectTab(tabName: string)
		local target = TabRegistry[tabName]
		if not target then
			return
		end
		State.ActiveTab = tabName

		for name, entry in pairs(TabRegistry) do
			local isActive = (name == tabName)
			if isActive then
				entry.Page.Visible = true
				entry.Page.Position = UDim2.fromOffset(0, 8)
				tweenProp(entry.Page, TWEEN.Standard, { Position = UDim2.fromOffset(0, 0) })
				tweenProp(entry.Button, TWEEN.Fast, { BackgroundColor3 = THEME.ActivePill })
				tweenProp(entry.Stroke, TWEEN.Fast, { Transparency = 0, Color = THEME.BorderHover })
				tweenProp(entry.Indicator, TWEEN.Standard, { Size = UDim2.fromOffset(3, 18) })
				tweenProp(entry.Icon, TWEEN.Fast, { ImageColor3 = THEME.White })
				tweenProp(entry.Label, TWEEN.Fast, { TextColor3 = THEME.White })
			else
				entry.Page.Visible = false
				tweenProp(entry.Button, TWEEN.Fast, { BackgroundColor3 = THEME.Chrome })
				tweenProp(entry.Stroke, TWEEN.Fast, { Transparency = 1 })
				tweenProp(entry.Indicator, TWEEN.Fast, { Size = UDim2.fromOffset(3, 0) })
				tweenProp(entry.Icon, TWEEN.Fast, { ImageColor3 = THEME.TextSecondary })
				tweenProp(entry.Label, TWEEN.Fast, { TextColor3 = THEME.TextSecondary })
			end
		end
	end

	local function createRawTab(tabName: string, iconName: string, order: number)
		local btn = create("TextButton", {
			Name = "Tab_" .. tabName:gsub("%s+", ""),
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundColor3 = THEME.Chrome,
			Text = "",
			AutoButtonColor = false,
			ClipsDescendants = true,
			ZIndex = 8,
			Parent = NavList,
		})
		addCorner(btn, RADIUS.Control)
		local stroke = addStroke(btn, THEME.Border, 1)
		stroke.Transparency = 1

		local indicator = create("Frame", {
			Name = "ActiveIndicator",
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 2, 0.5, 0),
			Size = UDim2.fromOffset(3, 0),
			BackgroundColor3 = THEME.White,
			BorderSizePixel = 0,
			ZIndex = 10,
			Parent = btn,
		})
		addCorner(indicator, RADIUS.Badge)

		local icon = createIcon(iconName, 17, THEME.TextSecondary, btn)
		if State.SidebarExpanded then
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 12, 0.5, 0)
		else
			icon.AnchorPoint = Vector2.new(0.5, 0.5)
			icon.Position = UDim2.fromScale(0.5, 0.5)
		end
		icon.ZIndex = 9

		local label = create("TextLabel", {
			Name = "TabLabel",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(40, 0),
			Size = UDim2.new(1, -46, 1, 0),
			FontFace = FONTS.Medium,
			Text = tabName,
			TextColor3 = THEME.TextSecondary,
			TextSize = 13,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			TextTransparency = if State.SidebarExpanded then 0 else 1,
			Visible = State.SidebarExpanded,
			ZIndex = 9,
			Parent = btn,
		})

		local page = create("ScrollingFrame", {
			Name = "Page_" .. tabName:gsub("%s+", ""),
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollingDirection = Enum.ScrollingDirection.Y,
			VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
			ScrollBarThickness = 4,
			ScrollBarImageColor3 = THEME.BorderHover,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ClipsDescendants = true,
			Visible = false,
			ZIndex = 4,
			Parent = ContentHost,
		})

		-- Inner Frame owns UIPadding so Scale=1 children fit strictly inside ScrollingFrame without horizontal overflow
		local pageContent = create("Frame", {
			Name = "PageContent",
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			ZIndex = 4,
			Parent = page,
		})
		addPadding(pageContent, LAYOUT.PagePadding, LAYOUT.PagePadding, LAYOUT.PagePadding, LAYOUT.PagePadding)

		local entry = {
			Name = tabName,
			Button = btn,
			Stroke = stroke,
			Indicator = indicator,
			Icon = icon,
			Label = label,
			Page = page,
			Content = pageContent,
		}
		TabRegistry[tabName] = entry

		track(btn.MouseEnter:Connect(function()
			if State.ActiveTab ~= tabName then
				tweenProp(btn, TWEEN.Fast, { BackgroundColor3 = THEME.Tile })
				tweenProp(icon, TWEEN.Fast, { ImageColor3 = THEME.TextPrimary })
				tweenProp(label, TWEEN.Fast, { TextColor3 = THEME.TextPrimary })
			end
		end))

		track(btn.MouseLeave:Connect(function()
			if State.ActiveTab ~= tabName then
				tweenProp(btn, TWEEN.Fast, { BackgroundColor3 = THEME.Chrome })
				tweenProp(icon, TWEEN.Fast, { ImageColor3 = THEME.TextSecondary })
				tweenProp(label, TWEEN.Fast, { TextColor3 = THEME.TextSecondary })
			end
		end))

		track(btn.MouseButton1Click:Connect(function()
			SelectTab(tabName)
		end))

		if State.ActiveTab == "" then
			SelectTab(tabName)
		end

		return entry
	end

	local function SetSidebarExpanded(expanded: boolean)
		State.SidebarExpanded = expanded
		local targetWidth = if expanded then LAYOUT.SidebarExpanded else LAYOUT.SidebarCollapsed

		tweenProp(Sidebar, TWEEN.Standard, { Size = UDim2.new(0, targetWidth, 1, 0) })
		tweenProp(ContentHost, TWEEN.Standard, {
			Position = UDim2.fromOffset(targetWidth, 0),
			Size = UDim2.new(1, -targetWidth, 1, 0),
		})

		applyLucideIcon(SidebarToggleIcon, if expanded then "panel-left-close" else "panel-left-open")
		if expanded then
			tweenProp(SidebarToggleIcon, TWEEN.Standard, {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 10, 0.5, 0),
			})
			SidebarToggleLabel.Visible = true
			tweenProp(SidebarToggleLabel, TWEEN.Standard, { TextTransparency = 0 })

			SidebarUserLabel.Visible = true
			tweenProp(SidebarUserLabel, TWEEN.Standard, { TextTransparency = 0 })

			for _, entry in pairs(TabRegistry) do
				tweenProp(entry.Icon, TWEEN.Standard, {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 12, 0.5, 0),
				})
				entry.Label.Visible = true
				tweenProp(entry.Label, TWEEN.Standard, { TextTransparency = 0 })
			end
		else
			tweenProp(SidebarToggleIcon, TWEEN.Standard, {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(0.5, 0.5),
			})
			tweenProp(SidebarToggleLabel, TWEEN.Fast, { TextTransparency = 1 })
			SidebarToggleLabel.Visible = false

			tweenProp(SidebarUserLabel, TWEEN.Fast, { TextTransparency = 1 })
			SidebarUserLabel.Visible = false

			for _, entry in pairs(TabRegistry) do
				tweenProp(entry.Icon, TWEEN.Standard, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
				})
				tweenProp(entry.Label, TWEEN.Fast, { TextTransparency = 1 })
				entry.Label.Visible = false
			end
		end
	end

	track(SidebarToggleBtn.MouseButton1Click:Connect(function()
		SetSidebarExpanded(not State.SidebarExpanded)
	end))

	local firstHideNoticeShown = false
	local visibilityAnimId = 0
	local visibilityTween: Tween? = nil

	local function SetVisible(visible: boolean, silent: boolean?)
		if State.Destroyed then
			return
		end
		State.Visible = visible
		visibilityAnimId += 1
		local myAnimId = visibilityAnimId

		if visibilityTween then
			pcall(function()
				visibilityTween:Cancel()
			end)
			visibilityTween = nil
		end

		MainFrame.BackgroundTransparency = 0
		MainStroke.Transparency = 0

		if visible then
			if not MainFrame.Visible then
				WindowScale.Scale = 0.001
				MainFrame.Visible = true
			end
			visibilityTween = tweenProp(WindowScale, TWEEN_OPEN, { Scale = 1 })
		else
			local tw = tweenProp(WindowScale, TWEEN_CLOSE, { Scale = 0.001 })
			visibilityTween = tw
			tw.Completed:Connect(function()
				if myAnimId == visibilityAnimId and not State.Visible and not State.Destroyed then
					MainFrame.Visible = false
				end
			end)
			if not silent and not firstHideNoticeShown then
				firstHideNoticeShown = true
				Notify(windowName .. " Hidden", "Press " .. formatKeyName(State.ToggleKey) .. " to reopen.", "info", 2.8)
			end
		end
	end

	local function SetMinimized(minimized: boolean)
		if State.Destroyed then
			return
		end
		State.Minimized = minimized
		local target = getTargetWindowSize()
		TitlebarBottomSquare.Visible = not minimized
		TitlebarBottomDivider.Visible = not minimized
		if minimized then
			BodyFrame.Visible = false
			tweenProp(MainFrame, TWEEN.Standard, { Size = UDim2.fromOffset(target.X, LAYOUT.TitlebarHeight) })
		else
			BodyFrame.Visible = true
			tweenProp(MainFrame, TWEEN.Standard, { Size = UDim2.fromOffset(target.X, target.Y) })
		end
	end

	local function SetCompact(compact: boolean)
		if State.Destroyed then
			return
		end
		State.Compact = compact
		applyLucideIcon(CompactIcon, if compact then "minimize-2" else "maximize-2")
		if not State.Minimized then
			local target = getTargetWindowSize()
			tweenProp(MainFrame, TWEEN.Standard, { Size = UDim2.fromOffset(target.X, target.Y) })
		end
	end

	track(MinimizeBtn.MouseButton1Click:Connect(function()
		SetMinimized(not State.Minimized)
	end))
	track(CompactBtn.MouseButton1Click:Connect(function()
		SetCompact(not State.Compact)
	end))
	track(CloseBtn.MouseButton1Click:Connect(function()
		SetVisible(false)
	end))

	local function createSectionCard(parent: Instance, title: string, iconName: string, order: number): Frame
		local card = create("Frame", {
			Name = "Section_" .. title:gsub("%s+", ""),
			LayoutOrder = order,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = THEME.Card,
			ClipsDescendants = false,
			Parent = parent,
		})
		addCorner(card, RADIUS.Card)
		addStroke(card, THEME.Border, 1)
		addPadding(card, 12, 12, 12, 12)

		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, LAYOUT.TileGap),
			Parent = card,
		})

		local header = create("Frame", {
			Name = "Header",
			LayoutOrder = 0,
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
			Parent = card,
		})
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			Padding = UDim.new(0, 6),
			Parent = header,
		})
		createIcon(iconName, 14, THEME.TextSecondary, header)
		create("TextLabel", {
			Name = "SectionTitle",
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 20),
			BackgroundTransparency = 1,
			FontFace = FONTS.Bold,
			Text = title,
			TextColor3 = THEME.TextPrimary,
			TextSize = 14,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = header,
		})

		create("Frame", {
			Name = "HeaderRule",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = THEME.Border,
			BorderSizePixel = 0,
			Parent = card,
		})

		return card
	end

	local function registerControl(flag: string?, handle: any)
		table.insert(StatefulControls, handle)
		if type(flag) == "string" and #flag > 0 then
			Flags[flag] = handle
		end
		return handle
	end

	local function buildSectionAPI(card: Frame, tabName: string)
		local orderCounter = 2
		local function nextOrder(): number
			orderCounter += 1
			return orderCounter
		end

		local Section = {
			Root = card,
		}

		function Section:CreateToggle(opts: {
			Name: string,
			Description: string?,
			Default: boolean?,
			Flag: string?,
			Callback: ((boolean) -> ())?,
		})
			local value = opts.Default == true
			local rowHeight = if opts.Description then 46 else 36

			local row = create("TextButton", {
				Name = "Toggle_" .. opts.Name:gsub("%s+", ""),
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, rowHeight),
				BackgroundColor3 = THEME.Tile,
				Text = "",
				AutoButtonColor = false,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(row, RADIUS.Control)
			local rowStroke = addStroke(row, THEME.Border, 1)
			addPadding(row, 8, 10, 8, 10)
			bindHoverSurface(row, row, rowStroke, THEME.Tile, THEME.Hover)

			create("TextLabel", {
				Name = "Title",
				Position = UDim2.fromOffset(0, if opts.Description then 0 else 2),
				Size = UDim2.new(1, -50, 0, 16),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = opts.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			})

			if opts.Description then
				create("TextLabel", {
					Name = "Description",
					Position = UDim2.fromOffset(0, 17),
					Size = UDim2.new(1, -50, 0, 13),
					BackgroundTransparency = 1,
					FontFace = FONTS.Regular,
					Text = opts.Description,
					TextColor3 = THEME.TextMuted,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Parent = row,
				})
			end

			local trackFrame = create("Frame", {
				Name = "Track",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(36, 18),
				BackgroundColor3 = if value then THEME.ActivePill else THEME.Canvas,
				Parent = row,
			})
			addCorner(trackFrame, RADIUS.Full)
			local trackStroke = addStroke(trackFrame, if value then THEME.SliderEdge else THEME.Border, 1)

			local knob = create("Frame", {
				Name = "Knob",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = if value then UDim2.new(1, -15, 0.5, 0) else UDim2.new(0, 3, 0.5, 0),
				Size = UDim2.fromOffset(12, 12),
				BackgroundColor3 = if value then THEME.White else THEME.TextMuted,
				Parent = trackFrame,
			})
			addCorner(knob, RADIUS.Full)

			local function setValue(nextVal: boolean, suppressCallback: boolean?)
				value = nextVal == true
				tweenProp(trackFrame, TWEEN.Fast, {
					BackgroundColor3 = if value then THEME.ActivePill else THEME.Canvas,
				})
				tweenProp(trackStroke, TWEEN.Fast, {
					Color = if value then THEME.SliderEdge else THEME.Border,
				})
				tweenProp(knob, TWEEN.Fast, {
					Position = if value then UDim2.new(1, -15, 0.5, 0) else UDim2.new(0, 3, 0.5, 0),
					BackgroundColor3 = if value then THEME.White else THEME.TextMuted,
				})
				if not suppressCallback and opts.Callback then
					opts.Callback(value)
				end
				if not suppressCallback and opts.Flag and notifyConfigChange then
					notifyConfigChange(opts.Flag)
				end
			end

			track(row.MouseButton1Click:Connect(function()
				setValue(not value)
			end))

			return registerControl(opts.Flag, {
				Type = "Toggle",
				Root = row,
				Get = function()
					return value
				end,
				Set = setValue,
			})
		end

		function Section:CreateSlider(opts: {
			Name: string,
			Min: number,
			Max: number,
			Step: number?,
			Default: number?,
			Suffix: string?,
			Flag: string?,
			Callback: ((number) -> ())?,
		})
			local minVal = opts.Min
			local maxVal = opts.Max
			local step = opts.Step or 1
			local suffix = opts.Suffix or ""
			local currentVal = quantize(if opts.Default ~= nil then opts.Default else minVal, minVal, maxVal, step)

			local container = create("Frame", {
				Name = "Slider_" .. opts.Name:gsub("%s+", ""),
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, 52),
				BackgroundColor3 = THEME.Tile,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(container, RADIUS.Control)
			local containerStroke = addStroke(container, THEME.Border, 1)
			addPadding(container, 8, 10, 8, 10)

			local topRow = create("Frame", {
				Name = "TopRow",
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				Parent = container,
			})

			create("TextLabel", {
				Name = "Title",
				Size = UDim2.new(0.65, 0, 1, 0),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = opts.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = topRow,
			})

			local valueLabel = create("TextLabel", {
				Name = "ValueLabel",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0.35, 0, 1, 0),
				BackgroundTransparency = 1,
				FontFace = FONTS.SemiBold,
				Text = formatNumber(currentVal, step) .. suffix,
				TextColor3 = THEME.TextSecondary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = topRow,
			})

			local trackBg = create("Frame", {
				Name = "SliderTrack",
				Position = UDim2.fromOffset(0, 22),
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundColor3 = THEME.Canvas,
				ClipsDescendants = true,
				Active = true,
				ZIndex = 5,
				Parent = container,
			})
			addCorner(trackBg, RADIUS.Badge)
			local trackStroke = addStroke(trackBg, THEME.Border, 1)

			local alpha0 = if maxVal > minVal then (currentVal - minVal) / (maxVal - minVal) else 0

			local fill = create("Frame", {
				Name = "ActiveFill",
				Size = UDim2.new(alpha0, 0, 1, 0),
				BackgroundColor3 = THEME.ActivePill,
				BorderSizePixel = 0,
				ClipsDescendants = true,
				ZIndex = 6,
				Parent = trackBg,
			})
			addCorner(fill, RADIUS.Badge)

			create("Frame", {
				Name = "RightEdgeCap",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.fromScale(1, 0),
				Size = UDim2.new(0, 2, 1, 0),
				BackgroundColor3 = THEME.SliderEdge,
				BorderSizePixel = 0,
				ZIndex = 8,
				Parent = fill,
			})

			local particles = {}
			for i = 1, 12 do
				local pxSize = if i % 3 == 0 then 2 else 1
				local xSeed = ((i * 73) % 100) / 100
				local ySeed = 0.18 + (((i * 41) % 64) / 100)
				local speed = 0.08 + ((i % 4) * 0.035)
				local phase = i * 0.85
				local dot = create("Frame", {
					Name = "P_" .. tostring(i),
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(xSeed, ySeed),
					Size = UDim2.fromOffset(pxSize, pxSize),
					BackgroundColor3 = THEME.White,
					BackgroundTransparency = 0.45,
					BorderSizePixel = 0,
					ZIndex = 7,
					Parent = fill,
				})
				table.insert(particles, {
					Dot = dot,
					X = xSeed,
					BaseY = ySeed,
					Speed = speed,
					Phase = phase,
				})
			end

			local inlineBox = create("TextBox", {
				Name = "DirectEntryBox",
				Position = UDim2.fromOffset(0, 19),
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundColor3 = THEME.InlineInput,
				TextColor3 = THEME.White,
				PlaceholderColor3 = THEME.TextMuted,
				PlaceholderText = formatNumber(minVal, step) .. " - " .. formatNumber(maxVal, step),
				FontFace = FONTS.Medium,
				TextSize = 12,
				Text = "",
				ClearTextOnFocus = false,
				Visible = false,
				ZIndex = 20,
				Parent = container,
			})
			addCorner(inlineBox, RADIUS.Badge)
			addStroke(inlineBox, THEME.BorderStrong, 1)

			local editingInline = false
			local dragging = false
			local lastClickClock = 0

			local function setValue(nextVal: number, suppressCallback: boolean?)
				currentVal = quantize(nextVal, minVal, maxVal, step)
				local alpha = if maxVal > minVal then math.clamp((currentVal - minVal) / (maxVal - minVal), 0, 1) else 0
				valueLabel.Text = formatNumber(currentVal, step) .. suffix
				tweenProp(fill, TWEEN.Fast, { Size = UDim2.new(alpha, 0, 1, 0) })
				if not suppressCallback and opts.Callback then
					opts.Callback(currentVal)
				end
				if not suppressCallback and opts.Flag and notifyConfigChange then
					notifyConfigChange(opts.Flag)
				end
			end

			local function setFromPositionX(screenX: number)
				local trackWidth = trackBg.AbsoluteSize.X
				if trackWidth <= 0 then
					return
				end
				local rel = math.clamp((screenX - trackBg.AbsolutePosition.X) / trackWidth, 0, 1)
				setValue(minVal + (maxVal - minVal) * rel)
			end

			local function openInlineEntry()
				if editingInline then
					return
				end
				editingInline = true
				dragging = false
				inlineBox.Text = formatNumber(currentVal, step)
				inlineBox.Visible = true
				pcall(function()
					inlineBox:CaptureFocus()
				end)
			end

			local function closeInlineEntry(commit: boolean)
				if not editingInline then
					return
				end
				editingInline = false
				local textVal = inlineBox.Text
				inlineBox.Visible = false
				if commit then
					local parsed = tonumber(textVal)
					if parsed and parsed == parsed then
						setValue(parsed)
					end
				end
			end

			track(inlineBox.FocusLost:Connect(function()
				if editingInline then
					closeInlineEntry(true)
				end
			end))

			track(UserInputService.InputBegan:Connect(function(input: InputObject)
				if editingInline and input.KeyCode == Enum.KeyCode.Escape then
					closeInlineEntry(false)
					pcall(function()
						inlineBox:ReleaseFocus()
					end)
				end
			end))

			track(topRow.InputBegan:Connect(function(input: InputObject)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					local now = os.clock()
					if (now - lastClickClock) <= 0.32 then
						lastClickClock = 0
						openInlineEntry()
					else
						lastClickClock = now
					end
				end
			end))

			track(trackBg.InputBegan:Connect(function(input: InputObject)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					local now = os.clock()
					if (now - lastClickClock) <= 0.32 then
						lastClickClock = 0
						openInlineEntry()
						return
					end
					lastClickClock = now
					dragging = true
					tweenProp(trackStroke, TWEEN.Fast, { Color = THEME.BorderHover })
					setFromPositionX(input.Position.X)
				end
			end))

			track(UserInputService.InputChanged:Connect(function(input: InputObject)
				if not dragging or editingInline then
					return
				end
				if
					input.UserInputType == Enum.UserInputType.MouseMovement
					or input.UserInputType == Enum.UserInputType.Touch
				then
					setFromPositionX(input.Position.X)
				end
			end))

			track(UserInputService.InputEnded:Connect(function(input: InputObject)
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch
				then
					if dragging then
						dragging = false
						tweenProp(trackStroke, TWEEN.Fast, { Color = THEME.Border })
					end
				end
			end))

			track(container.MouseEnter:Connect(function()
				tweenProp(containerStroke, TWEEN.Fast, { Color = THEME.BorderHover })
			end))
			track(container.MouseLeave:Connect(function()
				tweenProp(containerStroke, TWEEN.Fast, { Color = THEME.Border })
			end))

			table.insert(ParticleSliders, {
				TabName = tabName,
				Particles = particles,
			})

			return registerControl(opts.Flag, {
				Type = "Slider",
				Root = container,
				Get = function()
					return currentVal
				end,
				Set = setValue,
				OpenInlineEntry = openInlineEntry,
			})
		end

		function Section:CreateKeybind(opts: {
			Name: string,
			Description: string?,
			Default: any,
			AllowMouse: boolean?,
			Flag: string?,
			Callback: ((any) -> ())?,
		})
			local currentKey = opts.Default
			local listening = false
			local listenArmedAt = 0
			local rowHeight = if opts.Description then 46 else 36

			local row = create("Frame", {
				Name = "Keybind_" .. opts.Name:gsub("%s+", ""),
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, rowHeight),
				BackgroundColor3 = THEME.Tile,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(row, RADIUS.Control)
			local rowStroke = addStroke(row, THEME.Border, 1)
			addPadding(row, 8, 10, 8, 10)

			create("TextLabel", {
				Name = "Title",
				Position = UDim2.fromOffset(0, if opts.Description then 0 else 2),
				Size = UDim2.new(1, -84, 0, 16),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = opts.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			})

			if opts.Description then
				create("TextLabel", {
					Name = "Description",
					Position = UDim2.fromOffset(0, 17),
					Size = UDim2.new(1, -84, 0, 13),
					BackgroundTransparency = 1,
					FontFace = FONTS.Regular,
					Text = opts.Description,
					TextColor3 = THEME.TextMuted,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Parent = row,
				})
			end

			local pill = create("TextButton", {
				Name = "KeyPill",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(72, 24),
				BackgroundColor3 = THEME.Canvas,
				FontFace = FONTS.SemiBold,
				Text = formatKeyName(currentKey),
				TextColor3 = THEME.TextPrimary,
				TextSize = 11,
				AutoButtonColor = false,
				Parent = row,
			})
			addCorner(pill, RADIUS.Badge)
			local pillStroke = addStroke(pill, THEME.Border, 1)

			local function stopListening()
				listening = false
				State.CapturingKeybind = false
				State.LastCaptureEndedAt = os.clock()
				pill.Text = formatKeyName(currentKey)
				tweenProp(pillStroke, TWEEN.Fast, { Color = THEME.Border })
				tweenProp(pill, TWEEN.Fast, { BackgroundColor3 = THEME.Canvas })
			end

			local function setKey(newKey: any, suppressCallback: boolean?)
				currentKey = newKey
				pill.Text = formatKeyName(currentKey)
				if not suppressCallback and opts.Callback then
					opts.Callback(currentKey)
				end
				if not suppressCallback and opts.Flag and notifyConfigChange then
					notifyConfigChange(opts.Flag)
				end
			end

			local function startListening()
				listening = true
				State.CapturingKeybind = true
				listenArmedAt = os.clock()
				pill.Text = "..."
				tweenProp(pillStroke, TWEEN.Fast, { Color = THEME.SliderEdge })
				tweenProp(pill, TWEEN.Fast, { BackgroundColor3 = THEME.ActivePill })
			end

			track(pill.MouseButton1Click:Connect(function()
				if listening then
					stopListening()
				else
					startListening()
				end
			end))

			track(UserInputService.InputBegan:Connect(function(input: InputObject)
				if not listening then
					return
				end
				if
					input.UserInputType == Enum.UserInputType.MouseButton1
					and (os.clock() - listenArmedAt) < 0.08
				then
					return
				end
				if input.UserInputType == Enum.UserInputType.Keyboard then
					if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace then
						stopListening()
						return
					end
					if input.KeyCode ~= Enum.KeyCode.Unknown then
						setKey(input.KeyCode)
						stopListening()
					end
				elseif opts.AllowMouse ~= false then
					if
						input.UserInputType == Enum.UserInputType.MouseButton1
						or input.UserInputType == Enum.UserInputType.MouseButton2
						or input.UserInputType == Enum.UserInputType.MouseButton3
					then
						setKey(input.UserInputType)
						stopListening()
					end
				end
			end))

			track(row.MouseEnter:Connect(function()
				tweenProp(rowStroke, TWEEN.Fast, { Color = THEME.BorderHover })
			end))
			track(row.MouseLeave:Connect(function()
				tweenProp(rowStroke, TWEEN.Fast, { Color = THEME.Border })
			end))

			return registerControl(opts.Flag, {
				Type = "Keybind",
				Root = row,
				Pill = pill,
				Get = function()
					return currentKey
				end,
				Set = setKey,
			})
		end

		function Section:CreateDropdown(opts: {
			Name: string,
			Options: { string },
			Default: any?,
			Multi: boolean?,
			Flag: string?,
			Callback: ((any) -> ())?,
		})
			local currentOptions: { string } = {}
			for _, o in ipairs(opts.Options or {}) do
				table.insert(currentOptions, o)
			end
			local isMulti = opts.Multi == true
			local isOpen = false
			local selectedSingle: string = if not isMulti then (opts.Default or currentOptions[1] or "") else ""
			local selectedMulti: { [string]: boolean } = {}
			if isMulti and type(opts.Default) == "table" then
				for _, item in ipairs(opts.Default) do
					selectedMulti[item] = true
				end
			end

			local function getDisplaySummary(): string
				if not isMulti then
					return selectedSingle
				end
				local chosen = {}
				for _, opt in ipairs(currentOptions) do
					if selectedMulti[opt] then
						table.insert(chosen, opt)
					end
				end
				if #chosen == 0 then
					return "None"
				elseif #chosen <= 2 then
					return table.concat(chosen, ", ")
				else
					return tostring(#chosen) .. " selected"
				end
			end

			local wrapper = create("Frame", {
				Name = "Dropdown_" .. opts.Name:gsub("%s+", ""),
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, 38),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = THEME.Tile,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(wrapper, RADIUS.Control)
			local wrapStroke = addStroke(wrapper, THEME.Border, 1)

			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = wrapper,
			})

			local headerBtn = create("TextButton", {
				Name = "Header",
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = THEME.Tile,
				Text = "",
				AutoButtonColor = false,
				Parent = wrapper,
			})
			addPadding(headerBtn, 0, 10, 0, 10)
			bindHoverSurface(headerBtn, headerBtn, wrapStroke, THEME.Tile, THEME.Hover)

			create("TextLabel", {
				Name = "Title",
				Size = UDim2.new(0.48, 0, 1, 0),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = opts.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = headerBtn,
			})

			local summaryLabel = create("TextLabel", {
				Name = "Summary",
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -20, 0, 0),
				Size = UDim2.new(0.46, 0, 1, 0),
				BackgroundTransparency = 1,
				FontFace = FONTS.Regular,
				Text = getDisplaySummary(),
				TextColor3 = THEME.TextSecondary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Right,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = headerBtn,
			})

			local chevron = createIcon("chevron-down", 14, THEME.TextMuted, headerBtn)
			chevron.AnchorPoint = Vector2.new(1, 0.5)
			chevron.Position = UDim2.new(1, 0, 0.5, 0)

			local listHeight = (#currentOptions * 28) + math.max(0, #currentOptions - 1) * 4 + 12
			local listFrame = create("Frame", {
				Name = "OptionsList",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundColor3 = THEME.Canvas,
				ClipsDescendants = true,
				Visible = false,
				Parent = wrapper,
			})
			addPadding(listFrame, 6, 8, 6, 8)

			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
				Parent = listFrame,
			})

			local optionRows: { [string]: { Button: TextButton, Check: ImageLabel, Label: TextLabel } } = {}

			local function refreshVisuals()
				summaryLabel.Text = getDisplaySummary()
				for _, optName in ipairs(currentOptions) do
					local rowObj = optionRows[optName]
					if rowObj then
						local active = if isMulti then (selectedMulti[optName] == true) else (selectedSingle == optName)
						rowObj.Button.BackgroundColor3 = if active then THEME.ActivePill else THEME.Canvas
						rowObj.Label.TextColor3 = if active then THEME.White else THEME.TextSecondary
						rowObj.Check.Visible = active
					end
				end
			end

			local function setOpen(openState: boolean)
				isOpen = openState
				tweenProp(chevron, TWEEN.Fast, { Rotation = if isOpen then 180 else 0 })
				if isOpen then
					listFrame.Visible = true
					tweenProp(listFrame, TWEEN.Standard, { Size = UDim2.new(1, 0, 0, listHeight) })
				else
					tweenProp(listFrame, TWEEN.Fast, { Size = UDim2.new(1, 0, 0, 0) })
					task.delay(0.16, function()
						if not isOpen and listFrame.Parent then
							listFrame.Visible = false
						end
					end)
				end
			end

			local function selectOption(optName: string, suppressCallback: boolean?)
				if isMulti then
					selectedMulti[optName] = not selectedMulti[optName]
				else
					selectedSingle = optName
					setOpen(false)
				end
				refreshVisuals()
				if not suppressCallback and opts.Callback then
					if isMulti then
						local copy = {}
						for _, o in ipairs(currentOptions) do
							if selectedMulti[o] then
								table.insert(copy, o)
							end
						end
						opts.Callback(copy)
					else
						opts.Callback(selectedSingle)
					end
				end
				if not suppressCallback and opts.Flag and notifyConfigChange then
					notifyConfigChange(opts.Flag)
				end
			end

			local function rebuildOptionRows()
				for _, child in ipairs(listFrame:GetChildren()) do
					if child:IsA("TextButton") then
						child:Destroy()
					end
				end
				table.clear(optionRows)
				listHeight = (#currentOptions * 28) + math.max(0, #currentOptions - 1) * 4 + 12

				for idx, optName in ipairs(currentOptions) do
					local itemBtn = create("TextButton", {
						Name = "Opt_" .. optName,
						LayoutOrder = idx,
						Size = UDim2.new(1, 0, 0, 28),
						BackgroundColor3 = THEME.Canvas,
						Text = "",
						AutoButtonColor = false,
						Parent = listFrame,
					})
					addCorner(itemBtn, RADIUS.Badge)
					addPadding(itemBtn, 0, 8, 0, 8)

					local lbl = create("TextLabel", {
						Name = "Label",
						Size = UDim2.new(1, -20, 1, 0),
						BackgroundTransparency = 1,
						FontFace = FONTS.Regular,
						Text = optName,
						TextColor3 = THEME.TextSecondary,
						TextSize = 12,
						TextXAlignment = Enum.TextXAlignment.Left,
						Parent = itemBtn,
					})

					local checkIcon = createIcon("check", 13, THEME.White, itemBtn)
					checkIcon.AnchorPoint = Vector2.new(1, 0.5)
					checkIcon.Position = UDim2.new(1, 0, 0.5, 0)
					checkIcon.Visible = false

					optionRows[optName] = { Button = itemBtn, Check = checkIcon, Label = lbl }

					track(itemBtn.MouseButton1Click:Connect(function()
						selectOption(optName)
					end))
				end

				if isOpen then
					listFrame.Size = UDim2.new(1, 0, 0, listHeight)
				end
				refreshVisuals()
			end

			rebuildOptionRows()

			track(headerBtn.MouseButton1Click:Connect(function()
				setOpen(not isOpen)
			end))

			return registerControl(opts.Flag, {
				Type = "Dropdown",
				Root = wrapper,
				SetOpen = setOpen,
				Select = selectOption,
				Refresh = refreshVisuals,
				SetOptions = function(newOptions: { string }, newDefault: any?)
					table.clear(currentOptions)
					for _, o in ipairs(newOptions or {}) do
						table.insert(currentOptions, o)
					end
					if not isMulti then
						if type(newDefault) == "string" then
							selectedSingle = newDefault
						else
							local stillThere = false
							for _, o in ipairs(currentOptions) do
								if o == selectedSingle then
									stillThere = true
									break
								end
							end
							if not stillThere then
								selectedSingle = currentOptions[1] or ""
							end
						end
					end
					rebuildOptionRows()
				end,
				Get = function()
					if isMulti then
						local out = {}
						for _, o in ipairs(currentOptions) do
							if selectedMulti[o] then
								table.insert(out, o)
							end
						end
						return out
					end
					return selectedSingle
				end,
				Set = function(val: any, suppressCallback: boolean?)
					if isMulti and type(val) == "table" then
						table.clear(selectedMulti)
						for _, v in ipairs(val) do
							selectedMulti[v] = true
						end
					elseif not isMulti and type(val) == "string" then
						selectedSingle = val
					end
					refreshVisuals()
					if not suppressCallback and opts.Callback then
						opts.Callback(val)
					end
					if not suppressCallback and opts.Flag and notifyConfigChange then
						notifyConfigChange(opts.Flag)
					end
				end,
			})
		end

		function Section:CreateInput(opts: {
			Name: string,
			Placeholder: string?,
			Default: string?,
			Flag: string?,
			Callback: ((string) -> ())?,
		})
			local boxWrap = create("Frame", {
				Name = "Input_" .. opts.Name:gsub("%s+", ""),
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, 56),
				BackgroundColor3 = THEME.Tile,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(boxWrap, RADIUS.Control)
			addStroke(boxWrap, THEME.Border, 1)
			addPadding(boxWrap, 8, 10, 8, 10)

			create("TextLabel", {
				Name = "Title",
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = opts.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = boxWrap,
			})

			local field = create("Frame", {
				Name = "Field",
				Position = UDim2.fromOffset(0, 18),
				Size = UDim2.new(1, 0, 0, 24),
				BackgroundColor3 = THEME.Canvas,
				ClipsDescendants = true,
				Parent = boxWrap,
			})
			addCorner(field, RADIUS.Badge)
			local fieldStroke = addStroke(field, THEME.Border, 1)

			local searchIcon = createIcon("search", 12, THEME.TextMuted, field)
			searchIcon.AnchorPoint = Vector2.new(0, 0.5)
			searchIcon.Position = UDim2.new(0, 8, 0.5, 0)

			local textBox = create("TextBox", {
				Name = "TextBox",
				Position = UDim2.fromOffset(26, 0),
				Size = UDim2.new(1, -32, 1, 0),
				BackgroundTransparency = 1,
				FontFace = FONTS.Regular,
				Text = opts.Default or "",
				PlaceholderText = opts.Placeholder or "Type here...",
				PlaceholderColor3 = THEME.TextMuted,
				TextColor3 = THEME.TextPrimary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				Parent = field,
			})

			track(textBox.Focused:Connect(function()
				tweenProp(fieldStroke, TWEEN.Fast, { Color = THEME.BorderHover })
			end))
			track(textBox.FocusLost:Connect(function()
				tweenProp(fieldStroke, TWEEN.Fast, { Color = THEME.Border })
				if opts.Callback then
					opts.Callback(textBox.Text)
				end
				if opts.Flag and notifyConfigChange then
					notifyConfigChange(opts.Flag)
				end
			end))

			return registerControl(opts.Flag, {
				Type = "Input",
				Root = boxWrap,
				TextBox = textBox,
				Get = function()
					return textBox.Text
				end,
				Set = function(txt: string)
					textBox.Text = txt
				end,
			})
		end

		function Section:CreateNumberInput(opts: {
			Name: string,
			Description: string?,
			Min: number?,
			Max: number?,
			Step: number?,
			Default: number?,
			Suffix: string?,
			Placeholder: string?,
			Flag: string?,
			Callback: ((number) -> ())?,
		})
			local minVal = opts.Min
			local maxVal = opts.Max
			local step = opts.Step or 1
			local suffix = opts.Suffix or ""

			local function normalizeNumber(raw: number): number
				local v = raw
				if minVal ~= nil and maxVal ~= nil then
					v = quantize(v, minVal, maxVal, step)
				else
					if minVal ~= nil and v < minVal then
						v = minVal
					end
					if maxVal ~= nil and v > maxVal then
						v = maxVal
					end
					if step and step > 0 then
						local anchor = minVal or 0
						v = anchor + math.floor(((v - anchor) / step) + 0.5) * step
						if minVal ~= nil and v < minVal then
							v = minVal
						end
						if maxVal ~= nil and v > maxVal then
							v = maxVal
						end
					end
					v = math.floor(v * 10000 + 0.5) / 10000
				end
				if v == 0 then
					v = 0
				end
				return v
			end

			local initial = if opts.Default ~= nil then opts.Default else (minVal or 0)
			local currentVal = normalizeNumber(initial)
			local rowHeight = if opts.Description then 46 else 36

			local row = create("Frame", {
				Name = "NumberInput_" .. opts.Name:gsub("%s+", ""),
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, rowHeight),
				AutomaticSize = if opts.Description then Enum.AutomaticSize.Y else Enum.AutomaticSize.None,
				BackgroundColor3 = THEME.Tile,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(row, RADIUS.Control)
			local rowStroke = addStroke(row, THEME.Border, 1)
			addPadding(row, 8, 10, 8, 10)
			if opts.Description then
				create("UISizeConstraint", {
					MinSize = Vector2.new(0, rowHeight),
					Parent = row,
				})
			end

			create("TextLabel", {
				Name = "Title",
				Position = UDim2.fromOffset(0, if opts.Description then 0 else 2),
				Size = UDim2.new(1, -84, 0, 16),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = opts.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = row,
			})

			if opts.Description then
				create("TextLabel", {
					Name = "Description",
					Position = UDim2.fromOffset(0, 17),
					Size = UDim2.new(1, -84, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					FontFace = FONTS.Regular,
					Text = opts.Description,
					TextColor3 = THEME.TextMuted,
					TextSize = 11,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					Parent = row,
				})
			end

			local pill = create("Frame", {
				Name = "NumberPill",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(72, 24),
				BackgroundColor3 = THEME.Canvas,
				ClipsDescendants = true,
				Parent = row,
			})
			addCorner(pill, RADIUS.Badge)
			local pillStroke = addStroke(pill, THEME.Border, 1)

			local textBox = create("TextBox", {
				Name = "NumberBox",
				Position = UDim2.fromOffset(4, 0),
				Size = UDim2.new(1, -8, 1, 0),
				BackgroundTransparency = 1,
				FontFace = FONTS.SemiBold,
				Text = formatNumber(currentVal, step) .. suffix,
				PlaceholderText = opts.Placeholder or "0",
				PlaceholderColor3 = THEME.TextMuted,
				TextColor3 = THEME.TextPrimary,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Center,
				ClearTextOnFocus = false,
				Parent = pill,
			})

			local function formatDisplay(): string
				return formatNumber(currentVal, step) .. suffix
			end

			local function setValue(nextVal: number, suppressCallback: boolean?)
				local parsed = tonumber(nextVal)
				if not parsed or parsed ~= parsed or parsed == math.huge or parsed == -math.huge then
					textBox.Text = formatDisplay()
					return
				end
				local normalized = normalizeNumber(parsed)
				local changed = normalized ~= currentVal
				currentVal = normalized
				textBox.Text = formatDisplay()
				if changed and not suppressCallback and opts.Callback then
					opts.Callback(currentVal)
				end
			end

			track(textBox.Focused:Connect(function()
				textBox.Text = formatNumber(currentVal, step)
				tweenProp(pillStroke, TWEEN.Fast, { Color = THEME.SliderEdge })
				tweenProp(pill, TWEEN.Fast, { BackgroundColor3 = THEME.ActivePill })
			end))

			track(textBox.FocusLost:Connect(function()
				tweenProp(pillStroke, TWEEN.Fast, { Color = THEME.Border })
				tweenProp(pill, TWEEN.Fast, { BackgroundColor3 = THEME.Canvas })
				local rawText = textBox.Text:gsub("%s+", "")
				if #suffix > 0 then
					local cleanSuffix = suffix:gsub("%s+", "")
					if #cleanSuffix > 0 and rawText:sub(-#cleanSuffix) == cleanSuffix then
						rawText = rawText:sub(1, -#cleanSuffix - 1)
					end
				end
				local parsed = tonumber(rawText)
				if parsed then
					setValue(parsed)
				else
					textBox.Text = formatDisplay()
				end
			end))

			track(row.MouseEnter:Connect(function()
				tweenProp(rowStroke, TWEEN.Fast, { Color = THEME.BorderHover })
			end))
			track(row.MouseLeave:Connect(function()
				tweenProp(rowStroke, TWEEN.Fast, { Color = THEME.Border })
			end))

			return registerControl(opts.Flag, {
				Type = "NumberInput",
				Root = row,
				Pill = pill,
				TextBox = textBox,
				Get = function()
					return currentVal
				end,
				Set = setValue,
			})
		end

		function Section:CreateButton(opts: {
			Name: string,
			Description: string?,
			Icon: string?,
			Callback: (() -> ())?,
		})
			local btn = create("TextButton", {
				Name = "Button_" .. opts.Name:gsub("%s+", ""),
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, if opts.Description then 44 else 36),
				BackgroundColor3 = THEME.Tile,
				Text = "",
				AutoButtonColor = false,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(btn, RADIUS.Control)
			local btnStroke = addStroke(btn, THEME.Border, 1)
			addPadding(btn, 8, 10, 8, 10)
			bindHoverSurface(btn, btn, btnStroke, THEME.Tile, THEME.Hover)

			local btnScale = create("UIScale", { Scale = 1, Parent = btn })

			local icon = createIcon(opts.Icon or "play", 14, THEME.TextPrimary, btn)
			icon.AnchorPoint = Vector2.new(0, 0.5)
			icon.Position = UDim2.new(0, 0, 0.5, 0)

			create("TextLabel", {
				Name = "Title",
				Position = UDim2.fromOffset(22, if opts.Description then 0 else 2),
				Size = UDim2.new(1, -24, 0, 16),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = opts.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = btn,
			})

			if opts.Description then
				create("TextLabel", {
					Name = "Subtitle",
					Position = UDim2.fromOffset(22, 16),
					Size = UDim2.new(1, -24, 0, 13),
					BackgroundTransparency = 1,
					FontFace = FONTS.Regular,
					Text = opts.Description,
					TextColor3 = THEME.TextMuted,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					Parent = btn,
				})
			end

			local callbackFn = opts.Callback
			track(btn.MouseButton1Click:Connect(function()
				tweenProp(btnScale, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.98 })
				task.delay(0.08, function()
					if btnScale.Parent then
						tweenProp(btnScale, TWEEN.Fast, { Scale = 1 })
					end
				end)
				if callbackFn then
					callbackFn()
				end
			end))

			return {
				Type = "Button",
				Root = btn,
				Click = function()
					if callbackFn then
						callbackFn()
					end
				end,
			}
		end

		function Section:CreateColorPicker(opts: {
			Name: string,
			Default: Color3?,
			Flag: string?,
			Callback: ((Color3) -> ())?,
		})
			local currentColor = opts.Default or Color3.fromRGB(244, 244, 245)
			local isOpen = false

			local wrapper = create("Frame", {
				Name = "ColorPicker_" .. opts.Name:gsub("%s+", ""),
				LayoutOrder = nextOrder(),
				Size = UDim2.new(1, 0, 0, 38),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = THEME.Tile,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(wrapper, RADIUS.Control)
			local wrapStroke = addStroke(wrapper, THEME.Border, 1)

			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = wrapper,
			})

			local headerBtn = create("TextButton", {
				Name = "Header",
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 38),
				BackgroundColor3 = THEME.Tile,
				Text = "",
				AutoButtonColor = false,
				Parent = wrapper,
			})
			addPadding(headerBtn, 0, 10, 0, 10)
			bindHoverSurface(headerBtn, headerBtn, wrapStroke, THEME.Tile, THEME.Hover)

			create("TextLabel", {
				Name = "Title",
				Size = UDim2.new(0.55, 0, 1, 0),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = opts.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 13,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = headerBtn,
			})

			local hexLabel = create("TextLabel", {
				Name = "HexReadout",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -36, 0.5, 0),
				Size = UDim2.fromOffset(64, 16),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = color3ToHex(currentColor),
				TextColor3 = THEME.TextSecondary,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Right,
				Parent = headerBtn,
			})

			local swatch = create("Frame", {
				Name = "Swatch",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(28, 18),
				BackgroundColor3 = currentColor,
				Parent = headerBtn,
			})
			addCorner(swatch, RADIUS.Badge)
			addStroke(swatch, THEME.BorderHover, 1)

			local panel = create("Frame", {
				Name = "PickerPanel",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				BackgroundColor3 = THEME.Canvas,
				ClipsDescendants = true,
				Visible = false,
				Parent = wrapper,
			})
			addPadding(panel, 8, 10, 8, 10)

			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
				Parent = panel,
			})

			local swatchRow = create("Frame", {
				Name = "PresetSwatches",
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 20),
				BackgroundTransparency = 1,
				Parent = panel,
			})
			create("UIGridLayout", {
				CellPadding = UDim2.fromOffset(6, 0),
				CellSize = UDim2.new(1 / 6, -5, 0, 18),
				FillDirectionMaxCells = 6,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Parent = swatchRow,
			})

			local channelFills: { [string]: Frame } = {}
			local channelLabels: { [string]: TextLabel } = {}

			local function applyColor(c: Color3, suppressCallback: boolean?)
				currentColor = c
				swatch.BackgroundColor3 = c
				hexLabel.Text = color3ToHex(c)
				local r = math.floor(c.R * 255 + 0.5)
				local g = math.floor(c.G * 255 + 0.5)
				local b = math.floor(c.B * 255 + 0.5)
				if channelFills.R then
					channelFills.R.Size = UDim2.new(c.R, 0, 1, 0)
					channelLabels.R.Text = "R " .. tostring(r)
				end
				if channelFills.G then
					channelFills.G.Size = UDim2.new(c.G, 0, 1, 0)
					channelLabels.G.Text = "G " .. tostring(g)
				end
				if channelFills.B then
					channelFills.B.Size = UDim2.new(c.B, 0, 1, 0)
					channelLabels.B.Text = "B " .. tostring(b)
				end
				if not suppressCallback and opts.Callback then
					opts.Callback(currentColor)
				end
				if not suppressCallback and opts.Flag and notifyConfigChange then
					notifyConfigChange(opts.Flag)
				end
			end

			local presets = {
				Color3.fromRGB(244, 244, 245),
				Color3.fromRGB(161, 161, 170),
				Color3.fromRGB(113, 113, 122),
				Color3.fromRGB(82, 82, 91),
				Color3.fromRGB(56, 56, 64),
				Color3.fromRGB(24, 24, 27),
			}
			for idx, presetColor in ipairs(presets) do
				local pBtn = create("TextButton", {
					Name = "Preset_" .. tostring(idx),
					LayoutOrder = idx,
					BackgroundColor3 = presetColor,
					Text = "",
					AutoButtonColor = false,
					Parent = swatchRow,
				})
				addCorner(pBtn, RADIUS.Badge)
				addStroke(pBtn, THEME.BorderHover, 1)
				track(pBtn.MouseButton1Click:Connect(function()
					applyColor(presetColor)
				end))
			end

			local channels = { "R", "G", "B" }
			for idx, ch in ipairs(channels) do
				local chRow = create("Frame", {
					Name = "Channel_" .. ch,
					LayoutOrder = idx + 1,
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					Parent = panel,
				})

				local chLbl = create("TextLabel", {
					Name = "Label",
					Size = UDim2.fromOffset(38, 18),
					BackgroundTransparency = 1,
					FontFace = FONTS.Medium,
					Text = ch .. " 0",
					TextColor3 = THEME.TextSecondary,
					TextSize = 11,
					TextXAlignment = Enum.TextXAlignment.Left,
					Parent = chRow,
				})
				channelLabels[ch] = chLbl

				local chTrack = create("Frame", {
					Name = "Track",
					Position = UDim2.fromOffset(42, 4),
					Size = UDim2.new(1, -42, 0, 10),
					BackgroundColor3 = THEME.Tile,
					ClipsDescendants = true,
					Active = true,
					Parent = chRow,
				})
				addCorner(chTrack, RADIUS.Badge)
				addStroke(chTrack, THEME.Border, 1)

				local chFill = create("Frame", {
					Name = "Fill",
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundColor3 = THEME.SliderEdge,
					BorderSizePixel = 0,
					Parent = chTrack,
				})
				addCorner(chFill, RADIUS.Badge)
				channelFills[ch] = chFill

				local draggingCh = false
				local function updateCh(screenX: number)
					local w = chTrack.AbsoluteSize.X
					if w <= 0 then
						return
					end
					local a = math.clamp((screenX - chTrack.AbsolutePosition.X) / w, 0, 1)
					local r, g, b = currentColor.R, currentColor.G, currentColor.B
					if ch == "R" then
						r = a
					elseif ch == "G" then
						g = a
					else
						b = a
					end
					applyColor(Color3.new(r, g, b))
				end

				track(chTrack.InputBegan:Connect(function(input: InputObject)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingCh = true
						updateCh(input.Position.X)
					end
				end))
				track(UserInputService.InputChanged:Connect(function(input: InputObject)
					if draggingCh and input.UserInputType == Enum.UserInputType.MouseMovement then
						updateCh(input.Position.X)
					end
				end))
				track(UserInputService.InputEnded:Connect(function(input: InputObject)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						draggingCh = false
					end
				end))
			end

			applyColor(currentColor, true)

			local function setOpen(openState: boolean)
				isOpen = openState
				if isOpen then
					panel.Visible = true
					tweenProp(panel, TWEEN.Standard, { Size = UDim2.new(1, 0, 0, 108) })
				else
					tweenProp(panel, TWEEN.Fast, { Size = UDim2.new(1, 0, 0, 0) })
					task.delay(0.16, function()
						if not isOpen and panel.Parent then
							panel.Visible = false
						end
					end)
				end
			end

			track(headerBtn.MouseButton1Click:Connect(function()
				setOpen(not isOpen)
			end))

			return registerControl(opts.Flag, {
				Type = "ColorPicker",
				Root = wrapper,
				Get = function()
					return currentColor
				end,
				Set = applyColor,
				SetOpen = setOpen,
			})
		end

		function Section:CreateDivider()
			return create("Frame", {
				Name = "Divider_" .. tostring(nextOrder()),
				LayoutOrder = orderCounter,
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = THEME.Border,
				BorderSizePixel = 0,
				Parent = card,
			})
		end

		function Section:CreateLabel(arg: string | { Text: string })
			local text = if type(arg) == "table" then tostring(arg.Text or "") else tostring(arg or "")
			local lbl = create("TextLabel", {
				Name = "Label_" .. tostring(nextOrder()),
				LayoutOrder = orderCounter,
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				FontFace = FONTS.SemiBold,
				Text = text,
				TextColor3 = THEME.TextPrimary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = card,
			})
			return {
				Root = lbl,
				Set = function(nextText: string)
					lbl.Text = nextText
				end,
			}
		end

		function Section:CreateParagraph(opts: { Title: string, Content: string })
			local box = create("Frame", {
				Name = "Paragraph_" .. tostring(nextOrder()),
				LayoutOrder = orderCounter,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundColor3 = THEME.Tile,
				ClipsDescendants = true,
				Parent = card,
			})
			addCorner(box, RADIUS.Control)
			addStroke(box, THEME.Border, 1)
			addPadding(box, 8, 10, 8, 10)
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 4),
				Parent = box,
			})
			local titleLbl = create("TextLabel", {
				Name = "Title",
				LayoutOrder = 1,
				Size = UDim2.new(1, 0, 0, 15),
				BackgroundTransparency = 1,
				FontFace = FONTS.SemiBold,
				Text = opts.Title,
				TextColor3 = THEME.TextPrimary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = box,
			})
			local bodyLbl = create("TextLabel", {
				Name = "Body",
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				FontFace = FONTS.Regular,
				Text = opts.Content,
				TextColor3 = THEME.TextSecondary,
				TextSize = 11,
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = box,
			})
			return {
				Root = box,
				Set = function(newTitle: string?, newContent: string?)
					if newTitle then
						titleLbl.Text = newTitle
					end
					if newContent then
						bodyLbl.Text = newContent
					end
				end,
			}
		end

		return Section
	end

	local HomeRefs: { [string]: any } = {}

	local function updateAvatarThumbnails()
		if not LocalPlayer then
			return
		end
		local ok, url = pcall(function()
			return Players:GetUserThumbnailAsync(
				LocalPlayer.UserId,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size100x100
			)
		end)
		if ok and type(url) == "string" and #url > 0 then
			SidebarAvatarImg.Image = url
			if HomeRefs.HeaderAvatar then
				HomeRefs.HeaderAvatar.Image = url
			end
		end
	end

	if includeHome then
		local HomeTab = createRawTab("Home", "house", 1)
		local page = HomeTab.Content
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, LAYOUT.CardGap),
			Parent = page,
		})

		local headerRow = create("Frame", {
			Name = "HeaderRow",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 76),
			BackgroundTransparency = 1,
			Parent = page,
		})

		local avatarCard = create("Frame", {
			Name = "AvatarCard",
			Size = UDim2.fromOffset(76, 76),
			BackgroundColor3 = THEME.Card,
			ClipsDescendants = true,
			Parent = headerRow,
		})
		addCorner(avatarCard, RADIUS.Card)
		addStroke(avatarCard, THEME.Border, 1)

		local headerAvatarImg = create("ImageLabel", {
			Name = "HeaderAvatar",
			Position = UDim2.fromOffset(4, 4),
			Size = UDim2.new(1, -8, 1, -8),
			BackgroundColor3 = THEME.Tile,
			ScaleType = Enum.ScaleType.Crop,
			Parent = avatarCard,
		})
		addCorner(headerAvatarImg, RADIUS.Control)
		HomeRefs.HeaderAvatar = headerAvatarImg

		local greetCard = create("Frame", {
			Name = "GreetingCard",
			Position = UDim2.fromOffset(88, 0),
			Size = UDim2.new(1, -88, 1, 0),
			BackgroundColor3 = THEME.Card,
			ClipsDescendants = true,
			Parent = headerRow,
		})
		addCorner(greetCard, RADIUS.Card)
		addStroke(greetCard, THEME.Border, 1)
		addPadding(greetCard, 16, 18, 16, 18)

		local displayName = (LocalPlayer and LocalPlayer.DisplayName) or "Player"
		local userName = (LocalPlayer and LocalPlayer.Name) or "Player"

		create("TextLabel", {
			Name = "GreetingTitle",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 2),
			Size = UDim2.new(1, 0, 0, 22),
			FontFace = FONTS.Bold,
			Text = "Hello, " .. displayName,
			TextColor3 = THEME.TextPrimary,
			TextSize = 18,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = greetCard,
		})

		create("TextLabel", {
			Name = "GreetingSubtitle",
			BackgroundTransparency = 1,
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, 0, 0, 16),
			FontFace = FONTS.Regular,
			Text = userName .. " - " .. windowName,
			TextColor3 = THEME.TextSecondary,
			TextSize = 12,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = greetCard,
		})

		local bentoRow = create("Frame", {
			Name = "BentoGrid",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Parent = page,
		})
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, LAYOUT.CardGap),
			Parent = bentoRow,
		})

		local leftCol = create("Frame", {
			Name = "LeftColumn",
			LayoutOrder = 1,
			Size = UDim2.new(0.54, -6, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Parent = bentoRow,
		})
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, LAYOUT.CardGap),
			Parent = leftCol,
		})

		local rightCol = create("Frame", {
			Name = "RightColumn",
			LayoutOrder = 2,
			Size = UDim2.new(0.46, -6, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Parent = bentoRow,
		})
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, LAYOUT.CardGap),
			Parent = rightCol,
		})

		local function makeCardHeader(parent: Instance, iconName: string, title: string, subtitle: string)
			local head = create("Frame", {
				Name = "CardHeader",
				Size = UDim2.new(1, 0, 0, 36),
				BackgroundTransparency = 1,
				Parent = parent,
			})
			local titleRow = create("Frame", {
				Name = "TitleRow",
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Parent = head,
			})
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 6),
				Parent = titleRow,
			})
			createIcon(iconName, 14, THEME.TextSecondary, titleRow)
			create("TextLabel", {
				Name = "Title",
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 18),
				BackgroundTransparency = 1,
				FontFace = FONTS.Bold,
				Text = title,
				TextColor3 = THEME.TextPrimary,
				TextSize = 15,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = titleRow,
			})
			create("TextLabel", {
				Name = "Subtitle",
				Position = UDim2.fromOffset(0, 20),
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				FontFace = FONTS.Regular,
				Text = subtitle,
				TextColor3 = THEME.TextMuted,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = head,
			})
		end

		local function makeStatTile(parent: Instance, title: string, initialValue: string, iconName: string)
			local tile = create("Frame", {
				Name = "Tile_" .. title:gsub("%s+", ""),
				BackgroundColor3 = THEME.Tile,
				ClipsDescendants = true,
				Parent = parent,
			})
			addCorner(tile, RADIUS.Control)
			addStroke(tile, THEME.Border, 1)
			addPadding(tile, 8, 10, 8, 10)

			local topRow = create("Frame", {
				Name = "TopRow",
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				Parent = tile,
			})
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 5),
				Parent = topRow,
			})
			createIcon(iconName, 12, THEME.TextMuted, topRow)
			create("TextLabel", {
				Name = "TileTitle",
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 14),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = title,
				TextColor3 = THEME.TextPrimary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = topRow,
			})
			local valLabel = create("TextLabel", {
				Name = "TileValue",
				Position = UDim2.fromOffset(0, 18),
				Size = UDim2.new(1, 0, 0, 16),
				BackgroundTransparency = 1,
				FontFace = FONTS.Regular,
				Text = initialValue,
				TextColor3 = THEME.TextSecondary,
				TextSize = 11,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = tile,
			})
			return tile, valLabel
		end

		local serverCard = create("Frame", {
			Name = "ServerCard",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 320),
			BackgroundColor3 = THEME.Card,
			ClipsDescendants = false,
			Parent = leftCol,
		})
		addCorner(serverCard, RADIUS.Card)
		addStroke(serverCard, THEME.Border, 1)
		addPadding(serverCard, 12, 12, 12, 12)

		makeCardHeader(serverCard, "server", "Server", "Information on the session you're currently in")

		local serverGrid = create("Frame", {
			Name = "ServerGrid",
			Position = UDim2.fromOffset(0, 44),
			Size = UDim2.new(1, 0, 0, 168),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			Parent = serverCard,
		})
		create("UIGridLayout", {
			CellPadding = UDim2.fromOffset(LAYOUT.TileGap, LAYOUT.TileGap),
			CellSize = UDim2.new(0.5, -4, 0, 80),
			FillDirectionMaxCells = 2,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = serverGrid,
		})

		local _, playersVal = makeStatTile(serverGrid, "Players", "0 playing", "users")
		local _, maxPlayersVal = makeStatTile(
			serverGrid,
			"Maximum Players",
			tostring(Players.MaxPlayers or 0) .. " players can join this server",
			"user-plus"
		)
		local _, latencyVal = makeStatTile(serverGrid, "Latency", "-- ms", "activity")
		local _, regionVal = makeStatTile(serverGrid, "Server Region", "Detecting...", "globe")

		local runtimeTile, uptimeVal = makeStatTile(serverCard, "Runtime", "00:00:00", "clock")
		runtimeTile.Position = UDim2.fromOffset(0, 220)
		runtimeTile.Size = UDim2.new(1, 0, 0, 76)

		HomeRefs.PlayersValue = playersVal
		HomeRefs.MaxPlayersValue = maxPlayersVal
		HomeRefs.LatencyValue = latencyVal
		HomeRefs.RegionValue = regionVal
		HomeRefs.UptimeValue = uptimeVal

		local execCard = create("Frame", {
			Name = "ExecutorCard",
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 108),
			BackgroundColor3 = THEME.Card,
			ClipsDescendants = true,
			Parent = rightCol,
		})
		addCorner(execCard, RADIUS.Card)
		addStroke(execCard, THEME.Border, 1)
		addPadding(execCard, 14, 14, 14, 14)

		local execTop = create("Frame", {
			Name = "ExecTop",
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			Parent = execCard,
		})

		local execBadge = create("Frame", {
			Name = "ExecBadge",
			Size = UDim2.fromOffset(32, 32),
			BackgroundColor3 = THEME.Tile,
			Parent = execTop,
		})
		addCorner(execBadge, RADIUS.Control)
		addStroke(execBadge, THEME.Border, 1)

		local execIcon = createIcon("cpu", 15, THEME.TextPrimary, execBadge)
		execIcon.AnchorPoint = Vector2.new(0.5, 0.5)
		execIcon.Position = UDim2.fromScale(0.5, 0.5)

		create("TextLabel", {
			Name = "ExecutorName",
			Position = UDim2.fromOffset(42, 0),
			Size = UDim2.new(1, -116, 0, 32),
			BackgroundTransparency = 1,
			FontFace = FONTS.Bold,
			Text = detectExecutorName(),
			TextColor3 = THEME.TextPrimary,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
			Parent = execTop,
		})

		local statusPill = create("Frame", {
			Name = "StatusPill",
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(66, 22),
			BackgroundColor3 = THEME.Tile,
			Parent = execTop,
		})
		addCorner(statusPill, RADIUS.Badge)
		addStroke(statusPill, THEME.Border, 1)

		local statusIcon = createIcon("shield-check", 11, THEME.TextPrimary, statusPill)
		statusIcon.AnchorPoint = Vector2.new(0, 0.5)
		statusIcon.Position = UDim2.new(0, 6, 0.5, 0)

		create("TextLabel", {
			Name = "StatusText",
			Position = UDim2.fromOffset(20, 0),
			Size = UDim2.new(1, -24, 1, 0),
			BackgroundTransparency = 1,
			FontFace = FONTS.Medium,
			Text = "Ready",
			TextColor3 = THEME.TextPrimary,
			TextSize = 11,
			TextXAlignment = Enum.TextXAlignment.Left,
			Parent = statusPill,
		})

		create("TextLabel", {
			Name = "ExecutorStatus",
			Position = UDim2.fromOffset(0, 42),
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			FontFace = FONTS.Regular,
			Text = "Your executor seems to support this script.",
			TextColor3 = THEME.TextSecondary,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			Parent = execCard,
		})

		local friendsCard = create("Frame", {
			Name = "FriendsCard",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 200),
			BackgroundColor3 = THEME.Card,
			ClipsDescendants = false,
			Parent = rightCol,
		})
		addCorner(friendsCard, RADIUS.Card)
		addStroke(friendsCard, THEME.Border, 1)
		addPadding(friendsCard, 12, 12, 12, 12)

		makeCardHeader(friendsCard, "users-round", "Friends", "Find out what your friends are currently doing")

		local friendsGrid = create("Frame", {
			Name = "FriendsGrid",
			Position = UDim2.fromOffset(0, 44),
			Size = UDim2.new(1, 0, 1, -44),
			BackgroundTransparency = 1,
			ClipsDescendants = false,
			Parent = friendsCard,
		})
		create("UIGridLayout", {
			CellPadding = UDim2.fromOffset(LAYOUT.TileGap, LAYOUT.TileGap),
			CellSize = UDim2.new(0.5, -4, 0, 60),
			FillDirectionMaxCells = 2,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = friendsGrid,
		})

		local _, friendsInServerVal = makeStatTile(friendsGrid, "In Server", "0", "user-check")
		local _, friendsOfflineVal = makeStatTile(friendsGrid, "Offline", "--", "user-x")
		local _, friendsOnlineVal = makeStatTile(friendsGrid, "Online", "--", "wifi")
		local _, friendsAllVal = makeStatTile(friendsGrid, "All", "--", "users")

		HomeRefs.FriendsInServer = friendsInServerVal
		HomeRefs.FriendsOffline = friendsOfflineVal
		HomeRefs.FriendsOnline = friendsOnlineVal
		HomeRefs.FriendsAll = friendsAllVal

		local function detectServerRegion(): string
			local okLoc, locale = pcall(function()
				return LocalizationService.RobloxLocaleId
			end)
			if okLoc and type(locale) == "string" and #locale > 0 then
				return "Client (" .. locale .. ")"
			end
			return "Unknown"
		end

		local function readLatencyMs(): number?
			local okStats, pingVal = pcall(function()
				local net = Stats and Stats.Network
				local item = net and net.ServerStatsItem and net.ServerStatsItem["Data Ping"]
				if item and type(item.GetValue) == "function" then
					return item:GetValue()
				end
				return nil
			end)
			if okStats and type(pingVal) == "number" and pingVal == pingVal and pingVal >= 0 then
				return math.floor(pingVal + 0.5)
			end
			if LocalPlayer and type(LocalPlayer.GetNetworkPing) == "function" then
				local okPing, sec = pcall(function()
					return LocalPlayer:GetNetworkPing()
				end)
				if okPing and type(sec) == "number" and sec == sec and sec >= 0 then
					return math.floor(sec * 1000 + 0.5)
				end
			end
			return nil
		end

		local function updateServerStats()
			if State.Destroyed then
				return
			end
			HomeRefs.PlayersValue.Text = tostring(#Players:GetPlayers()) .. " playing"
			HomeRefs.MaxPlayersValue.Text = tostring(Players.MaxPlayers or 0) .. " players can join this server"
			local ping = readLatencyMs()
			HomeRefs.LatencyValue.Text = if ping then (tostring(ping) .. " ms") else "-- ms"
			HomeRefs.UptimeValue.Text = formatDuration(os.clock() - State.SessionStart)
		end

		local function updateFriendsInServer()
			if State.Destroyed or not LocalPlayer then
				return
			end
			local count = 0
			for _, plr in ipairs(Players:GetPlayers()) do
				if plr ~= LocalPlayer then
					local ok, isFriend = pcall(function()
						return LocalPlayer:IsFriendsWith(plr.UserId)
					end)
					if ok and isFriend then
						count += 1
					end
				end
			end
			HomeRefs.FriendsInServer.Text = tostring(count)
		end

		local function updateFriendsDirectory()
			if State.Destroyed or not LocalPlayer then
				return
			end
			updateFriendsInServer()

			local onlineCount: number? = nil
			local okOnline, onlineList = pcall(function()
				return LocalPlayer:GetFriendsOnline(200)
			end)
			if okOnline and type(onlineList) == "table" then
				onlineCount = #onlineList
				HomeRefs.FriendsOnline.Text = tostring(onlineCount)
			else
				HomeRefs.FriendsOnline.Text = "--"
			end

			local totalCount: number? = nil
			local okPages, pages = pcall(function()
				return Players:GetFriendsAsync(LocalPlayer.UserId)
			end)
			if okPages and pages then
				local sum = 0
				local pageGuard = 0
				while pageGuard < 25 do
					pageGuard += 1
					local okCur, current = pcall(function()
						return pages:GetCurrentPage()
					end)
					if not okCur or type(current) ~= "table" then
						break
					end
					sum += #current
					if pages.IsFinished then
						break
					end
					local okNext = pcall(function()
						pages:AdvanceToNextPageAsync()
					end)
					if not okNext then
						break
					end
				end
				totalCount = sum
				HomeRefs.FriendsAll.Text = tostring(totalCount)
			else
				HomeRefs.FriendsAll.Text = "--"
			end

			if totalCount ~= nil and onlineCount ~= nil then
				HomeRefs.FriendsOffline.Text = tostring(math.max(0, totalCount - onlineCount))
			else
				HomeRefs.FriendsOffline.Text = "--"
			end
		end

		HomeRefs.RegionValue.Text = detectServerRegion()
		updateServerStats()

		track(Players.PlayerAdded:Connect(function()
			updateServerStats()
			updateFriendsInServer()
		end))
		track(Players.PlayerRemoving:Connect(function()
			updateServerStats()
			updateFriendsInServer()
		end))

		task.spawn(updateFriendsDirectory)
		task.spawn(function()
			local friendRefreshCounter = 0
			while not State.Destroyed do
				task.wait(1)
				if State.Destroyed then
					break
				end
				updateServerStats()
				friendRefreshCounter += 1
				if friendRefreshCounter >= 30 then
					friendRefreshCounter = 0
					task.spawn(updateFriendsDirectory)
				end
			end
		end)
	end

	local Destroy: () -> ()
	local themeButtons: { [string]: { Button: TextButton, Stroke: UIStroke, Check: ImageLabel } } = {}

	local function SetTheme(presetName: string, suppressToast: boolean?)
		local palette = THEMES[presetName]
		if not palette then
			return
		end
		State.SelectedTheme = presetName
		for k, v in pairs(palette) do
			THEME[k] = v
		end

		local aliveBindings = {}
		for _, b in ipairs(ThemeBindings) do
			if b.Inst and b.Inst.Parent ~= nil then
				table.insert(aliveBindings, b)
				local targetColor = THEME[b.Key]
				if targetColor then
					if suppressToast then
						(b.Inst :: any)[b.Prop] = targetColor
					else
						tweenProp(b.Inst, TWEEN.Standard, { [b.Prop] = targetColor })
					end
				end
			end
		end
		ThemeBindings = aliveBindings

		if State.ActiveTab ~= "" then
			SelectTab(State.ActiveTab)
		end
		for _, ctrl in ipairs(StatefulControls) do
			if ctrl.Type == "Toggle" and type(ctrl.Set) == "function" then
				ctrl.Set(ctrl.Get(), true)
			elseif ctrl.Type == "Dropdown" and type(ctrl.Refresh) == "function" then
				ctrl.Refresh()
			end
		end

		for name, obj in pairs(themeButtons) do
			local active = (name == presetName)
			tweenProp(obj.Button, TWEEN.Fast, {
				BackgroundColor3 = if active then THEME.ActivePill else THEME.Tile,
			})
			tweenProp(obj.Stroke, TWEEN.Fast, {
				Color = if active then THEME.SliderEdge else THEME.Border,
			})
			obj.Check.Visible = active
		end

		if not suppressToast then
			Notify("Theme Applied", "Switched to " .. presetName .. ".", "palette", 2.0)
		end
	end

	Destroy = function()
		if State.Destroyed then
			return
		end
		State.Destroyed = true
		State.CapturingKeybind = false

		for _, tw in ipairs(ActiveTweens) do
			pcall(function()
				tw:Cancel()
			end)
		end
		table.clear(ActiveTweens)

		for _, conn in ipairs(Connections) do
			pcall(function()
				conn:Disconnect()
			end)
		end
		table.clear(Connections)

		if type(GLOBAL_ENV) == "table" and type(GLOBAL_ENV._BasaltWindows) == "table" then
			if GLOBAL_ENV._BasaltWindows[windowName] == Destroy then
				GLOBAL_ENV._BasaltWindows[windowName] = nil
			end
		end

		if ScreenGui and ScreenGui.Parent then
			pcall(function()
				ScreenGui:Destroy()
			end)
		end
	end

	if type(GLOBAL_ENV) == "table" then
		GLOBAL_ENV._BasaltWindows[windowName] = Destroy
	end

	-- =========================================================================
	-- Config Manager (File-backed JSON persistence + Autoload / Autosave)
	-- =========================================================================
	local fsRead = GLOBAL_ENV and GLOBAL_ENV.readfile
	local fsWrite = GLOBAL_ENV and GLOBAL_ENV.writefile
	local fsIsFile = GLOBAL_ENV and GLOBAL_ENV.isfile
	local fsIsFolder = GLOBAL_ENV and GLOBAL_ENV.isfolder
	local fsMakeFolder = GLOBAL_ENV and GLOBAL_ENV.makefolder
	local fsListFiles = GLOBAL_ENV and GLOBAL_ENV.listfiles
	local fsDelFile = GLOBAL_ENV and GLOBAL_ENV.delfile
	local fsSupported = type(fsRead) == "function"
		and type(fsWrite) == "function"
		and type(fsIsFile) == "function"
		and type(fsListFiles) == "function"

	local safeFolderName = (windowName:gsub("[^%w_%-]", "_"))
	if #safeFolderName == 0 then
		safeFolderName = "Basalt"
	end
	local configRoot = "BasaltConfigs"
	local configDir = configRoot .. "/" .. safeFolderName
	local metaFilePath = configDir .. "/_meta.json"

	local function ensureConfigDir(): boolean
		if not fsSupported then
			return false
		end
		if type(fsIsFolder) == "function" and type(fsMakeFolder) == "function" then
			if not fsIsFolder(configRoot) then
				pcall(fsMakeFolder, configRoot)
			end
			if not fsIsFolder(configDir) then
				pcall(fsMakeFolder, configDir)
			end
		end
		return true
	end

	local function sanitizeConfigName(raw: string?): string
		local s = tostring(raw or ""):gsub("^%s+", ""):gsub("%s+$", "")
		s = s:gsub("[^%w_%-%s]", ""):gsub("%s+", "_")
		return s
	end

	local function configPathFor(name: string): string
		return configDir .. "/" .. name .. ".json"
	end

	local configMeta: { Autoload: boolean, Autosave: boolean, ActiveConfig: string } = {
		Autoload = false,
		Autosave = false,
		ActiveConfig = "",
	}
	local isLoadingConfig = false
	local autosaveQueued = false

	local function saveMeta()
		if not ensureConfigDir() then
			return
		end
		pcall(function()
			fsWrite(metaFilePath, HttpService:JSONEncode(configMeta))
		end)
	end

	local function loadMeta()
		if not ensureConfigDir() then
			return
		end
		if fsIsFile(metaFilePath) then
			local ok, raw = pcall(fsRead, metaFilePath)
			if ok and type(raw) == "string" and #raw > 0 then
				local decOk, decoded = pcall(function()
					return HttpService:JSONDecode(raw)
				end)
				if decOk and type(decoded) == "table" then
					configMeta.Autoload = decoded.Autoload == true
					configMeta.Autosave = decoded.Autosave == true
					configMeta.ActiveConfig = if type(decoded.ActiveConfig) == "string" then decoded.ActiveConfig else ""
				end
			end
		end
	end

	local function listConfigs(): { string }
		local names: { string } = {}
		if not ensureConfigDir() then
			return names
		end
		local ok, files = pcall(fsListFiles, configDir)
		if ok and type(files) == "table" then
			for _, path in ipairs(files) do
				local norm = tostring(path):gsub("\\", "/")
				local base = norm:match("([^/]+)$") or norm
				if base ~= "_meta.json" and base:sub(-5) == ".json" then
					table.insert(names, base:sub(1, -6))
				end
			end
		end
		table.sort(names)
		return names
	end

	local function serializeValue(v: any): any
		local t = typeof(v)
		if t == "boolean" or t == "number" or t == "string" then
			return v
		elseif t == "Color3" then
			return { __type = "Color3", r = v.R, g = v.G, b = v.B }
		elseif t == "EnumItem" then
			return { __type = "EnumItem", enumType = tostring(v.EnumType), name = v.Name }
		elseif t == "table" then
			local out = {}
			for k, item in pairs(v) do
				local sv = serializeValue(item)
				if sv ~= nil then
					out[k] = sv
				end
			end
			return out
		end
		return nil
	end

	local function deserializeValue(v: any): any
		if type(v) == "table" then
			if v.__type == "Color3" then
				return Color3.new(tonumber(v.r) or 0, tonumber(v.g) or 0, tonumber(v.b) or 0)
			elseif v.__type == "EnumItem" then
				local enumGrp = (Enum :: any)[v.enumType]
				if enumGrp and v.name then
					local ok, item = pcall(function()
						return enumGrp[v.name]
					end)
					if ok then
						return item
					end
				end
				return nil
			end
		end
		return v
	end

	local function serializeCurrentConfig(): { [string]: any }
		local payload: { [string]: any } = {
			_theme = State.SelectedTheme,
			_toggleKey = serializeValue(State.ToggleKey),
			flags = {},
		}
		for flagName, handle in pairs(Flags) do
			if type(handle) == "table" and type(handle.Get) == "function" and type(handle.Set) == "function" then
				local ok, val = pcall(handle.Get)
				if ok then
					local sv = serializeValue(val)
					if sv ~= nil then
						payload.flags[flagName] = sv
					end
				end
			end
		end
		return payload
	end

	local function saveConfigByName(rawName: string, allowOverwrite: boolean, silent: boolean?): (boolean, string)
		if not ensureConfigDir() then
			if not silent then
				Notify("Configs Unavailable", "Your executor does not support file APIs.", "alert-triangle", 2.6)
			end
			return false, "no_fs"
		end
		local name = sanitizeConfigName(rawName)
		if #name == 0 then
			if not silent then
				Notify("Invalid Name", "Enter a valid config name first.", "alert-triangle", 2.2)
			end
			return false, "invalid_name"
		end
		local path = configPathFor(name)
		if not allowOverwrite and fsIsFile(path) then
			if not silent then
				Notify("Config Exists", '"' .. name .. '" already exists. Use Overwrite instead.', "info", 2.4)
			end
			return false, "exists"
		end
		local ok, err = pcall(function()
			fsWrite(path, HttpService:JSONEncode(serializeCurrentConfig()))
		end)
		if not ok then
			if not silent then
				Notify("Save Failed", tostring(err), "alert-triangle", 2.8)
			end
			return false, tostring(err)
		end
		configMeta.ActiveConfig = name
		saveMeta()
		if not silent then
			Notify(if allowOverwrite then "Config Overwritten" else "Config Saved", '"' .. name .. '" saved.', "check", 2.0)
		end
		return true, name
	end

	local function loadConfigByName(rawName: string, silent: boolean?): (boolean, string)
		if not ensureConfigDir() then
			return false, "no_fs"
		end
		local name = sanitizeConfigName(rawName)
		if #name == 0 then
			return false, "invalid_name"
		end
		local path = configPathFor(name)
		if not fsIsFile(path) then
			if not silent then
				Notify("Config Missing", '"' .. name .. '" was not found.', "alert-triangle", 2.2)
			end
			return false, "not_found"
		end
		local ok, raw = pcall(fsRead, path)
		if not ok or type(raw) ~= "string" then
			return false, "read_failed"
		end
		local decOk, data = pcall(function()
			return HttpService:JSONDecode(raw)
		end)
		if not decOk or type(data) ~= "table" then
			return false, "decode_failed"
		end

		isLoadingConfig = true
		if type(data._theme) == "string" and THEMES[data._theme] then
			SetTheme(data._theme, true)
		end
		if data._toggleKey ~= nil then
			local tk = deserializeValue(data._toggleKey)
			if typeof(tk) == "EnumItem" and tk.EnumType == Enum.KeyCode then
				State.ToggleKey = tk
			end
		end
		if type(data.flags) == "table" then
			for flagName, savedVal in pairs(data.flags) do
				local handle = Flags[flagName]
				if type(handle) == "table" and type(handle.Set) == "function" then
					local decodedVal = deserializeValue(savedVal)
					if decodedVal ~= nil then
						pcall(handle.Set, decodedVal)
					end
				end
			end
		end
		isLoadingConfig = false

		configMeta.ActiveConfig = name
		saveMeta()
		if not silent then
			Notify("Config Loaded", 'Loaded "' .. name .. '".', "check", 2.0)
		end
		return true, name
	end

	local function deleteConfigByName(rawName: string, silent: boolean?): (boolean, string)
		if not ensureConfigDir() or type(fsDelFile) ~= "function" then
			if not silent then
				Notify("Delete Unavailable", "Your executor does not support delfile.", "alert-triangle", 2.4)
			end
			return false, "no_delfile"
		end
		local name = sanitizeConfigName(rawName)
		if #name == 0 then
			return false, "invalid_name"
		end
		local path = configPathFor(name)
		if not fsIsFile(path) then
			return false, "not_found"
		end
		local ok, err = pcall(fsDelFile, path)
		if not ok then
			return false, tostring(err)
		end
		if configMeta.ActiveConfig == name then
			configMeta.ActiveConfig = ""
			saveMeta()
		end
		if not silent then
			Notify("Config Deleted", 'Deleted "' .. name .. '".', "trash-2", 2.0)
		end
		return true, name
	end

	notifyConfigChange = function(_flagName: string?)
		if isLoadingConfig or State.Destroyed or not configMeta.Autosave then
			return
		end
		if #configMeta.ActiveConfig == 0 then
			return
		end
		if autosaveQueued then
			return
		end
		autosaveQueued = true
		task.delay(0.25, function()
			autosaveQueued = false
			if not State.Destroyed and configMeta.Autosave and #configMeta.ActiveConfig > 0 then
				saveConfigByName(configMeta.ActiveConfig, true, true)
			end
		end)
	end

	loadMeta()

	if includeSettings then
		local SettingsTab = createRawTab("Settings", "settings", 9999)
		local page = SettingsTab.Content
		create("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, LAYOUT.CardGap),
			Parent = page,
		})

		local interfaceCard = createSectionCard(page, "Interface", "settings", 1)
		local interfaceSection = buildSectionAPI(interfaceCard, "Settings")

		interfaceSection:CreateKeybind({
			Name = "UI Toggle Keybind",
			Description = "Press this key anytime to show or hide " .. windowName,
			Default = State.ToggleKey,
			AllowMouse = false,
			Callback = function(newKey: any)
				if newKey ~= nil and newKey.EnumType == Enum.KeyCode then
					State.ToggleKey = newKey
					Notify("Toggle Key Updated", windowName .. " toggle key set to " .. formatKeyName(newKey), "keyboard", 2.2)
				end
			end,
		})

		interfaceSection:CreateDivider()

		interfaceSection:CreateButton({
			Name = "Unload / Close UI",
			Description = "Disconnects all listeners and destroys " .. windowName .. " cleanly",
			Icon = "power",
			Callback = Destroy,
		})

		local themeCard = createSectionCard(page, "Appearance", "swatch-book", 2)
		local themePresets = {
			{ Name = "Obsidian Black", Swatch = THEMES["Obsidian Black"].Canvas, Desc = "Deep matte obsidian monochrome" },
			{ Name = "Slate Gray", Swatch = THEMES["Slate Gray"].Card, Desc = "Elevated neutral slate surfaces" },
			{ Name = "Graphite", Swatch = THEMES["Graphite"].Card, Desc = "Mid-dark studio graphite tone" },
			{ Name = "Ash", Swatch = THEMES["Ash"].Card, Desc = "High-contrast smoked ash gray" },
		}

		local themeGrid = create("Frame", {
			Name = "ThemePresetGrid",
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 104),
			BackgroundTransparency = 1,
			Parent = themeCard,
		})
		create("UIGridLayout", {
			CellPadding = UDim2.fromOffset(LAYOUT.TileGap, LAYOUT.TileGap),
			CellSize = UDim2.new(0.5, -4, 0, 48),
			FillDirectionMaxCells = 2,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Parent = themeGrid,
		})

		for idx, preset in ipairs(themePresets) do
			local tBtn = create("TextButton", {
				Name = "Theme_" .. preset.Name:gsub("%s+", ""),
				LayoutOrder = idx,
				BackgroundColor3 = THEME.Tile,
				Text = "",
				AutoButtonColor = false,
				ClipsDescendants = true,
				Parent = themeGrid,
			})
			addCorner(tBtn, RADIUS.Control)
			local tStroke = addStroke(tBtn, THEME.Border, 1)
			addPadding(tBtn, 8, 10, 8, 10)

			local dot = create("Frame", {
				Name = "Swatch",
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = preset.Swatch,
				Parent = tBtn,
			})
			addCorner(dot, RADIUS.Badge)
			addStroke(dot, THEME.BorderHover, 1)

			create("TextLabel", {
				Name = "Title",
				Position = UDim2.fromOffset(26, 0),
				Size = UDim2.new(1, -46, 0, 15),
				BackgroundTransparency = 1,
				FontFace = FONTS.Medium,
				Text = preset.Name,
				TextColor3 = THEME.TextPrimary,
				TextSize = 12,
				TextXAlignment = Enum.TextXAlignment.Left,
				Parent = tBtn,
			})

			create("TextLabel", {
				Name = "Desc",
				Position = UDim2.fromOffset(26, 16),
				Size = UDim2.new(1, -46, 0, 13),
				BackgroundTransparency = 1,
				FontFace = FONTS.Regular,
				Text = preset.Desc,
				TextColor3 = THEME.TextMuted,
				TextSize = 10,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
				Parent = tBtn,
			})

			local chk = createIcon("check", 13, THEME.White, tBtn)
			chk.AnchorPoint = Vector2.new(1, 0.5)
			chk.Position = UDim2.new(1, 0, 0.5, 0)
			chk.Visible = false

			themeButtons[preset.Name] = { Button = tBtn, Stroke = tStroke, Check = chk }

			track(tBtn.MouseButton1Click:Connect(function()
				SetTheme(preset.Name)
			end))
		end

		SetTheme(State.SelectedTheme, true)

		-- Configs section in Settings tab
		local configsCard = createSectionCard(page, "Configs", "folder", 3)
		local configsSection = buildSectionAPI(configsCard, "Settings")

		local configNameInput = configsSection:CreateInput({
			Name = "Config Name",
			Placeholder = "Enter config name...",
		})

		local function getDropdownConfigList(): { string }
			local list = listConfigs()
			if #list == 0 then
				return { "None" }
			end
			return list
		end

		local initialList = getDropdownConfigList()
		local initialSel = if #configMeta.ActiveConfig > 0 then configMeta.ActiveConfig else initialList[1]
		local configDropdown = configsSection:CreateDropdown({
			Name = "Saved Configs",
			Options = initialList,
			Default = initialSel,
			Callback = function(selected: string)
				if selected and selected ~= "None" then
					configMeta.ActiveConfig = selected
					saveMeta()
				end
			end,
		})

		local function refreshConfigDropdown(preferredName: string?)
			local list = getDropdownConfigList()
			local target = preferredName or configMeta.ActiveConfig
			local found = false
			for _, n in ipairs(list) do
				if n == target then
					found = true
					break
				end
			end
			configDropdown.SetOptions(list, if found then target else list[1])
		end

		configsSection:CreateButton({
			Name = "Save",
			Description = "Creates a new config using the name above",
			Icon = "save",
			Callback = function()
				local rawName = configNameInput.Get()
				local ok, savedName = saveConfigByName(rawName, false)
				if ok then
					refreshConfigDropdown(savedName)
				end
			end,
		})

		configsSection:CreateButton({
			Name = "Load",
			Description = "Loads the selected config from the dropdown",
			Icon = "download",
			Callback = function()
				local chosen = configDropdown.Get()
				if not chosen or chosen == "None" then
					Notify("No Config Selected", "Select a saved config first.", "info", 2.0)
					return
				end
				loadConfigByName(chosen)
			end,
		})

		configsSection:CreateButton({
			Name = "Overwrite",
			Description = "Overwrites the currently selected saved config",
			Icon = "refresh-cw",
			Callback = function()
				local chosen = configDropdown.Get()
				if not chosen or chosen == "None" then
					Notify("No Config Selected", "Select a saved config to overwrite.", "info", 2.0)
					return
				end
				local ok, savedName = saveConfigByName(chosen, true)
				if ok then
					refreshConfigDropdown(savedName)
				end
			end,
		})

		configsSection:CreateDivider()

		configsSection:CreateToggle({
			Name = "Autoload",
			Description = "Autoloads the config on script execute",
			Default = configMeta.Autoload,
			Callback = function(enabled: boolean)
				configMeta.Autoload = enabled
				local chosen = configDropdown.Get()
				if enabled and chosen and chosen ~= "None" then
					configMeta.ActiveConfig = chosen
				end
				saveMeta()
			end,
		})

		configsSection:CreateToggle({
			Name = "Autosave",
			Description = "Saves the config everytime a change is made",
			Default = configMeta.Autosave,
			Callback = function(enabled: boolean)
				configMeta.Autosave = enabled
				local chosen = configDropdown.Get()
				if enabled and chosen and chosen ~= "None" then
					configMeta.ActiveConfig = chosen
				end
				saveMeta()
			end,
		})

		configsSection:CreateDivider()

		-- Confirmation dialog for deleting a config
		local deleteModalOverlay = create("Frame", {
			Name = "DeleteConfigModal",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 0.45,
			Visible = false,
			Active = true,
			ZIndex = 200,
			Parent = ScreenGui,
		})

		local deleteDialog = create("Frame", {
			Name = "Dialog",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(312, 138),
			BackgroundColor3 = THEME.Card,
			ClipsDescendants = true,
			ZIndex = 201,
			Parent = deleteModalOverlay,
		})
		addCorner(deleteDialog, RADIUS.Window)
		addStroke(deleteDialog, THEME.BorderHover, 1)
		addPadding(deleteDialog, 14, 16, 14, 16)

		create("TextLabel", {
			Name = "Header",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(1, 0, 0, 20),
			BackgroundTransparency = 1,
			FontFace = FONTS.Bold,
			Text = "Delete Config?",
			TextColor3 = THEME.TextPrimary,
			TextSize = 15,
			TextXAlignment = Enum.TextXAlignment.Left,
			ZIndex = 202,
			Parent = deleteDialog,
		})

		create("TextLabel", {
			Name = "Body",
			Position = UDim2.fromOffset(0, 26),
			Size = UDim2.new(1, 0, 0, 38),
			BackgroundTransparency = 1,
			FontFace = FONTS.Regular,
			RichText = true,
			Text = "This will permanently delete this config. <b>This cannot be undone!</b>",
			TextColor3 = THEME.TextSecondary,
			TextSize = 12,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
			ZIndex = 202,
			Parent = deleteDialog,
		})

		local modalBtnRow = create("Frame", {
			Name = "Actions",
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundTransparency = 1,
			ZIndex = 202,
			Parent = deleteDialog,
		})

		local cancelBtn = create("TextButton", {
			Name = "Cancel",
			Position = UDim2.fromOffset(0, 0),
			Size = UDim2.new(0.5, -4, 1, 0),
			BackgroundColor3 = THEME.Tile,
			FontFace = FONTS.Medium,
			Text = "Cancel",
			TextColor3 = THEME.TextPrimary,
			TextSize = 12,
			AutoButtonColor = false,
			ZIndex = 203,
			Parent = modalBtnRow,
		})
		addCorner(cancelBtn, RADIUS.Control)
		local cancelStroke = addStroke(cancelBtn, THEME.Border, 1)
		bindHoverSurface(cancelBtn, cancelBtn, cancelStroke, THEME.Tile, THEME.Hover)

		local confirmDeleteBtn = create("TextButton", {
			Name = "Delete",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.fromScale(1, 0),
			Size = UDim2.new(0.5, -4, 1, 0),
			BackgroundColor3 = Color3.fromRGB(185, 28, 28),
			FontFace = FONTS.SemiBold,
			Text = "Delete",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 12,
			AutoButtonColor = false,
			ZIndex = 203,
			Parent = modalBtnRow,
		})
		addCorner(confirmDeleteBtn, RADIUS.Control)
		addStroke(confirmDeleteBtn, Color3.fromRGB(239, 68, 68), 1)

		local pendingDeleteName = ""
		track(cancelBtn.MouseButton1Click:Connect(function()
			pendingDeleteName = ""
			deleteModalOverlay.Visible = false
		end))

		track(confirmDeleteBtn.MouseButton1Click:Connect(function()
			local target = pendingDeleteName
			pendingDeleteName = ""
			deleteModalOverlay.Visible = false
			if #target > 0 then
				local ok = deleteConfigByName(target)
				if ok then
					refreshConfigDropdown()
				end
			end
		end))

		local deleteBtnHandle = configsSection:CreateButton({
			Name = "Delete Config",
			Icon = "trash-2",
			Callback = function()
				local chosen = configDropdown.Get()
				if not chosen or chosen == "None" then
					Notify("No Config Selected", "Select a saved config to delete.", "info", 2.0)
					return
				end
				pendingDeleteName = chosen
				deleteModalOverlay.Visible = true
			end,
		})

		-- Style Delete Config text and icon in red (and exclude from monochrome theme reskin)
		if deleteBtnHandle and deleteBtnHandle.Root then
			local redDanger = Color3.fromRGB(239, 68, 68)
			local lockedInsts: { [Instance]: boolean } = {}
			local dTitle = deleteBtnHandle.Root:FindFirstChild("Title")
			if dTitle and dTitle:IsA("TextLabel") then
				dTitle.TextColor3 = redDanger
				lockedInsts[dTitle] = true
			end
			for _, ch in ipairs(deleteBtnHandle.Root:GetChildren()) do
				if ch:IsA("ImageLabel") then
					ch.ImageColor3 = redDanger
					lockedInsts[ch] = true
				end
			end
			for i = #ThemeBindings, 1, -1 do
				if lockedInsts[ThemeBindings[i].Inst] then
					table.remove(ThemeBindings, i)
				end
			end
		end
	end

	-- Deferred Autoload: runs after the caller finishes creating tabs and controls
	if configMeta.Autoload and #configMeta.ActiveConfig > 0 then
		task.defer(function()
			task.wait(0.05)
			if not State.Destroyed and configMeta.Autoload and #configMeta.ActiveConfig > 0 then
				loadConfigByName(configMeta.ActiveConfig, true)
			end
		end)
	end

	track(UserInputService.InputBegan:Connect(function(input: InputObject, gameProcessed: boolean)
		if State.Destroyed or State.CapturingKeybind then
			return
		end
		-- Ignore the keypress that just completed a keybind rebind on the same frame
		if (os.clock() - State.LastCaptureEndedAt) < 0.12 then
			return
		end
		if gameProcessed then
			return
		end
		if UserInputService:GetFocusedTextBox() ~= nil then
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == State.ToggleKey then
			SetVisible(not State.Visible)
		end
	end))

	track(RunService.RenderStepped:Connect(function(dt: number)
		if State.Destroyed or not State.Visible or State.Minimized then
			return
		end
		local now = os.clock()
		local clampedDt = math.min(dt, 0.1)
		for _, entry in ipairs(ParticleSliders) do
			if entry.TabName == State.ActiveTab then
				for _, p in ipairs(entry.Particles) do
					p.X = (p.X + p.Speed * clampedDt) % 1
					local driftY = math.clamp(p.BaseY + math.sin(now * 2.1 + p.Phase) * 0.14, 0.12, 0.88)
					p.Dot.Position = UDim2.fromScale(p.X, driftY)
					p.Dot.BackgroundTransparency = 0.25 + ((math.sin(now * 3.0 + p.Phase) + 1) * 0.25)
				end
			end
		end
	end))

	SetSidebarExpanded(false)
	task.spawn(updateAvatarThumbnails)

	local Window = {
		ScreenGui = ScreenGui,
		MainFrame = MainFrame,
		Flags = Flags,
		State = State,
	}

	function Window:CreateTab(tabCfg: string | { Name: string, Icon: string?, Columns: number? })
		local tOpts = if type(tabCfg) == "string" then { Name = tabCfg } else (tabCfg or {})
		local tName = tOpts.Name or ("Tab " .. tostring(TabOrderCounter))
		local tIcon = tOpts.Icon or "layout-grid"
		local numCols = if tOpts.Columns == 1 then 1 else 2

		TabOrderCounter += 1
		local rawTab = createRawTab(tName, tIcon, TabOrderCounter)
		local colFrames: { Frame } = {}

		if numCols == 1 then
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, LAYOUT.CardGap),
				Parent = rawTab.Content,
			})
			colFrames[1] = rawTab.Content
		else
			local cols = create("Frame", {
				Name = "Columns",
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Parent = rawTab.Content,
			})
			create("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				VerticalAlignment = Enum.VerticalAlignment.Top,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, LAYOUT.CardGap),
				Parent = cols,
			})

			for c = 1, 2 do
				local col = create("Frame", {
					Name = if c == 1 then "LeftColumn" else "RightColumn",
					LayoutOrder = c,
					Size = UDim2.new(0.5, -6, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Parent = cols,
				})
				create("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, LAYOUT.CardGap),
					Parent = col,
				})
				colFrames[c] = col
			end
		end

		local sectionCounter = 0
		local Tab = {
			Name = tName,
			Page = rawTab.Page,
			Content = rawTab.Content,
		}

		function Tab:CreateSection(secCfg: string | { Name: string, Icon: string?, Column: number? })
			local sOpts = if type(secCfg) == "string" then { Name = secCfg } else (secCfg or {})
			sectionCounter += 1
			local colIndex = if numCols == 1
				then 1
				else (if sOpts.Column == 1 or sOpts.Column == 2 then sOpts.Column else ((sectionCounter - 1) % 2) + 1)
			local card = createSectionCard(
				colFrames[colIndex],
				sOpts.Name or "Section",
				sOpts.Icon or "box",
				sectionCounter
			)
			return buildSectionAPI(card, tName)
		end

		return Tab
	end

	function Window:SelectTab(tabName: string)
		SelectTab(tabName)
	end

	function Window:SetTheme(themeName: string, silent: boolean?)
		SetTheme(themeName, silent)
	end

	function Window:SetVisible(visible: boolean, silent: boolean?)
		SetVisible(visible, silent)
	end

	function Window:SetSidebarExpanded(expanded: boolean)
		SetSidebarExpanded(expanded)
	end

	function Window:SetMinimized(minimized: boolean)
		SetMinimized(minimized)
	end

	function Window:SetCompact(compact: boolean)
		SetCompact(compact)
	end

	function Window:Notify(arg1: any, arg2: any?, arg3: any?, arg4: any?)
		Notify(arg1, arg2, arg3, arg4)
	end

	function Window:Destroy()
		Destroy()
	end

	function Window:SaveConfig(name: string, overwrite: boolean?)
		return saveConfigByName(name, overwrite == true)
	end

	function Window:LoadConfig(name: string)
		return loadConfigByName(name)
	end

	function Window:DeleteConfig(name: string)
		return deleteConfigByName(name)
	end

	function Window:ListConfigs(): { string }
		return listConfigs()
	end

	return Window
end

return Basalt
