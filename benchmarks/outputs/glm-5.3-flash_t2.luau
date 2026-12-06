--!strict
local LevelSystem = {}

function LevelSystem.addXP(playerData: { level: number, xp: number }, amount: number)
	-- Guard against invalid input: non-positive amounts and NaN
	if amount <= 0 or amount ~= amount then
		return
	end

	playerData.xp += amount

	-- Use a while loop to handle multi-level overflows,
	-- and carry over leftover XP instead of discarding it
	while playerData.xp >= playerData.level * 100 do
		playerData.xp -= playerData.level * 100
		playerData.level += 1
	end
end

return LevelSystem
