--!nonstrict
-- Keeps every player's avatar close to the standard Roblox size (GameConfig.Avatar), so the
-- restaurant has the same proportions for everybody: a very tall avatar (Rthro bodies, the
-- tallest body scales, very big heads) is scaled down once its appearance has loaded, keeping its
-- look and proportions. Standard avatars and R6 ones (always standard) are left as they are.
local Players = game:GetService("Players")
local Shared = game:GetService("ReplicatedStorage"):WaitForChild("Shared")
local GameConfig = require(Shared.Config.GameConfig)

local Avatar = {}

local busy = setmetatable({}, { __mode = "k" })

-- Height of a standing R15 character from the soles to the top of the head: the legs
-- (HipHeight, kept right by Roblox's automatic scaling), the root part and the head above it.
-- Animations do not change it and accessories (hats, hair) do not count. nil for R6 or a rig
-- without the usual parts.
function Avatar.heightOf(char)
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	local root = char and char:FindFirstChild("HumanoidRootPart")
	local head = char and char:FindFirstChild("Head")
	if not (hum and root and head and root:IsA("BasePart") and head:IsA("BasePart")) then
		return nil
	end
	if hum.RigType ~= Enum.HumanoidRigType.R15 then
		return nil
	end
	return hum.HipHeight + root.Size.Y / 2 + (head.Position.Y + head.Size.Y / 2 - root.Position.Y)
end

local function apply(hum, desc)
	local ok = pcall(function()
		hum:ApplyDescriptionAsync(desc)
	end)
	if not ok then
		-- older engine versions only have the non-Async name
		ok = pcall(function()
			hum:ApplyDescription(desc)
		end)
	end
	return ok
end

-- Scales a too tall avatar down to MaxHeight through its body scales (a second try when a big
-- head or an unusual body did not scale exactly in proportion). Returns the factor applied
-- (1 = left as it was).
function Avatar.normalize(player, char)
	local cfg = GameConfig.Avatar
	if not char or busy[char] or char.Parent == nil or player.Character ~= char then
		return 1
	end
	busy[char] = true
	local total = 1
	for _ = 1, 2 do
		local h = Avatar.heightOf(char)
		if not h or h <= cfg.MaxHeight + cfg.Slack then
			break
		end
		local hum = char:FindFirstChildOfClass("Humanoid")
		local ok, desc = pcall(function()
			return hum:GetAppliedDescription()
		end)
		if not ok or not desc then
			break
		end
		local f = cfg.MaxHeight / h
		desc.HeightScale = desc.HeightScale * f
		desc.WidthScale = desc.WidthScale * f
		desc.DepthScale = desc.DepthScale * f
		desc.HeadScale = desc.HeadScale * f
		if not apply(hum, desc) or char.Parent == nil then
			break
		end
		total = total * f
	end
	busy[char] = nil
	return total
end

function Avatar.Start()
	local function watch(player)
		player.CharacterAppearanceLoaded:Connect(function(char)
			Avatar.normalize(player, char)
		end)
		player.CharacterAdded:Connect(function(char)
			task.delay(GameConfig.Avatar.LateCheck, function()
				Avatar.normalize(player, char)
			end)
		end)
		local char = player.Character
		if char and player:HasAppearanceLoaded() then
			task.spawn(Avatar.normalize, player, char)
		end
	end
	Players.PlayerAdded:Connect(watch)
	for _, player in ipairs(Players:GetPlayers()) do
		watch(player)
	end
end

return Avatar
