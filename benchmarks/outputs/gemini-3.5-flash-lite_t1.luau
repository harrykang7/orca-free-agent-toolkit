--!strict

export type InventoryManager = typeof(InventoryManager.new(0))

type InventoryData = {
	[string]: number
}

type SlotData = {
	[string]: boolean
}

local InventoryManager = {}
InventoryManager.__index = InventoryManager

function InventoryManager.new(maxSlots: number)
	local self = setmetatable({}, InventoryManager)
	self._items: InventoryData = {}
	self._slots: SlotData = {}
	self._maxSlots: number = maxSlots
	self._usedSlots: number = 0
	return self
end

function InventoryManager.addItem(self: InventoryManager, itemId: string, qty: number): (boolean, string?)
	if qty <= 0 then
		return false, "Quantity must be greater than zero"
	end

	local items: InventoryData = (self :: any)._items
	local slots: SlotData = (self :: any)._slots

	if items[itemId] then
		items[itemId] += qty
		return true, nil
	end

	if (self :: any)._usedSlots >= (self :: any)._maxSlots then
		return false, "Inventory is full"
	end

	items[itemId] = qty
	slots[itemId] = true
	(self :: any)._usedSlots += 1

	return true, nil
end

function InventoryManager.removeItem(self: InventoryManager, itemId: string, qty: number): boolean
	if qty <= 0 then
		return false
	end

	local items: InventoryData = (self :: any)._items
	local currentQty = items[itemId]

	if not currentQty or currentQty < qty then
		return false
	end

	items[itemId] = currentQty - qty

	if items[itemId] == 0 then
		items[itemId] = nil
		(self :: any)._slots[itemId] = nil
		(self :: any)._usedSlots -= 1
	end

	return true
end

function InventoryManager.getCount(self: InventoryManager, itemId: string): number
	local items: InventoryData = (self :: any)._items
	return items[itemId] or 0
end

return InventoryManager
