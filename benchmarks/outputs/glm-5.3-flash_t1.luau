--!strict

local InventoryManager = {}
InventoryManager.__index = InventoryManager

export type InventoryManager = {
	maxSlots: number,
	_items: { [string]: number },

	new: (maxSlots: number) -> InventoryManager,
	addItem: (self: InventoryManager, itemId: string, qty: number) -> (boolean, string?),
	removeItem: (self: InventoryManager, itemId: string, qty: number) -> boolean,
	getCount: (self: InventoryManager, itemId: string) -> number,
}
