--!strict
-- Typed item catalog for RPG Shop system

-- Item rarity types
export type RarityType = "Common" | "Uncommon" | "Rare" | "Epic" | "Legendary"

-- Item definition
export type ShopItem = {
	id: string,
	nameKey: string,
	price: number,
	rarity: RarityType,
}

-- Item catalog with typed entries
local ShopConfig: { [string]: ShopItem } = {
	HealthPotion = {
		id = "health_potion",
		nameKey = "item_health_potion",
		price = 50,
		rarity = "Common",
	},
	IronSword = {
		id = "iron_sword",
		nameKey = "item_iron_sword",
		price = 200,
		rarity = "Uncommon",
	},
	DragonShield = {
		id = "dragon_shield",
		nameKey = "item_dragon_shield",
		price = 500,
		rarity = "Rare",
	},
}

return ShopConfig
