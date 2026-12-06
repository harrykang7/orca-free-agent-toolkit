--!strict
local LevelSystem = {}
function LevelSystem.addXP(playerData: { level: number, xp: number }, amount: number)
	if amount <= 0 or amount ~= amount then
		return
	end
	playerData.xp = playerData.xp + amount
	while true do
		local needed = playerData.level * 100
		if playerData.xp >= needed then
			playerData.level += 1
			playerData.xp = playerData.xp - needed
		else
			break
		end
	end
end
return LevelSystem
