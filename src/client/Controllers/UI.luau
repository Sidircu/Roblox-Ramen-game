--!nonstrict
-- Screen manager, toasts and shared UI helpers.
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local NetDef = require(Shared.Net)
local Locale = require(Shared.Locale)
local Signal = require(Shared.Util.Signal)
local Kit = require(script.Parent.Parent.UI.Kit)
local Core = require(script.Parent.Parent.Core)

local UI = {}
UI.screens = {}
UI.current = nil
UI.profile = "desktop" -- "phone" | "tablet" | "desktop"
UI.scale = 1
UI.ProfileChanged = Signal.new() -- (profile)
local T = Kit.Theme
local toastHolder

-- Screens are designed in "units": the UIScale turns them into points. Each kind of screen has a
-- design size (what fits at scale 1) and limits, so text stays readable on a phone (never below
-- 0.68: 16-unit text is still 11 points) and does not get huge on a big monitor.
local DESIGN = {
	phone = { w = 960, h = 400, min = 0.68, max = 1.0 },
	tablet = { w = 1180, h = 760, min = 0.8, max = 1.15 },
	desktop = { w = 1400, h = 800, min = 0.72, max = 1.3 },
}

function UI.root()
	return UI.gui
end

function UI.isTouch()
	return UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
end

-- what the player is playing with right now: "touch", "pad" (a gamepad) or "pc" (keyboard and
-- mouse); the last input decides, so a laptop with a touch screen follows what you last used
function UI.inputMode()
	local last = UserInputService:GetLastInputType()
	if last == Enum.UserInputType.Touch then
		return "touch"
	end
	if last and string.sub(last.Name, 1, 7) == "Gamepad" then
		return "pad"
	end
	if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
		return "touch"
	end
	return "pc"
end

-- the area the HUD can use (under the Roblox top bar) and the kind of screen it is
local function measure()
	local size = UI.gui and UI.gui.AbsoluteSize or Vector2.zero
	if size.X < 10 or size.Y < 10 then
		local cam = workspace.CurrentCamera
		size = cam and cam.ViewportSize or Vector2.new(1280, 720)
	end
	local short = math.min(size.X, size.Y)
	local profile = short < 520 and "phone" or (UI.isTouch() and "tablet" or "desktop")
	local d = DESIGN[profile]
	return profile, math.clamp(math.min(size.X / d.w, size.Y / d.h), d.min, d.max)
end

function UI.rescale()
	if not UI.uiScale then
		return
	end
	local profile, scale = measure()
	UI.uiScale.Scale = scale
	UI.scale = scale
	local changed = profile ~= UI.profile
	UI.profile = profile
	Kit.profile = profile
	Kit.fitWindows()
	if changed then
		UI.ProfileChanged:Fire(profile)
	end
end

-- Roblox's thumbstick and jump button sit above our screens on touch devices: while a window or
-- the build catalog is open they are hidden, so a tap always reaches the window (reasons are
-- counted: the controls come back when the last one goes)
local touchBlocks = {}
function UI.blockTouch(reason, on)
	touchBlocks[reason] = on and true or nil
	local GuiService = game:GetService("GuiService")
	pcall(function()
		GuiService.TouchControlsEnabled = next(touchBlocks) == nil
	end)
end

function UI.register(name, screen)
	UI.screens[name] = screen
	if screen.create then
		local ok, err = pcall(screen.create, UI.gui)
		if not ok then
			warn("[UI] create " .. name .. " failed: " .. tostring(err))
		end
	end
end

function UI.open(name, arg)
	local s = UI.screens[name]
	if not s then
		return
	end
	if s.modal ~= false and UI.current and UI.current ~= name then
		UI.close(UI.current)
	end
	if s.modal ~= false then
		UI.current = name
		UI.blockTouch("window", true)
		if Core.C.Audio then
			Core.C.Audio.play("open")
		end
	end
	local ok, err = pcall(s.open, arg)
	if not ok then
		warn("[UI] open " .. name .. ": " .. tostring(err))
	end
end

function UI.close(name)
	name = name or UI.current
	local s = name and UI.screens[name]
	if s and s.close then
		pcall(s.close)
	end
	if UI.current == name then
		UI.current = nil
		UI.blockTouch("window", false)
	end
end

