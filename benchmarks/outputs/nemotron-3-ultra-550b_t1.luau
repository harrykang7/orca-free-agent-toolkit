--!strict

export type InventoryManager = {
	maxSlots: number,
	items: {[string]: number},
	
	addItem: (self: InventoryManager, itemId: string, qty: number) -> (boolean, string?),
	removeItem: (self: InventoryManager, itemId: string, qty: number) -> boolean,
	getCount: (self: InventoryManager, itemId: string) -> number,
}

local InventoryManager = {} :: InventoryManager
InventoryManager.__index = InventoryManager

function InventoryManager.new(maxSlots: number): InventoryManager
	assert(maxSlots > 0, "maxSlots must be greater than 0")
	
	local self = setmetatable({
		maxSlots = maxSlots,
		items = {} :: {[string]: number},
	}, InventoryManager)
	
	return self
end

function InventoryManager.addItem(self: InventoryManager, itemId: string, qty: number): (boolean, string?)
	if qty <= 0 then
		return false, "Quantity must be greater than 0"
	end
	
	local currentCount = self.items[itemId] or 0
	local isNewItem = currentCount == 0
	local uniqueCount = 0
	
	for _ in pairs(self.items) do
		uniqueCount += 1
	end
	
	if isNewItem and uniqueCount >= self.maxSlots then
		return false, "Inventory full: max slots reached"
	end
	
	self.items[itemId] = currentCount + qty
	return true, nil
end

function InventoryManager.removeItem(self: InventoryManager, itemId: string, qty: number): boolean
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

function InventoryManager.getCount(self: InventoryManager, itemId: string): number
	return self.items[itemId] or 0
end

return InventoryManager
