--!nonstrict
-- Tiny declarative UI toolkit and the visual theme (Config/UiTheme): bright cartoon colours with
-- thick navy outlines, round Fredoka One letters, white words outlined in navy on every colour.
-- Windows have a coloured header (one colour per kind of window), a red round ✕ in the top-right
-- corner and spring open; buttons grow under the mouse and bounce when pressed.
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local Color = require(Shared.Util.Color)
local Locale = require(Shared.Locale)
local UiTheme = require(Shared.Config.UiTheme)

local Kit = {}
local C = UiTheme.Colors

local function hex(name)
	return Color.hex(C[name])
end

Kit.Theme = {
	-- the palette
	green = hex("green"),
	gold = hex("gold"),
	orange = hex("orange"),
	blue = hex("blue"),
	pink = hex("pink"),
	purple = hex("purple"),
	red = hex("red"),
	redDark = hex("redDark"),
	navy = hex("navy"),
	white = hex("white"),
	-- surfaces and words (the older names stay, so every screen takes the new look)
	paper = hex("panel"),
	card = hex("card"),
	paperDark = hex("soft"),
	wood = hex("navy"),
	woodLight = hex("navySoft"),
	ink = hex("navy"),
	muted = hex("muted"),
	locked = hex("locked"),
	shadow = Color3.new(0, 0, 0),
	title = Font.new("rbxasset://fonts/families/FredokaOne.json"),
	body = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Medium),
	bold = Font.new("rbxasset://fonts/families/BuilderSans.json", Enum.FontWeight.Bold),
}
local T = Kit.Theme
local CORNER = UiTheme.Corner
local STROKE = UiTheme.Stroke

-- "phone" | "tablet" | "desktop": set by Controllers/UI from the screen size (see UI.rescale)
Kit.profile = "desktop"

function Kit.T(key, params)
	return Locale.t(key, params)
end

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local function tween(o, t, goal, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), goal)
	tw:Play()
	return tw
end
Kit.tween = tween

-- a palette colour by name ("green", "gold", "orange", "blue", "pink", "purple", "red", "navy")
function Kit.accent(name)
	if typeof(name) == "Color3" then
		return name
	end
	return T[name or "gold"] or T.gold
end

-- the pale wash of a colour, for the body of its windows
function Kit.tint(name, amount)
	return Kit.accent(name):Lerp(T.white, amount or UiTheme.Tint)
end

------------------------------------------------------------------ one scale per object
-- Roblox honours one UIScale per object, so the press, pop, bump and hop effects are factors of
-- a single UIScale ("KitScale") and can run at the same time.
local scalers = setmetatable({}, { __mode = "k" })

local function scaler(o)
	local s = scalers[o]
	if not s then
		s = { ui = o:FindFirstChild("KitScale") or Kit.new("UIScale", { Name = "KitScale", Parent = o }), f = {}, tw = {} }
		scalers[o] = s
	end
	return s
end

local function applyScale(s)
	local k = 1
	for _, v in pairs(s.f) do
		k = k * v
	end
	s.ui.Scale = k
end

-- set one factor at once
local function factorSet(o, name, v)
	local s = scaler(o)
	if s.tw[name] then
		s.tw[name]:Cancel()
		s.tw[name] = nil
	end
	s.f[name] = v
	applyScale(s)
end

-- tween one factor of the object's scale; done() runs when it gets there
local function factorTo(o, name, goal, time, style, dir, done)
	local s = scaler(o)
	if s.tw[name] then
		s.tw[name]:Cancel()
	end
	local nv = Instance.new("NumberValue")
	nv.Value = s.f[name] or 1
	nv.Changed:Connect(function(v)
		s.f[name] = v
		applyScale(s)
	end)
	local tw = TweenService:Create(nv, TweenInfo.new(time, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), { Value = goal })
	s.tw[name] = tw
	tw.Completed:Connect(function(state)
		if s.tw[name] == tw then
			s.tw[name] = nil
		end
		nv:Destroy()
		if done and state == Enum.PlaybackState.Completed then
			done()
		end
	end)
	tw:Play()
	return tw