function UI.toggle(name, arg)
	if UI.current == name then
		UI.close(name)
	else
		UI.open(name, arg)
	end
end

function UI.refreshAll()
	for name, s in pairs(UI.screens) do
		if s.refresh and (s.visible == nil or s.visible()) then
			local ok, err = pcall(s.refresh)
			if not ok then
				warn("[UI] refresh " .. name .. ": " .. tostring(err))
			end
		end
	end
end

local KIND_COLOR = { info = "blue", success = "green", error = "red", warning = "gold", level = "purple" }

-- messages and pop-ups sit under the clock pill (the HUD keeps the money and the clock above
-- them); smaller on a phone, so the game stays in view (the words still read well: 15 / 16 points)
local function placeHolder()
	local phone = Kit.profile == "phone"
	toastHolder.Size = UDim2.fromOffset(phone and 340 or 460, 300)
	toastHolder.Position = UDim2.new(0.5, 0, 0, phone and 96 or 116)
	return phone
end

function UI.toast(text, kind)
	if not toastHolder then
		return
	end
	local phone = placeHolder()
	local accent = KIND_COLOR[kind] or "blue"
	local f = Kit.panel({ Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundColor3 = Kit.tint(accent, 0.86), Parent = toastHolder })
	local stroke = f:FindFirstChildOfClass("UIStroke")
	stroke.Color = T.navy
	stroke.Thickness = phone and 2.5 or 3
	f:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, phone and 12 or 14)
	-- a coloured strip on the left says what kind of message it is
	Kit.new("Frame", { Name = "Strip", BackgroundColor3 = Kit.accent(accent), Position = UDim2.fromOffset(phone and -6 or -8, 0), Size = UDim2.new(0, 6, 1, 0), BorderSizePixel = 0, Parent = f }, { Kit.corner(3) })
	Kit.padding(phone and 12 or 14, phone and 6 or 8).Parent = f
	Kit.label(text, { Parent = f, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, TextSize = phone and 16 or 19, FontFace = T.title, TextColor3 = kind == "error" and T.redDark or T.navy, TextXAlignment = Enum.TextXAlignment.Center })
	Kit.popIn(f, 0.7)
	task.delay(kind == "level" and 5 or 3.2, function()
		if f.Parent then
			TweenService:Create(f, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			for _, d in ipairs(f:GetDescendants()) do
				if d:IsA("TextLabel") then
					TweenService:Create(d, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
				elseif d:IsA("UIStroke") then
					TweenService:Create(d, TweenInfo.new(0.3), { Transparency = 1 }):Play()
				elseif d:IsA("Frame") then
					TweenService:Create(d, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
				end
			end
			task.wait(0.35)
			f:Destroy()
		end
	end)
	local items = {}
	for _, c in ipairs(toastHolder:GetChildren()) do
		if c:IsA("Frame") then
			table.insert(items, c)
		end
	end
	if #items > 5 then
		items[1]:Destroy()
	end
end

-- A bigger message with an icon and a sound (deliveries...): a card in the same place as the
-- messages, with a title and a line under it; stays `seconds` (default 4.5)
function UI.popup(icon, title, sub, opts)
	if not toastHolder then
		return
	end
	opts = opts or {}
	local phone = placeHolder()
	-- (phone: 54 tall, a 40-point icon, 16 / 14 point words)
	local h, tileSize = phone and 56 or 76, phone and 42 or 58
	local pad = (h - tileSize) / 2
	local textX = pad + tileSize + (phone and 8 or 11)
	local accent = opts.color or T.gold
	local f = Kit.panel({ Name = "Popup", Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = T.white, Parent = toastHolder })
	local stroke = f:FindFirstChildOfClass("UIStroke")
	if stroke then
		stroke.Color = T.navy
		stroke.Thickness = phone and 2.5 or 3
	end
	f:FindFirstChildOfClass("UICorner").CornerRadius = UDim.new(0, phone and 14 or 16)
	Kit.sheen(0.9).Parent = f
	local tile = Kit.new("Frame", { Position = UDim2.fromOffset(pad, pad), Size = UDim2.fromOffset(tileSize, tileSize), BackgroundColor3 = Kit.accent(accent), Parent = f }, { Kit.corner(tileSize / 2), Kit.stroke(T.navy, phone and 2 or 2.5), Kit.sheen(0.8) })
	Kit.label(icon, { Parent = tile, Position = UDim2.fromOffset(tileSize / 7, tileSize / 7), Size = UDim2.new(1, -tileSize * 2 / 7, 1, -tileSize * 2 / 7), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	Kit.label(title, { Name = "Title", Parent = f, Position = UDim2.fromOffset(textX, phone and 5 or 8), Size = UDim2.new(1, -textX - 8, 0, phone and 24 or 30), TextSize = phone and 17 or 22, FontFace = T.title, TextColor3 = T.navy, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	Kit.label(sub or "", { Name = "Sub", Parent = f, Position = UDim2.fromOffset(textX, phone and 29 or 38), Size = UDim2.new(1, -textX - 8, 0, phone and 20 or 28), TextSize = phone and 14 or 16, FontFace = T.bold, TextColor3 = T.muted, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd })
	Kit.popIn(f, 0.6)
	if opts.sound and Core.C.Audio then
		Core.C.Audio.play(opts.sound)
	end
	task.delay(opts.seconds or 4.5, function()
		if f.Parent then
			TweenService:Create(f, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			for _, d in ipairs(f:GetDescendants()) do
				if d:IsA("TextLabel") then
					TweenService:Create(d, TweenInfo.new(0.3), { TextTransparency = 1 }):Play()
				elseif d:IsA("UIStroke") then
					TweenService:Create(d, TweenInfo.new(0.3), { Transparency = 1 }):Play()
				elseif d:IsA("Frame") then
					TweenService:Create(d, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
				end
			end
			task.wait(0.35)
			f:Destroy()
		end
	end)
	return f
end

function UI.Init()
	local pg = Players.LocalPlayer:WaitForChild("PlayerGui")
	UI.gui = Kit.new("ScreenGui", { Name = "RamenUI", ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = pg })
	UI.uiScale = Kit.new("UIScale", { Parent = UI.gui })
	UI.rescale()
	UI.gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(UI.rescale)
	if workspace.CurrentCamera then
		workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UI.rescale)
	end
	-- messages appear under the objective, in the middle of the screen
	toastHolder = Kit.new("Frame", { Name = "Toasts", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 92), Size = UDim2.fromOffset(460, 300), ZIndex = 20, Parent = UI.gui }, { Kit.list(Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center) })
	local screens = script.Parent.Parent.UI.Screens
	for _, m in ipairs(screens:GetChildren()) do
		if m:IsA("ModuleScript") then
			local ok, s = pcall(require, m)
			if ok then
				Core.Screens[m.Name] = s
			else
				warn("[UI] screen " .. m.Name .. ": " .. tostring(s))
			end
		end
	end
	for name, s in pairs(Core.Screens) do
		UI.register(name, s)
	end
	NetDef.event("Notify").OnClientEvent:Connect(function(key, params, kind)
		-- a new level has its own big screen (UI/Celebrate), no message needed
		if key == "msg.level_up" then
			return
		end
		UI.toast(Locale.t(key, params), kind)
		if kind == "error" and Core.C.Audio then
			Core.C.Audio.play("error")
		end
	end)
	Locale.Changed:Connect(UI.refreshAll)
	UserInputService.InputBegan:Connect(function(input, processed)
		if processed then
			return
		end
		if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.ButtonB then
			if UI.current then
				UI.close(UI.current)
			end
		end
	end)
end

local function vipChat()
	local TextChatService = game:GetService("TextChatService")
	pcall(function()
		TextChatService.OnIncomingMessage = function(message)
			local props = Instance.new("TextChatMessageProperties")
			local source = message.TextSource
			local p = source and Players:GetPlayerByUserId(source.UserId)
			if p and p:GetAttribute("VIP") then
				props.PrefixText = "<font color=\"#D4A23C\">[VIP]</font> " .. message.PrefixText
			end
			return props
		end
	end)
end

function UI.Start()
	vipChat()
	local Data = Core.C.Data
	Data.Changed:Connect(function()
		UI.refreshAll()
	end)
	Data.SessionChanged:Connect(UI.refreshAll)
	Data.DayChanged:Connect(function(state)
		local hud = UI.screens.HUD
		if hud and hud.day then
			hud.day(state)
		end
	end)
	UI.refreshAll()
end

return UI
