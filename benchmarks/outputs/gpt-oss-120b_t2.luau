--!strict
type PlayerData = { level: number, xp: number }

local LevelSystem = {}

function LevelSystem.addXP(playerData: PlayerData, amount: number)
    -- Guard against invalid input (non‑number, NaN, zero or negative)
    if typeof(amount) ~= "number" then return end
    if amount <= 0 or amount ~= amount then return end  -- `amount ~= amount` is true only for NaN

    playerData.xp += amount

    -- Handle multi‑level overflow and keep leftover XP
    while true do
        local needed = playerData.level * 100
        if playerData.xp >= needed then
            playerData.xp -= needed
            playerData.level += 1
        else
            break
        end
    end
end

return LevelSystem
