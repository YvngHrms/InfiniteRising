local player = game:GetService("Players").LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("InfiniteRising")
local Config = require(shared:WaitForChild("Config"))
local items = Config.Cosmetics
local PremiumShop = require(script.Parent:WaitForChild("PremiumShop"))

local Shop = {}
local white = Color3.fromRGB(243, 249, 255)
local muted = Color3.fromRGB(175, 198, 226)
local gold = Color3.fromRGB(255, 207, 113)

local function actionFor(id)
	if not player:GetAttribute("PassStyle") and player:GetAttribute("Equipped") == id then
		return "Remove"
	elseif player:GetAttribute("Owns_" .. id) then
		return "Equip"
	end
	return "Buy"
end

function Shop.mount(panel, label, button, remote, close)
	local page = Instance.new("Frame")
	page.Name = "Styles"
	page.Size = UDim2.new(1, 0, 0, 300)
	page.BackgroundTransparency = 1
	page.Parent = panel
	local title = label(page, "Title", 18, 8, 177, 32, 20, white, Enum.TextXAlignment.Left)
	title.Text = "Style shop"
	local balance = label(page, "Wallet", 192, 8, 232, 32, 18, gold, Enum.TextXAlignment.Right)
	local hint = label(page, "Hint", 12, 39, 418, 20, 14, muted)
	local ids = {}
	for id in items do
		table.insert(ids, id)
	end
	table.sort(ids, function(a, b)
		return items[a].Price < items[b].Price
	end)

	local controls = {}
	for index, id in ids do
		local item = items[id]
		local y = 65 + (index - 1) * 47
		local swatch = Instance.new("Frame")
		swatch.BorderSizePixel = 0
		swatch.Size = UDim2.fromOffset(7, 33)
		swatch.Position = UDim2.fromOffset(18, y + 3)
		swatch.BackgroundColor3 = Color3.new(1, 1, 1)
		swatch.Parent = page
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new(item.Color, item.EndColor or item.Color)
		gradient.Rotation = 90
		gradient.Parent = swatch
		label(page, id .. "Label", 36, y, 215, 23, 17, white, Enum.TextXAlignment.Left).Text = item.Name
		label(page, "Kind", 36, y + 21, 215, 17, 13, item.Color, Enum.TextXAlignment.Left).Text = item.Kind
		local control = button(page, id, 255, y, 169)
		controls[id] = control
		control.Activated:Connect(function()
			local action = actionFor(id)
			if action == "Buy" and (player:GetAttribute("Coins") or 0) < item.Price then
				hint.Text = "Earn more Rise Coins by climbing."
				return
			end
			remote:FireServer(action, id)
		end)
	end

	local function refresh()
		if not panel.Visible then
			return
		end
		local coins = player:GetAttribute("Coins") or 0
		balance.Text = coins .. " Rise Coins"
		local status = player:GetAttribute("ShopStatus") or ""
		hint.Text = if status == "" then "Buying equips the style immediately." else status
		for id, control in controls do
			local action = actionFor(id)
			local price = items[id].Price
			control.Text = if action == "Buy" then "Buy   " .. price else action
			control.BackgroundColor3 = if action == "Buy" and coins < price then muted else items[id].Color
		end
	end
	for _, key in { "Coins", "Equipped", "ShopStatus", "PassStyle" } do
		player:GetAttributeChangedSignal(key):Connect(refresh)
	end
	for _, id in ids do
		player:GetAttributeChangedSignal("Owns_" .. id):Connect(refresh)
	end
	panel:GetPropertyChangedSignal("Visible"):Connect(refresh)
	PremiumShop.mount(panel, page, label, button, remote, close)
	return controls[ids[1]]
end

return Shop