end

-- Press feedback for any button: it grows a little under the mouse, squashes while pressed and
-- bounces back past its size when let go (Config/UiTheme.Press)
function Kit.press(b)
	local P = UiTheme.Press
	local hover = false
	local token = nil
	local function rest()
		return hover and P.Hover or 1
	end
	if UserInputService.MouseEnabled then
		b.MouseEnter:Connect(function()
			hover = true
			factorTo(b, "press", P.Hover, 0.12)
		end)
		b.MouseLeave:Connect(function()
			hover = false
			token = nil
			factorTo(b, "press", 1, 0.12)
		end)
	end
	b.MouseButton1Down:Connect(function()
		local mine = {}
		token = mine
		factorTo(b, "press", P.Down, 0.06)
		-- a finger that slides off never lets go over the button: stand up again anyway
		task.delay(0.9, function()
			if token == mine then
				token = nil
				factorTo(b, "press", rest(), 0.15)
			end
		end)
	end)
	b.MouseButton1Up:Connect(function()
		token = nil
		factorTo(b, "press", P.Overshoot * rest(), 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
			factorTo(b, "press", rest(), 0.16, Enum.EasingStyle.Back)
		end)
	end)
	return b
end

-- A window or card springs open
function Kit.popIn(frame, from)
	factorSet(frame, "pop", from or 0.7)
	factorTo(frame, "pop", 1, 0.3, Enum.EasingStyle.Back)
end

-- A short bump (a value changed, something was bought)
function Kit.bump(frame, amount)
	factorTo(frame, "bump", amount or 1.15, 0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
		factorTo(frame, "bump", 1, 0.22, Enum.EasingStyle.Back)
	end)
end

-- A little hop with a tilt: "something is waiting here"
function Kit.hop(obj)
	local A = UiTheme.Attention
	factorTo(obj, "hop", A.Hop, 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, function()
		factorTo(obj, "hop", 1, 0.3, Enum.EasingStyle.Bounce)
	end)
	tween(obj, 0.08, { Rotation = A.Tilt })
	task.delay(0.08, function()
		tween(obj, 0.12, { Rotation = -A.Tilt })
		task.delay(0.12, function()
			tween(obj, 0.14, { Rotation = 0 })
		end)
	end)
end

-- Keep hopping every few seconds while `on` (buttons with something to buy or collect)
local attention = setmetatable({}, { __mode = "k" })
function Kit.attention(obj, on)
	if not on then
		attention[obj] = nil
		return
	end
	if attention[obj] then
		return
	end
	local mine = {}
	attention[obj] = mine
	task.spawn(function()
		task.wait(0.5 + math.random() * 1.5)
		while attention[obj] == mine and obj.Parent do
			if obj.Visible ~= false then
				Kit.hop(obj)
			end
			task.wait(UiTheme.Attention.Every)
		end
	end)
end

-- Kit.new("Frame", { props }, { children })
function Kit.new(class, props, children)
	local inst = Instance.new(class)
	local parent = nil
	for k, v in pairs(props or {}) do
		if k == "Parent" then
			parent = v
		elseif type(k) == "string" and string.sub(k, 1, 2) == "On" and type(v) == "function" then
			local event = string.sub(k, 3)
			inst[event]:Connect(v)
		else
			inst[k] = v
		end
	end
	if inst:IsA("GuiObject") and props and props.BorderSizePixel == nil then
		inst.BorderSizePixel = 0
	end
	if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
		inst.AutoLocalize = false
		if not (props and props.FontFace) then
			inst.FontFace = T.body
		end
	end
	for _, child in ipairs(children or {}) do
		child.Parent = inst
	end
	if parent then
		inst.Parent = parent
	end
	return inst
end

function Kit.corner(r)
	return Kit.new("UICorner", { CornerRadius = UDim.new(0, r or 10) })
end

