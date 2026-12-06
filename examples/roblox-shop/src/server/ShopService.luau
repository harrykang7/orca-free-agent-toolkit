--!strict
-- Shop service for buying items with anti-exploit guards

local ShopConfig = require(game.ServerScriptService.ShopConfig)

-- Player data type definition
export type PlayerData = {
	gold: number,
	inventory: { [string]: number },
}

-- Buy item function with anti-exploit validation
local function buyItem(playerData: PlayerData, itemId: string, qty: number): (boolean, string)
	-- Guard 1: Validate quantity is a positive integer >= 1
	if typeof(qty) ~= "number" then
		return false, "Invalid quantity type"
	end

	if qty < 1 or qty ~= math.floor(qty) then
		return false, "Quantity must be an integer >= 1"
	end

	-- Guard 2: Validate item ID exists in catalog
	local item = ShopConfig[itemId]
	if not item then
		return false, "Invalid item ID"
	end

	-- Guard 3: Check sufficient gold
	local totalPrice = item.price * qty
	if playerData.gold < totalPrice then
		return false, "NOT_ENOUGH_GOLD"
	end

	-- All checks passed - execute transaction
	playerData.gold = playerData.gold - totalPrice

	-- Increment inventory for this item
	local currentCount = playerData.inventory[itemId] or 0
	playerData.inventory[itemId] = currentCount + qty

	return true, "PURCHASE_SUCCESS"
end

return {
	buyItem = buyItem,
	PlayerData = {} :: PlayerData,
}
