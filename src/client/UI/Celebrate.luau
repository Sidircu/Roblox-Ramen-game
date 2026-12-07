--!nonstrict
-- Big moments on screen. Level up: the edges of the screen glow gold, golden rays turn behind a
-- purple star with the new level, "LEVEL UP!" pops in, what the new level unlocks is listed
-- (recipes, staff), confetti rains from the top and the fanfare plays; a green button (or a few
-- seconds) closes it. Shown only to the player who levelled up (Controllers/Effects).
local TweenService = game:GetService("TweenService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Locale = require(Shared.Locale)
local Licenses = require(Shared.Config.Licenses)
local StaffCfg = require(Shared.Config.Staff)
local UiTheme = require(Shared.Config.UiTheme)
local Kit = require(script.Parent.Kit)
local Core = require(script.Parent.Parent.Core)

local Celebrate = {}
local T = Kit.Theme
local t = Locale.t
local current = nil

local CONFETTI = { "green", "gold", "orange", "blue", "pink", "purple", "red" }

-- what a level unlocks: new recipe licences and new staff
function Celebrate.unlocksAt(level)
	local lines = {}
	for _, lic in ipairs(Licenses.list) do
		if lic.level == level and lic.cost and lic.cost > 0 then
			local names = {}
			for _, r in ipairs(lic.recipes or {}) do
				table.insert(names, t("rec." .. r))
			end
			table.insert(lines, "🍜 " .. t("ui.unlock_recipes", { names = table.concat(names, ", ") }))
		end
	end
	for _, s in ipairs(StaffCfg.list) do
		if s.lv == level then
			table.insert(lines, (s.icon or "👥") .. " " .. t("ui.unlock_staff", { name = "staff." .. s.id }))
		end
	end
	return lines
end

-- paper confetti falling over the whole screen
function Celebrate.confetti(root, n)
	local size = root.AbsoluteSize
	local scale = root:FindFirstChildOfClass("UIScale")
	local k = scale and scale.Scale or 1
	local w, h = size.X / k, size.Y / k
	for i = 1, n or 60 do
		task.delay(math.random() * 0.6, function()
			local piece = Kit.new("Frame", {
				Name = "Confetti", AnchorPoint = Vector2.new(0.5, 0.5), BorderSizePixel = 0, ZIndex = 61,
				BackgroundColor3 = Kit.accent(CONFETTI[(i - 1) % #CONFETTI + 1]),
				Size = UDim2.fromOffset(math.random(8, 14), math.random(14, 22)),
				Position = UDim2.fromOffset(math.random() * w, -30),
				Rotation = math.random(0, 360), Parent = root,
			}, { Kit.corner(3) })
			local dur = 1.6 + math.random() * 1.4
			local tw = TweenService:Create(piece, TweenInfo.new(dur, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
				Position = UDim2.fromOffset(piece.Position.X.Offset + math.random(-120, 120), h + 40),
				Rotation = piece.Rotation + math.random(-540, 540),
			})
			tw:Play()
			tw.Completed:Connect(function()
				piece:Destroy()
			end)
		end)
	end
end

local function edgeGlow(parent)
	local glow = Kit.new("Frame", { Name = "Glow", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 58, Parent = parent })
	for _, rot in ipairs({ 0, 90 }) do
		local f = Kit.new("Frame", { BackgroundColor3 = Kit.accent("gold"), BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 58, Parent = glow })
		Kit.new("UIGradient", {
			Rotation = rot,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.42), NumberSequenceKeypoint.new(0.14, 1),
				NumberSequenceKeypoint.new(0.86, 1), NumberSequenceKeypoint.new(1, 0.42),
			}),
			Parent = f,
		})
	end
	return glow
end

local function rays(parent, size)
	local holder = Kit.new("Frame", { Name = "Rays", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(size, size), BackgroundTransparency = 1, ZIndex = 59, Parent = parent })
	for i = 0, 11 do
		local ray = Kit.new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(46, size),
			Rotation = i * 15, BackgroundColor3 = Kit.accent("gold"), BorderSizePixel = 0, ZIndex = 59, Parent = holder,
		})
		Kit.new("UIGradient", {
			Rotation = 90,
			Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.3, 0.55),
				NumberSequenceKeypoint.new(0.5, 1), NumberSequenceKeypoint.new(0.7, 0.55), NumberSequenceKeypoint.new(1, 1),
			}),
			Parent = ray,
		})
	end
	return holder
end