function Kit.stroke(color, thickness, transparency)
	return Kit.new("UIStroke", { Color = color or T.navy, Thickness = thickness or 2, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
end

-- navy outline around the letters of a text object (white words read on any colour)
function Kit.outline(o, thickness, color, transparency)
	local s = o:FindFirstChild("Outline") or Kit.new("UIStroke", { Name = "Outline", ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual, Parent = o })
	s.Color = color or T.navy
	s.Thickness = thickness or STROKE.Text
	s.Transparency = transparency or 0
	s.LineJoinMode = Enum.LineJoinMode.Round
	return o
end

function Kit.padding(px, py)
	py = py or px
	return Kit.new("UIPadding", { PaddingLeft = UDim.new(0, px), PaddingRight = UDim.new(0, px), PaddingTop = UDim.new(0, py), PaddingBottom = UDim.new(0, py) })
end

function Kit.list(direction, pad, halign, valign)
	return Kit.new("UIListLayout", {
		FillDirection = direction or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, pad or 6),
		HorizontalAlignment = halign or Enum.HorizontalAlignment.Left,
		VerticalAlignment = valign or Enum.VerticalAlignment.Top,
		SortOrder = Enum.SortOrder.LayoutOrder,
	})
end

function Kit.grid(cellW, cellH, pad)
	return Kit.new("UIGridLayout", { CellSize = UDim2.fromOffset(cellW, cellH), CellPadding = UDim2.fromOffset(pad or 8, pad or 8), SortOrder = Enum.SortOrder.LayoutOrder })
end

function Kit.label(text, props)
	props = props or {}
	local base = {
		BackgroundTransparency = 1,
		Text = text or "",
		TextColor3 = T.ink,
		TextSize = 18,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 22),
	}
	for k, v in pairs(props) do
		base[k] = v
	end
	return Kit.new("TextLabel", base)
end

function Kit.title(text, props)
	props = props or {}
	props.FontFace = T.title
	props.TextSize = props.TextSize or 24
	props.TextColor3 = props.TextColor3 or T.navy
	return Kit.label(text, props)
end

-- Soft top-lit gradient: the colour is full at the top and a little deeper at the bottom
function Kit.sheen(amount)
	local a = amount or 0.86
	return Kit.new("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(a, a, a)),
		Rotation = 90,
	})
end

-- Button styles. Colours say what a button does: buy / confirm green, close / cancel red,
-- rewards gold, the kinds of things their own colour (orange recipes, blue staff, pink decorate,
-- purple rebirth and premium); "plain" is a quiet white button and "selected" the chosen option
-- of a row (navy).
local STYLE = {
	buy = "green", green = "green", close = "red", primary = "red", red = "red", reward = "gold", gold = "gold",
	secondary = "plain", plain = "plain", selected = "navy", dark = "navy", navy = "navy",
	blue = "blue", orange = "orange", pink = "pink", purple = "purple",
}
Kit.ButtonStyle = STYLE

function Kit.button(text, opts)
	opts = opts or {}
	local style = STYLE[opts.style or "primary"] or "red"
	local plain = style == "plain"
	local bg = plain and T.card or T[style]
	local size = opts.textSize or 18
	local b = Kit.new("TextButton", {
		Text = text,
		Size = opts.size or UDim2.fromOffset(140, 40),
		BackgroundColor3 = bg,
		TextColor3 = plain and T.navy or T.white,
		TextSize = size,
		TextScaled = true,
		TextWrapped = true,
		FontFace = T.title,
		AutoButtonColor = true,
		LayoutOrder = opts.order or 0,
		Position = opts.position,
		AnchorPoint = opts.anchor,
	}, {
		Kit.corner(opts.radius or CORNER.Button),
		Kit.stroke(T.navy, STROKE.Button, plain and 0.55 or 0),
		Kit.sheen(plain and 0.94 or 0.86),
		Kit.padding(6, 2),
		-- long words get a little smaller instead of spilling out
		Kit.new("UITextSizeConstraint", { MaxTextSize = size, MinTextSize = math.min(size, 10) }),
	})
	if not plain then
		Kit.outline(b, STROKE.Text)
	end
	if opts.disabled then
		b.BackgroundColor3 = T.locked
		b.AutoButtonColor = false
		b.TextColor3 = T.muted
		local o = b:FindFirstChild("Outline")
		if o then
			o.Transparency = 1
		end
	else
		Kit.press(b)
	end
	if opts.onClick then
		b.MouseButton1Click:Connect(function()
			if not opts.disabled then
				local Core = require(script.Parent.Parent.Core)
				if Core.C.Audio then
					Core.C.Audio.play("ui")
				end
				opts.onClick()
			end
		end)
	end
	if opts.parent then
		b.Parent = opts.parent
	end
	return b
