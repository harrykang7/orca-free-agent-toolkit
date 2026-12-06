--!strict

local InventoryManager = {}
InventoryManager.__index = InventoryManager

function InventoryManager.new(maxSlots: number): { 
    addItem: (self: any, itemId: string, qty: number) -> (boolean, string?), 
    removeItem: (self: any, itemId: string, qty: number) -> boolean, 
    getCount: (self: any, itemId: string) -> number 
}
    local self_ = setmetatable({
        _maxSlots = maxSlots,
        _items = {} :: { [string]: number }
    }, InventoryManager)
    
    return self_
end

function InventoryManager.addItem(self: any, itemId: string, qty: number): (boolean, string?)
    if qty <= 0 then
        return false, "Quantity must be greater than 0"
    end
    
    local currentCount = self._items[itemId] or 0
    
    if currentCount > 0 then
        self._items[itemId] = currentCount + qty
        return true, nil
    end
    
    local currentSlotCount = 0
    for _ in pairs(self._items) do
        currentSlotCount += 1
    end
    
    if currentSlotCount >= self._maxSlots then
        return false, "Inventory is full"
    end
    
    self._items[itemId] = qty
    return true, nil
end

function InventoryManager.removeItem(self: any, itemId: string, qty: number): boolean
    local currentCount = self._items[itemId]
    
    if not currentCount then
        return false
    end
    
    if qty > currentCount then
        return false
    end
    
    local newCount = currentCount - qty
    
    if newCount == 0 then
        self._items[itemId] = nil
    else
        self._items[itemId] = newCount
    end
    
    return true
end

function InventoryManager.getCount(self: any, itemId: string): number
    return self._items[itemId] or 0
end

return InventoryManager
