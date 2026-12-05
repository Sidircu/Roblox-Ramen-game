--!nonstrict
-- Time-of-day look (sky colours, atmosphere, bloom, colour grade) and the night lights, from
-- Config/Lighting through Logic/DayLight. The server moves the sun (Lighting.ClockTime); this
-- follows it with a smooth blend of the looks and switches the lamps marked NightLight.
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local LightCfg = require(Shared.Config.Lighting)
local DayLight = require(Shared.Logic.DayLight)
local Core = require(script.Parent.Parent.Core)

local LightingC = {}
local atmosphere, bloom, grading, rays
local lights = {}

local STEP = 0.1 -- seconds between two updates of the look (the sun moves slowly)

local function color3(c)
	return Color3.new(c[1], c[2], c[3])
end

local function track(d)
	if d:IsA("Light") and d:GetAttribute("NightLight") ~= nil then
		table.insert(lights, d)
	end
end

local function setAll(object, props)
	for k, v in pairs(props) do
		object[k] = v
	end
end

function LightingC.Init()
	atmosphere = Lighting:FindFirstChildOfClass("Atmosphere") or Instance.new("Atmosphere")
	setAll(atmosphere, LightCfg.Atmosphere)
	atmosphere.Parent = Lighting
	bloom = Instance.new("BloomEffect")
	setAll(bloom, LightCfg.Bloom)
	bloom.Parent = Lighting
	grading = Instance.new("ColorCorrectionEffect")
	setAll(grading, LightCfg.Grading)
	grading.Parent = Lighting
	rays = Instance.new("SunRaysEffect")
	setAll(rays, LightCfg.SunRays)
	rays.Parent = Lighting
	Lighting.EnvironmentDiffuseScale = 1
	Lighting.EnvironmentSpecularScale = 1
	for _, d in ipairs(workspace:GetDescendants()) do
		track(d)
	end
	workspace.DescendantAdded:Connect(track)
end

-- applies the look at the current sun hour
function LightingC.apply()
	local t = Lighting.ClockTime
	local l = DayLight.look(LightCfg, t)
	Lighting.Ambient = color3(l.ambient)
	Lighting.OutdoorAmbient = color3(l.outdoor)
	Lighting.ColorShift_Top = color3(l.sun)
	Lighting.Brightness = l.bright
	atmosphere.Color = color3(l.sky)
	atmosphere.Decay = color3(l.horizon)
	grading.TintColor = color3(l.tint)
	return DayLight.lightsOn(LightCfg, t)
end

function LightingC.Start()
	local lastLook, lastLights = 0, 0
	RunService.Heartbeat:Connect(function()
		local now = os.clock()
		if now - lastLook < STEP then
			return
		end
		lastLook = now
		local on = LightingC.apply()
		local s = Core.C.Data and Core.C.Data.m("settings")
		local low = s and s.lowGfx
		bloom.Enabled = not low
		rays.Enabled = not low
		Lighting.GlobalShadows = not low
		if now - lastLights > 1 then
			lastLights = now
			for i = #lights, 1, -1 do
				local light = lights[i]
				if not light.Parent then
					table.remove(lights, i)
				elseif light:GetAttribute("NightLight") then
					-- (off inside the other restaurants hidden by Settings → Other restaurants)
					local nb = Core.C.Neighbours
					light.Enabled = on and not (low and light:IsA("SpotLight")) and not (nb and nb.hides(light))
				end
			end
		end
	end)
end

return LightingC