end

-- A light panel with a thick navy edge (HUD pills, messages, cards that stand alone)
function Kit.panel(props, children)
	local base = { BackgroundColor3 = T.paper, Size = UDim2.fromScale(1, 1) }
	for k, v in pairs(props or {}) do
		base[k] = v
	end
	local f = Kit.new("Frame", base, children)
	Kit.corner(CORNER.Panel).Parent = f
	Kit.stroke(T.navy, STROKE.Panel).Parent = f
	Kit.new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.new(0.96, 0.96, 0.96)), Rotation = 90, Parent = f })
	return f
end

-- Thin white inner line, like a glossy bevel (only for frames without UIPadding, which would
-- shift it)
function Kit.goldLine(parent, inset)
	local i = inset or 5
	return Kit.new("Frame", {
		Name = "GoldLine",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(i, i),
		Size = UDim2.new(1, -2 * i, 1, -2 * i),
		ZIndex = 0,
		Active = false,
		Parent = parent,
	}, { Kit.corner(9), Kit.stroke(T.white, 1.5, 0.35) })
end

function Kit.card(props, children)
	local base = { BackgroundColor3 = T.card, Size = UDim2.new(1, 0, 0, 80) }
	for k, v in pairs(props or {}) do
		base[k] = v
	end
	local f = Kit.new("Frame", base, children)
	Kit.corner(CORNER.Card).Parent = f
	Kit.stroke(T.navy, 2, 0.78).Parent = f
	return f
end

-- Scrolling container with automatic canvas size
function Kit.scroll(props, layout)
	local base = {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ScrollBarThickness = 8,
		ScrollBarImageColor3 = T.woodLight,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}
	for k, v in pairs(props or {}) do
		base[k] = v
	end
	local s = Kit.new("ScrollingFrame", base)
	local l = layout or Kit.list(Enum.FillDirection.Vertical, 8)
	l.Parent = s
	Kit.padding(6).Parent = s
	return s
end

-- A progress bar: a soft track and a glossy fill
function Kit.bar(value, color, props)
	local base = { BackgroundColor3 = T.paperDark, Size = UDim2.new(1, 0, 0, 10) }
	for k, v in pairs(props or {}) do
		base[k] = v
	end
	local bg = Kit.new("Frame", base, { Kit.corner(6) })
	local fill = Kit.new("Frame", { BackgroundColor3 = color or T.green, Size = UDim2.fromScale(math.clamp(value or 0, 0, 1), 1), Name = "Fill" }, { Kit.corner(6), Kit.sheen(0.82) })
	fill.Parent = bg
	return bg, fill
end

function Kit.clear(container)
	for _, c in ipairs(container:GetChildren()) do
		if c:IsA("GuiObject") then
			c:Destroy()
		end
	end
end

-- every window and the size it asked for (phones get almost the whole screen)
local windows = {}

local function fitWindow(frame)
	local size = windows[frame]
	if not size then
		return
	end
	local close = frame:FindFirstChild("Close")
	if Kit.profile == "phone" then
		frame.Size = UDim2.new(1, -16, 1, -12)
		frame.Position = UDim2.fromScale(0.5, 0.5)
		-- no room around a window that fills the screen: the ✕ stays inside the corner
		if close then
			close.Position = UDim2.new(1, -28, 0, 27)
		end
	else
		frame.Size = size
		frame.Position = UDim2.fromScale(0.5, 0.53)
		-- the round ✕ sits on the corner, half outside, like a sticker
		if close then
			close.Position = UDim2.new(1, -6, 0, 6)
		end
	end
