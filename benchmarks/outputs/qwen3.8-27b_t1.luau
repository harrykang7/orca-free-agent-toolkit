--!strict

export type InventoryManager = {
	new: (maxSlots: number) -> InventoryManager,
	addItem: (self: InventoryManager, itemId: string, qty: number) -> (boolean, string?),
	removeItem: (self: InventoryManager, itemId: string, qty: number) -> boolean,
	getCount: (self: InventoryManager, itemId: string) -> number,
}

local InventoryManager = {}
InventoryManager.__index = InventoryManager

function InventoryManager.new(maxSlots: number): InventoryManager
	local self = setmetatable({}, InventoryManager)
	self.maxSlots = maxSlots
	self.items = {} :: { [string]: number }
	return self
end

function InventoryManager.addItem(self: InventoryManager, itemId: string, qty: number): (boolean, string?)
	if qty <= 0 then
		return false, "Quantity must be greater than 0"
	end

	if self.items[itemId] == nil then
		local currentSlots = 0
		for _ in self.items do
			currentSlots += 1
		end
		if currentSlots >= self.maxSlots then
			return false, "Inventory is full"
		end
	end

	self.items[itemId] = (self.items[itemId] or 0) + qty
	return true, nil
end

function InventoryManager.removeItem(self: InventoryManager, itemId: string, qty: number): boolean
	local current = self.items[itemId]
	if current == nil or current < qty then
		return false
	end

	local remaining = current - qty
	if remaining == 0 then
		self.items[itemId] = nil
	else
		self.items[itemId] = remaining
	end

	return true
end

function InventoryManager.getCount(self: InventoryManager, itemId: string): number
	return self.items[itemId] or 0
end

return InventoryManager
