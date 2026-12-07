--!nonstrict
-- Phone ("More"): the screens that are not needed every minute, as apps. Opens with the P key
-- (the same apps are buttons in Settings, for touch screens) and closes when an app is opened.
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Locale = require(Shared.Locale)
local Format = require(Shared.Util.Format)
local Kit = require(script.Parent.Parent.Kit)
local Core = require(script.Parent.Parent.Parent.Core)

local T = Kit.Theme
local t = Locale.t
local player = Players.LocalPlayer

-- the apps take the colours of the HUD buttons that open the same windows
local APPS = {
	{ id = "Menu", icon = "🍜", key = "ui.recipes", color = "orange" },
	{ id = "Goals", icon = "🎯", key = "ui.goals", color = "green" },
	{ id = "Gifts", icon = "🎁", key = "ui.gifts", color = "pink" },
	{ id = "Invite", icon = "👋", key = "ui.invite", color = "blue" },
	{ id = "Premium", icon = "💎", key = "ui.premium", color = "purple" },
	{ id = "Codes", icon = "🎟️", key = "ui.codes", color = "gold" },
	{ id = "Help", icon = "❓", key = "ui.howto", color = "blue" },
	{ id = "Sign", icon = "🏮", key = "ui.sign", color = "red" },
	{ id = "Settings", icon = "⚙️", key = "ui.settings", color = "navy" },
	{ id = "Dev", icon = "🛠️", key = "ui.dev", color = "navy", dev = true },
}

local Phone = {}
local frame, grid, clock

local function launch(app)
	if Core.C.Audio then
		Core.C.Audio.play("ui")
	end
	Core.C.UI.close("Phone")
	if app.id == "Help" then
		if Core.C.Tutorial and Core.C.Tutorial.restart then
			Core.C.Tutorial.restart()
		end
		return
	end
	Core.C.UI.open(app.id)
end

function Phone.create(root)
	frame = Kit.new("Frame", {
		Name = "Phone", AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -92), Size = UDim2.fromOffset(300, 400),
		BackgroundColor3 = T.navy, Visible = false, ZIndex = 9, Parent = root,
	}, { Kit.corner(30), Kit.stroke(T.white, 3, 0.3) })
	-- screen
	local screen = Kit.new("Frame", { Position = UDim2.fromOffset(10, 12), Size = UDim2.new(1, -20, 1, -34), BackgroundColor3 = T.white, Parent = frame }, { Kit.corner(22) })
	Kit.new("UIGradient", { Color = ColorSequence.new(Kit.tint("pink", 0.9), Kit.tint("blue", 0.9)), Rotation = 90, Parent = screen })
	-- status bar with the time and a little notch
	clock = Kit.label("", { Parent = screen, Position = UDim2.fromOffset(16, 6), Size = UDim2.fromOffset(80, 18), TextSize = 13, FontFace = T.bold })
	Kit.label("📶 🔋", { Parent = screen, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 6), Size = UDim2.fromOffset(60, 18), TextSize = 12, TextXAlignment = Enum.TextXAlignment.Right })
	Kit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.fromOffset(70, 14), BackgroundColor3 = T.navy, Parent = screen }, { Kit.corner(7) })
	Kit.title("🌸 Sakura", { Parent = screen, Position = UDim2.fromOffset(16, 30), Size = UDim2.new(1, -32, 0, 28), TextSize = 22 })
	grid = Kit.new("Frame", { Position = UDim2.fromOffset(10, 66), Size = UDim2.new(1, -20, 1, -76), BackgroundTransparency = 1, Parent = screen }, { Kit.grid(82, 92, 4) })
	-- home bar
	Kit.new("Frame", { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -8), Size = UDim2.fromOffset(90, 5), BackgroundColor3 = T.white, BackgroundTransparency = 0.4, Parent = frame }, { Kit.corner(3) })
end

function Phone.refresh()
	if not grid then
		return
	end
	Kit.clear(grid)
	clock.Text = Format.clock(game:GetService("Lighting").ClockTime)
	local order = 0
	for _, app in ipairs(APPS) do
		local visible = not app.dev or player:GetAttribute("Dev") == true
		if visible then
			order += 1
			local cell = Kit.new("TextButton", { Text = "", BackgroundTransparency = 1, LayoutOrder = order, Parent = grid })
			local icon = Kit.new("Frame", { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(58, 58), BackgroundColor3 = Kit.accent(app.color), Parent = cell }, { Kit.corner(16), Kit.stroke(T.navy, 2.5), Kit.sheen(0.75) })
			Kit.label(app.icon, { Parent = icon, Size = UDim2.new(1, -12, 1, -12), Position = UDim2.fromOffset(6, 6), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
			local name = Kit.label(t(app.key), { Parent = cell, Position = UDim2.fromOffset(0, 65), Size = UDim2.new(1, 0, 0, 20), TextScaled = true, FontFace = T.title, TextColor3 = T.navy, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
			Kit.new("UITextSizeConstraint", { MaxTextSize = 14, MinTextSize = 9, Parent = name })
			Kit.press(cell)
			cell.MouseButton1Click:Connect(function()
				launch(app)
			end)
		end
	end
end

function Phone.visible()
	return frame ~= nil and frame.Visible
end

function Phone.open()
	Phone.refresh()
	frame.Visible = true
	-- slides up above the dock; on a phone screen there is no room above it, so it stands on the
	-- left half of the screen, clear of the dock
	local goal
	if Kit.profile == "phone" then
		frame.AnchorPoint = Vector2.new(0.5, 0.5)
		frame.Size = UDim2.fromOffset(300, 380)
		goal = UDim2.new(0.25, 0, 0.5, 0)
		frame.Position = UDim2.new(0.25, 0, 1.2, 0)
	else
		local x = Kit.profile == "desktop" and 0.5 or 0.55
		frame.AnchorPoint = Vector2.new(0.5, 1)
		frame.Size = UDim2.fromOffset(300, 400)
		goal = UDim2.new(x, 0, 1, -92)
		frame.Position = UDim2.new(x, 0, 1, 40)
	end
	TweenService:Create(frame, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = goal }):Play()
end

function Phone.close()
	if frame then
		frame.Visible = false
	end
end

return Phone
