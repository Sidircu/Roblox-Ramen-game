--!nonstrict
-- Rare bowls: when a dish is finished it may come out golden or rainbow (GameConfig.RareBowls,
-- rarest first). Pure functions, tested in tests/logic_spec.lua.
local Rarity = {}

-- r: a random number in [0, 1); returns the id of the rarity rolled, or nil for a normal bowl
function Rarity.roll(list, r)
	local acc = 0
	for _, e in ipairs(list or {}) do
		acc = acc + (e.chance or 0)
		if r < acc then
			return e.id
		end
	end
	return nil
end

-- the entry of a rarity id (nil for a normal bowl or an unknown id)
function Rarity.of(list, id)
	if not id then
		return nil
	end
	for _, e in ipairs(list or {}) do
		if e.id == id then
			return e
		end
	end
	return nil
end

return Rarity
