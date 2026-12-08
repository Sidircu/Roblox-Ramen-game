--!nonstrict
-- Rare bowls: when a dish is finished it may come out golden or rainbow (GameConfig.RareBowls,
-- rarest first), or always while a crate of rare ingredients lasts. Pure functions, tested in
-- tests/logic_spec.lua.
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

-- the rarity of the next dish of a crate of rare ingredients (Config/Monetization.RareCrate) while
-- `left` dishes of it are still to come: Base, and Special for one dish in every Every (the first of
-- each run), in a fixed order with nothing left to chance. A crate of 25 always has 25 / Every
-- Special dishes, whatever was left of an earlier one; nil when nothing is left.
function Rarity.crate(left, crate)
	if not crate or (left or 0) <= 0 then
		return nil
	end
	if left % crate.Every == 0 then
		return crate.Special
	end
	return crate.Base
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
