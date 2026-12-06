--!strict
local LevelSystem = {}
function LevelSystem.addXP(playerData: { level: number, xp: number }, amount: number)
    if amount <= 0 or amount ~= amount then
        return
    end

    playerData.xp = playerData.xp + amount
    
    local needed = playerData.level * 100
    while playerData.xp >= needed do
        playerData.xp = playerData.xp - needed
        playerData.level += 1
        needed = playerData.level * 100
    end
end
return LevelSystem
