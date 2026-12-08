--!nonstrict
-- The old chef who teaches a new owner the job (Config/Tutorial.Mentor). He waits outside by the
-- door, waves, leads the way to the kitchen and watches you cook, serve and wash from beside the
-- ramen station, always turned towards you; when the tutorial ends (or is skipped) he waves
-- goodbye and vanishes in a puff of smoke. He is only a character: the steps, the texts and his
-- speech bubble are on the owner's screen (Controllers/Tutorial), which tells the server the step
-- on screen (Services/Meta -> Mentor.step). One per restaurant, only while its owner's tutorial
-- runs; everyone on the street can see him (model "Mentor", tag "Mentor", attributes PlotId and
-- Step).
local CollectionService = game:GetService("CollectionService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local TutorialCfg = require(Shared.Config.Tutorial)
local Core = require(script.Parent.Parent.Core)

local Mentor = {}
local CFG = TutorialCfg.Mentor
local STEPS = TutorialCfg.Steps
local TICK = 0.15

local mentors = {} -- [plot] = { npc, plot, owner, index, at, emote, alive, align }
local spawning = {} -- [plot] = true while the character is being made
local wanted = {} -- [plot] = the step asked for while he was being made

local function running(index)
	return type(index) == "number" and index >= 1 and index <= #STEPS
end

-- where he stands for a step: "door" or "station"
local function postKey(index)
	return CFG.StepPost[STEPS[index] or ""] or "station"
end

-- the world position of a post (restaurant floor, ground floor)
local function postOf(m, key)
	local plot = m.plot
	if key == "door" then
		return Core.S.Plots.toWorld(plot, CFG.Door.x, 0, CFG.Door.z)
	end
	local d = Core.S.Data.get(m.owner)
	for _, e in ipairs(d and d.placed or {}) do
		if e.i == CFG.Station and e.s == "f" and (e.f or 0) == 0 then
			-- the offset is in the station's own frame (local X = (cos a, -sin a), local Z =
			-- (sin a, cos a) in the world; Logic/Footprint): z < 0 is the cook's side
			local a = math.rad(e.r or 0)
			local o = CFG.NearStation
			local x = e.x + math.cos(a) * o.x + math.sin(a) * o.z
			local z = e.z - math.sin(a) * o.x + math.cos(a) * o.z
			return Core.S.Plots.toWorld(plot, x, 0, z)
		end
	end
	return Core.S.Plots.toWorld(plot, CFG.Kitchen.x, 0, CFG.Kitchen.z)
end

local function ownerRoot(m)
	local char = m.owner and m.owner.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

-- turns towards the owner (smoothly: an AlignOrientation on his root, off while he walks)
local function watch(m)
	local root = m.npc.root
	local target = ownerRoot(m)
	if not (root and target and m.align) then
		return
	end
	local d = target.Position - root.Position
	local flat = Vector3.new(d.X, 0, d.Z)
	if flat.Magnitude < 0.5 or flat.Magnitude > CFG.WatchRange then
		m.align.Enabled = false
		return
	end
	m.align.CFrame = CFrame.Angles(0, math.atan2(-flat.X, -flat.Z), 0)
	m.align.Enabled = true
end

local function loop(m)
	while m.alive and m.npc.model.Parent do
		local want = postKey(m.index)
		if m.at ~= want then
			m.at = want
			if m.align then
				m.align.Enabled = false
			end
			Core.S.Npc.walkTo(m.npc, postOf(m, want), { staff = true })
		end
		if not m.alive then
			break
		end
		watch(m)
		if m.emote then
			Core.S.Npc.emote(m.npc, m.emote)
			m.emote = nil
		end
		task.wait(TICK)
	end
end

-- he goes: with a wave and a puff of smoke (the tutorial is over), or at once (the plot closed)
local function leave(m, bye)
	if not m.alive then
		return
	end
	m.alive = false
	m.npc.cancel = true
	if mentors[m.plot] == m then
		mentors[m.plot] = nil
	end
	task.spawn(function()
		if bye and m.npc.model.Parent then
			watch(m)
			Core.S.Npc.emote(m.npc, "wave")
			task.wait(CFG.ByeSeconds)
			local root = m.npc.root
			if root and m.npc.model.Parent then
				Core.S.Net.fx("poof", { pos = root.Position })
			end
		end
		Core.S.Npc.destroy(m.npc)
	end)
