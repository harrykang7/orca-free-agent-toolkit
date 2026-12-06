--!strict
-- Shop UI creation with responsive layout

-- Creates a shop card GUI element
local function createShopCard(
	parent: Instance,
	item: { id: string, price: number, rarity: string },
	titleText: string,
	buyText: string
): Frame
	-- Create main frame with responsive scaling
	local card = Instance.new("Frame")
	card.Name = "ShopCard_" .. item.id
	card.Size = UDim2.fromScale(0.4, 0.15)
	card.Position = UDim2.fromScale(0.5, 0.5)
	card.AnchorPoint = Vector2.new(0.5, 0.5)
	card.Parent = parent

	-- Add aspect ratio constraint for responsive design
	local aspectRatio = Instance.new("UIAspectRatioConstraint")
	aspectRatio.AspectRatio = 16 / 9
	aspectRatio.Parent = card

	-- Add rounded corners
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	card.BorderSizePixel = 0
	corner.Parent = card

	-- Create item name label
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Name = "ItemName"
	nameLabel.Size = UDim2.new(1, -10, 0.6, 0)
	nameLabel.Position = UDim2.new(0, 5, 0, 5)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = titleText
	nameLabel.TextXAlignment = Enum.TextXAlignment.Left
	nameLabel.Font = Enum.Font.SourceSansBold
	nameLabel.TextSize = 14
	nameLabel.TextColor3 = Color3.new(1, 1, 1)
	nameLabel.Parent = card

	-- Create price label
	local priceLabel = Instance.new("TextLabel")
	priceLabel.Name = "PriceLabel"
	priceLabel.Size = UDim2.new(0.3, 0, 0.4, 0)
	priceLabel.Position = UDim2.new(0.7, 0, 0.3, 0)
	priceLabel.BackgroundTransparency = 1
	priceLabel.Text = tostring(item.price) .. " gold"
	priceLabel.Font = Enum.Font.SourceSans
	priceLabel.TextSize = 12
	priceLabel.TextColor3 = Color3.new(1, 0.9, 0.2)
	priceLabel.TextXAlignment = Enum.TextXAlignment.Center
	priceLabel.Parent = card

	-- Create buy button
	local buyButton = Instance.new("TextButton")
	buyButton.Name = "BuyButton"
	buyButton.Size = UDim2.new(0.25, 0, 0.8, 0)
	buyButton.Position = UDim2.new(0.7, 0, 0.1, 0)
	buyButton.BackgroundColor3 = Color3.new(0.2, 0.6, 0.2)
	buyButton.BorderSizePixel = 0
	buyButton.Text = buyText
	buyButton.Font = Enum.Font.SourceSans
	buyButton.TextSize = 12
	buyButton.TextColor3 = Color3.new(1, 1, 1)
	buyButton.TextXAlignment = Enum.TextXAlignment.Center

	-- Add button corner
	local buttonCorner = Instance.new("UICorner")
	buttonCorner.CornerRadius = UDim.new(0, 4)
	buttonCorner.Parent = buyButton

	buyButton.Parent = card

	-- Store item ID as attribute for reference
	card:SetAttribute("ItemId", item.id)
	card:SetAttribute("Rarity", item.rarity)

	return card
end

return {
	createShopCard = createShopCard,
}
