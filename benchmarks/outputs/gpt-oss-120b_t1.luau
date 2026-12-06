--!strict
local InventoryManager = {}
InventoryManager.__index = InventoryManager

export type InventoryManager = {
	maxSlots: number,
	items: { [string]: number },

	addItem: (self: InventoryManager, itemId: string, qty: number) -> (boolean, string?),
	removeItem: (self: InventoryManager, itemId: string, qty: number) -> boolean,
	getCount: (self: InventoryManager, itemId: string) -> number,
}

function InventoryManager.new(maxSlots: number): InventoryManager
	assert(maxSlots > 0, "maxSlots must be positive")
	local self = setmetatable({
		maxSlots = maxSlots,
		items = {},
	}, InventoryManager) :: InventoryManager
	return self
end

function InventoryManager:addItem(itemId: string, qty: number): (boolean, string?)
	if qty <= 0 then
		return false, "Quantity must be greater than zero"
	end

	local currentCount = self.items[itemId]
	if currentCount then
		-- Stack onto existing item
		self.items[itemId] = currentCount + qty
		return true, nil
	else
		-- New item slot, ensure we have space
		local occupiedSlots = 0
		for _ in pairs(self.items) do
			occupiedSlots += 1
		end
		if occupiedSlots >= self.maxSlots then
			return false, "Inventory slots full"
		end
		self.items[itemId] = qty
		return true, nil
	end
end

function InventoryManager:removeItem(itemId: string, qty: number): boolean
	if qty <= 0 then
		return false
	end

	local currentCount = self.items[itemId]
	if not currentCount or currentCount < qty then
		return false
	end

	local newCount = currentCount - qty
	if newCount == 0 then
		self.items[itemId] = nil
	else
		self.items[itemId] = newCount
	end
	return true
end

function InventoryManager:getCount(itemId: string): number
	return self.items[itemId] or 0
end

return InventoryManager