end

local function spawn(plot, player, index, puff)
	local npc = Core.S.Npc.create({ look = "elder", staff = "sensei", speed = CFG.WalkSpeed })
	if not npc then
		return nil
	end
	-- the owner may have left (or finished) while the character was being made
	if plot.owner ~= player then
		npc.model:Destroy()
		return nil
	end
	npc.isStaff = true
	local model = npc.model
	model.Name = "Mentor"
	model:SetAttribute("PlotId", plot.id)
	model:SetAttribute("Step", STEPS[index])
	CollectionService:AddTag(model, "Mentor")
	-- (the gesture of the step only when the player is watching)
	local m = { npc = npc, plot = plot, owner = player, index = index, alive = true, emote = puff and CFG.StepEmote[STEPS[index]] or nil }
	local key = postKey(index)
	local pos = postOf(m, key)
	m.at = key
	-- facing the street, where a new owner comes from
	Core.S.Npc.spawn(npc, CFrame.new(pos + Vector3.new(0, 3, 0)) * CFrame.Angles(0, math.rad(180), 0))
	if npc.root then
		local att = Instance.new("Attachment")
		att.Name = "MentorFacing"
		att.Parent = npc.root
		local align = Instance.new("AlignOrientation")
		align.Mode = Enum.OrientationAlignmentMode.OneAttachment
		align.Attachment0 = att
		align.RigidityEnabled = false
		align.MaxTorque = 100000
		align.Responsiveness = math.max(5, CFG.TurnSpeed / 20)
		align.Enabled = false
		align.Parent = npc.root
		m.align = align
	end
	if puff then
		Core.S.Net.fx("poof", { pos = pos + Vector3.new(0, 3, 0) })
	end
	mentors[plot] = m
	task.spawn(loop, m)
	return m
end

-- the owner's screen shows step `index` (-1: the tutorial is over). puff: he appears in a puff of
-- smoke (a step on screen, the player is watching) instead of simply being there (the restaurant
-- opened, the player is still loading)
local function apply(plot, player, index, puff)
	if spawning[plot] then
		-- the last word counts once he is made
		wanted[plot] = index
		return
	end
	local m = mentors[plot]
	if not running(index) then
		if m then
			leave(m, true)
		end
		return
	end
	if m then
		-- (the same step again: the card was shown again, he does his gesture again)
		m.index = index
		m.npc.model:SetAttribute("Step", STEPS[index])
		m.emote = CFG.StepEmote[STEPS[index]]
		return
	end
	spawning[plot] = true
	local ok, err = pcall(spawn, plot, player, index, puff)
	spawning[plot] = nil
	if not ok then
		warn("[Mentor] " .. tostring(err))
	end
	-- a step shown while he was being made (the same one too: he does its gesture)
	local last = wanted[plot]
	wanted[plot] = nil
	if last ~= nil and plot.owner == player then
		apply(plot, player, last, false)
	end
end

-- called by Services/Meta when the owner's tutorial moves to another step
function Mentor.step(player, index)
	local plot = Core.S.Plots.ofPlayer(player)
	if plot then
		-- (a restart from the menu: he appears where he stands, in a puff of smoke)
		apply(plot, player, index, true)
	end
end

-- the old chef of a restaurant (nil when there is none)
function Mentor.of(plot)
	local m = mentors[plot]
	return m and m.npc.model or nil
end

function Mentor.Init()
	local Plots = Core.S.Plots
	Plots.Claimed:Connect(function(plot, player, data)
		local t = data and data.meta and data.meta.tutorial or 0
		if t == 0 then
			t = 1
		end
		if running(t) then
			task.spawn(apply, plot, player, t, false)
		end
	end)
	Plots.Released:Connect(function(plot)
		local m = mentors[plot]
		if m then
			leave(m, false)
		end
	end)
end

return Mentor