end

function Kit.fitWindows()
	for frame in pairs(windows) do
		if frame.Parent then
			fitWindow(frame)
		else
			windows[frame] = nil
		end
	end
end

-- Standard modal window. opts = { accent = palette name, icon = emoji before the title }.
-- Returns { frame, content, title, header, close }
function Kit.window(parent, size, titleText, onClose, opts)
	opts = opts or {}
	local accent = Kit.accent(opts.accent or "gold")
	-- windows draw above the HUD (ZIndex order of the screen's children: HUD 1, guide 5,
	-- tutorial 7, phone 9, windows 10, messages 20)
	local frame = Kit.new("Frame", {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.53),
		Size = size or UDim2.fromScale(0.62, 0.72),
		BackgroundColor3 = Kit.tint(accent),
		Visible = false,
		ZIndex = 10,
		Parent = parent,
	}, { Kit.corner(CORNER.Window), Kit.stroke(T.navy, STROKE.Window) })
	windows[frame] = size or UDim2.fromScale(0.62, 0.72)
	Kit.new("UISizeConstraint", { MaxSize = Vector2.new(1040, 760), MinSize = Vector2.new(320, 260), Parent = frame })
	-- the coloured header: rounded on top, square where it meets the body, a glossy band on top
	local header = Kit.new("Frame", { Name = "Header", BackgroundColor3 = accent, Size = UDim2.new(1, 0, 0, 58), Parent = frame }, { Kit.corner(CORNER.Window) })
	Kit.new("Frame", { Name = "Square", BackgroundColor3 = accent, Position = UDim2.new(0, 0, 1, -18), Size = UDim2.new(1, 0, 0, 18), Parent = header })
	Kit.new("Frame", { Name = "Gloss", BackgroundColor3 = T.white, BackgroundTransparency = 0.78, Position = UDim2.fromOffset(8, 5), Size = UDim2.new(1, -16, 0, 20), Parent = header }, { Kit.corner(10) })
	Kit.new("Frame", { Name = "Line", BackgroundColor3 = T.navy, Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 3), Parent = header })
	local title = Kit.title(titleText or "", {
		Parent = header, Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -150, 1, 0), TextColor3 = T.white, TextSize = 28,
		TextYAlignment = Enum.TextYAlignment.Center, TextWrapped = false, TextTruncate = Enum.TextTruncate.AtEnd,
	})
	Kit.outline(title, STROKE.Title)
	-- the round red ✕
	local close = Kit.new("TextButton", {
		Name = "Close", Text = "✕", AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = T.red,
		TextColor3 = T.white, TextSize = 26, FontFace = T.title, AutoButtonColor = true, ZIndex = 12, Parent = frame,
	}, { Kit.corner(24), Kit.stroke(T.navy, STROKE.Button), Kit.sheen(0.84) })
	Kit.outline(close, STROKE.Text)
	Kit.press(close)
	close.MouseButton1Click:Connect(function()
		local Core = require(script.Parent.Parent.Core)
		if Core.C.Audio then
			Core.C.Audio.play("ui")
		end
		if onClose then
			onClose()
		end
	end)
	fitWindow(frame)
	local content = Kit.new("Frame", { BackgroundTransparency = 1, Position = UDim2.fromOffset(12, 70), Size = UDim2.new(1, -24, 1, -82), Parent = frame, Name = "Content" })
	return { frame = frame, content = content, title = title, header = header, close = close, accent = accent }
end

