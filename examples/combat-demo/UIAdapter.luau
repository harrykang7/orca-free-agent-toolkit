--!strict
local UIAdapter = {}

function UIAdapter.formatDamageText(damage: number, isCrit: boolean): string
	if isCrit then
		return "CRIT! " .. tostring(damage) .. "!"
	end
	return tostring(damage)
end

function UIAdapter.createDamageLabel(parent: Instance, damage: number, isCrit: boolean): TextLabel
	local label = Instance.new("TextLabel")
	label.Name = "DamageLabel"
	label.Text = UIAdapter.formatDamageText(damage, isCrit)
	label.Size = UDim2.fromScale(0.5, 0.1)
	label.Position = UDim2.fromScale(0.5, 0.5)
	label.AnchorPoint = Vector2.new(0.5, 0.5)
	label.BackgroundTransparency = 1
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.TextColor3 = if isCrit then Color3.fromRGB(255, 170, 0) else Color3.fromRGB(255, 255, 255)
	label.Parent = parent
	return label
end

return UIAdapter
