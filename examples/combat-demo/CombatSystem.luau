--!strict
local Config = require(script.Parent.Config)
local CombatSystem = {}

function CombatSystem.calculateDamage(attackPower: number, roll: number?): (number, boolean)
	local dmg = Config.BaseDamage + attackPower
	if (roll or math.random()) < Config.CritChance then
		dmg = dmg * Config.CritMultiplier
		return math.floor(dmg), true
	end
	return dmg, false
end

return CombatSystem