function Celebrate.close()
	local c = current
	current = nil
	if not c then
		return
	end
	c.alive = false
	TweenService:Create(c.frame, TweenInfo.new(0.25), { GroupTransparency = 1 }):Play()
	task.delay(0.3, function()
		c.frame:Destroy()
	end)
end

function Celebrate.levelUp(level)
	local UI = Core.C.UI
	local root = UI and UI.root()
	if not root then
		return
	end
	Celebrate.close()
	local phone = Kit.profile == "phone"
	-- a CanvasGroup fades everything together
	local frame = Kit.new("CanvasGroup", { Name = "LevelUp", BackgroundColor3 = T.navy, BackgroundTransparency = 0.55, Size = UDim2.fromScale(1, 1), ZIndex = 57, GroupTransparency = 1, Parent = root })
	local c = { frame = frame, alive = true }
	current = c
	edgeGlow(frame)
	local raySize = phone and 420 or 620
	local spin = rays(frame, raySize)
	task.spawn(function()
		while c.alive and spin.Parent do
			spin.Rotation = (spin.Rotation + 0.35) % 360
			task.wait()
		end
	end)
	local badge = Kit.new("Frame", { Name = "Badge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, phone and 0.33 or 0.44), Size = UDim2.fromOffset(phone and 96 or 150, phone and 96 or 150), BackgroundColor3 = T.purple, ZIndex = 60, Parent = frame }, {
		Kit.corner(phone and 48 or 75), Kit.stroke(T.white, 5), Kit.sheen(0.75),
	})
	local num = Kit.label(tostring(level), { Name = "Level", Parent = badge, Size = UDim2.fromScale(1, 1), TextScaled = true, FontFace = T.title, TextColor3 = T.white, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 61 })
	Kit.new("UIPadding", { PaddingTop = UDim.new(0.16, 0), PaddingBottom = UDim.new(0.16, 0), Parent = num })
	Kit.outline(num, 4)
	local title = Kit.label(t("ui.level_up"), { Name = "Title", Parent = frame, AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, phone and 0.33 or 0.44, -(phone and 54 or 82)), Size = UDim2.fromOffset(phone and 520 or 760, phone and 48 or 78), TextScaled = true, FontFace = T.title, TextColor3 = Kit.accent("gold"), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 61 })
	Kit.outline(title, phone and 4 or 5)
	-- what is new
	local lines = Celebrate.unlocksAt(level)
	local list = Kit.new("Frame", { Name = "Unlocks", AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, phone and 0.33 or 0.44, phone and 58 or 90), Size = UDim2.fromOffset(phone and 520 or 640, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 61, Parent = frame }, {
		Kit.list(Enum.FillDirection.Vertical, phone and 5 or 6, Enum.HorizontalAlignment.Center),
	})
	for i, text in ipairs(lines) do
		local pill = Kit.new("Frame", { BackgroundColor3 = T.white, Size = UDim2.fromOffset(phone and 500 or 600, phone and 30 or 40), LayoutOrder = i, ZIndex = 61, Parent = list }, { Kit.corner(phone and 15 or 20), Kit.stroke(T.navy, 3) })
		local l = Kit.label(text, { Parent = pill, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -24, 1, 0), TextScaled = true, FontFace = T.title, TextColor3 = T.navy, TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 62 })
		Kit.new("UITextSizeConstraint", { MaxTextSize = phone and 18 or 22, MinTextSize = 10, Parent = l })
	end
	local ok = Kit.button("🎉 " .. t("ui.level_great"), { parent = list, size = UDim2.fromOffset(phone and 210 or 260, phone and 42 or 54), style = "buy", textSize = phone and 19 or 24, order = 99, onClick = Celebrate.close })
	ok.ZIndex = 62
	for _, d in ipairs(ok:GetDescendants()) do
		if d:IsA("GuiObject") then
			d.ZIndex = 63
		end
	end
	-- in it comes
	TweenService:Create(frame, TweenInfo.new(0.25), { GroupTransparency = 0 }):Play()
	Kit.popIn(badge, 0.3)
	task.delay(0.12, function()
		if title.Parent then
			Kit.popIn(title, 0.5)
		end
	end)
	Celebrate.confetti(root, phone and 50 or 80)
	local Audio = Core.C.Audio
	if Audio then
		Audio.play("level")
		task.delay(0.35, function()
			Audio.play("sparkle")
		end)
		task.delay(0.7, function()
			Audio.play("gift")
		end)
	end
	task.delay(UiTheme.LevelUpSeconds or 5, function()
		if current == c then
			Celebrate.close()
		end
	end)
end

function Celebrate.visible()
	return current ~= nil
end

return Celebrate
