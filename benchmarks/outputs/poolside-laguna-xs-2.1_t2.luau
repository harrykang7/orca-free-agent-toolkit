--!strict
local LevelSystem = {}
function LevelSystem.addXP(playerData: { level: number, xp: number }, amount: number)
    if amount <= 0 or typeof(amount) ~= "number" then
        return
    end
    
    playerData.xp = playerData.xp + amount
    
    while playerData.xp >= playerData.level * 100 do
        playerData.level += 1
        playerData.xp = playerData.xp - (playerData.level - 1) * 100
    end
end
return LevelSystem