-- Red notification dot with a number in the top-right corner of `parent`; returns set(n).
-- With hop, the parent gives a little hop every few seconds while the dot shows.
function Kit.badge(parent, size, hop)
	local d = size or 22
	local dot = Kit.new("Frame", {
		Name = "Badge", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -4, 0, 4), Size = UDim2.fromOffset(d, d),
		BackgroundColor3 = T.red, Visible = false, ZIndex = 5, Parent = parent,
	}, { Kit.corner(d / 2), Kit.stroke(T.white, 2.5, 0), Kit.sheen(0.85) })
	local label = Kit.label("", { Name = "Count", Parent = dot, Size = UDim2.fromScale(1, 1), TextSize = math.floor(d * 0.66), FontFace = T.title, TextColor3 = T.white, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, ZIndex = 6 })
	Kit.outline(label, 1.5)
	local shown = 0
	return function(n)
		n = n or 0
		dot.Visible = n > 0
		label.Text = n > 9 and "9+" or tostring(n)
		if n > shown then
			Kit.bump(dot, 1.4)
		end
		if hop then
			Kit.attention(parent, n > 0)
		end
		shown = n
	end
end

-- Tabs row; returns the row frame, paint(id) and badges[id] = set(n).
-- tabs = { {id, label, width} }, onSelect(id); the chosen tab takes the window's colour
function Kit.tabs(parent, tabs, onSelect, current, height, accent)
	local h = height or 40
	local colour = Kit.accent(accent or "navy")
	local row = Kit.new("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), Parent = parent }, { Kit.list(Enum.FillDirection.Horizontal, 6) })
	local buttons, badges = {}, {}
	local function paint(sel)
		for id, b in pairs(buttons) do
			local on = id == sel
			b.BackgroundColor3 = on and colour or T.card
			b.TextColor3 = on and T.white or T.navy
			local o = b:FindFirstChild("Outline")
			if o then
				o.Transparency = on and 0 or 1
			end
			local edge = b:FindFirstChildOfClass("UIStroke")
			if edge then
				edge.Transparency = on and 0 or 0.55
			end
		end
	end
	for i, t in ipairs(tabs) do
		local b = Kit.button(t.label, { size = UDim2.fromOffset(t.width or 130, h - 4), style = "plain", order = i, textSize = t.textSize or 16 })
		-- (the tutorial points at a tab by its name)
		b.Name = "Tab_" .. t.id
		Kit.outline(b, STROKE.Text)
		b.Parent = row
		buttons[t.id] = b
		badges[t.id] = Kit.badge(b, 20)
		b.MouseButton1Click:Connect(function()
			paint(t.id)
			onSelect(t.id)
		end)
	end
	paint(current or (tabs[1] and tabs[1].id))
	return row, paint, badges
end

-- Row with an emoji icon, title, subtitle and a right side area. Returns card, right
function Kit.row(icon, titleText, subtitle, height, accent)
	local card = Kit.card({ Size = UDim2.new(1, -8, 0, height or 72) })
	-- a colour strip along the left edge of every list row
	Kit.new("Frame", { BackgroundColor3 = Kit.accent(accent or "orange"), BorderSizePixel = 0, Position = UDim2.fromOffset(0, 10), Size = UDim2.new(0, 5, 1, -20), Parent = card }, { Kit.corner(3) })
	Kit.label(icon or "", { Parent = card, Size = UDim2.fromOffset(52, 52), Position = UDim2.fromOffset(12, ((height or 72) - 52) / 2), TextScaled = true, TextXAlignment = Enum.TextXAlignment.Center })
	Kit.label(titleText or "", { Parent = card, Position = UDim2.fromOffset(72, 8), Size = UDim2.new(1, -252, 0, 24), FontFace = T.title, TextSize = 19, TextTruncate = Enum.TextTruncate.AtEnd })
	Kit.label(subtitle or "", { Parent = card, Position = UDim2.fromOffset(72, 33), Size = UDim2.new(1, -252, 0, (height or 72) - 39), TextSize = 15, TextColor3 = T.muted, TextYAlignment = Enum.TextYAlignment.Top })
	local right = Kit.new("Frame", { BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(170, (height or 72) - 16), Parent = card }, { Kit.list(Enum.FillDirection.Vertical, 4, Enum.HorizontalAlignment.Right, Enum.VerticalAlignment.Center) })
	return card, right
end

return Kit
