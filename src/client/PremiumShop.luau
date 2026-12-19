local MarketplaceService = game:GetService("MarketplaceService")
local player = game:GetService("Players").LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("InfiniteRising")
local settings = require(shared:WaitForChild("Config")).Monetization

local PremiumShop = {}
local white = Color3.fromRGB(243, 249, 255)
local muted = Color3.fromRGB(175, 198, 226)
local gold = Color3.fromRGB(255, 207, 113)
local keys = { "Comet", "Shatter", "Prism", "Eclipse", "CoinPack" }
local descriptions = {
	Comet = "Sparkling trail",
	Shatter = "Elimination burst",
	Prism = "Trail + aura",
	Eclipse = "Trail + aura + burst",
	CoinPack = "For cosmetic styles only",
}

local function getOffer(key)
	if not settings.Enabled or game.GameId ~= settings.UniverseId then
		return nil
	end
	local item = if key == "CoinPack" then settings.CoinPack else settings.Passes[key]
	local approved = shared:GetAttribute("Offer_" .. key)
	return if approved and approved == item.Id then approved else nil
end

function PremiumShop.mount(panel, styles, label, button, remote, close)
	local page = Instance.new("Frame")
	page.Name = "Showcase"
	page.BackgroundTransparency = 1
	page.Size = styles.Size
	page.Visible = false
	page.Parent = panel
	local title = label(page, "Title", 18, 8, 205, 32, 20, white, Enum.TextXAlignment.Left)
	local balance = label(page, "Balance", 220, 8, 204, 32, 17, gold, Enum.TextXAlignment.Right)
	local hint = label(page, "Hint", 12, 39, 418, 20, 14, muted)
	local toggle = button(panel, "Showcase", 14, 301, 201)
	toggle.Name = "SwitchPage"
	local rows = {}
	local prices = {}
	local promptAfter = 0

	local function refresh()
		local preview = shared:GetAttribute("StylePreview") == true
		local count = 0
		title.Text = if preview then "Studio showcase" else "Robux shop"
		hint.Text = if preview then "Try a style for this session. Free in Studio." else "Passes unlock cosmetic styles."
		balance.Text = (player:GetAttribute("Coins") or 0) .. " Rise Coins"
		for _, key in keys do
			local row = rows[key]
			local isPack = key == "CoinPack"
			local owned = player:GetAttribute("Access_" .. key)
			local visible = (preview and not isPack) or owned == true or getOffer(key) ~= nil
			row.box.Visible = visible
			if not visible then
				continue
			end
			row.box.Position = UDim2.fromOffset(0, 65 + count * 47)
			count += 1
			local control = row.control
			control.Active = true
			if player:GetAttribute("PassStyle") == key then
				control.Text = "Remove"
			elseif preview or owned then
				control.Text = if preview then "Try on" else "Equip"
			elseif not isPack and owned == nil then
				control.Text = "Check access"
			elseif player:GetAttribute("DataStatus") ~= "Ready" then
				control.Text = "Save required"
				control.Active = false
			elseif prices[key] then
				control.Text = prices[key] .. " Robux"
			else
				control.Text = if prices[key] == false then "Unavailable" else "Loading…"
				control.Active = false
			end
			control.BackgroundColor3 = if control.Active then row.color else muted
		end
		toggle.Visible = count > 0
		if count == 0 then
			page.Visible = false
		end
		styles.Visible = not page.Visible
		toggle.Text = if page.Visible then "Styles" elseif preview then "Showcase" else "Robux"
		close.Position = UDim2.fromOffset(if toggle.Visible then 227 else 14, 301)
		close.Size = UDim2.fromOffset(if toggle.Visible then 201 else 414, close.Size.Y.Offset)
	end

	local function loadPrice(key)
		local id = getOffer(key)
		if not id or not page.Visible or prices[key] ~= nil then
			return
		end
		local infoType = if key == "CoinPack" then Enum.InfoType.Product else Enum.InfoType.GamePass
		local ok, info = pcall(function()
			return MarketplaceService:GetProductInfoAsync(id, infoType)
		end)
		if page.Visible and id == getOffer(key) then
			local price = ok and info and info.IsForSale and info.PriceInRobux
			prices[key] = if type(price) == "number" and price > 0 then price else false
			refresh()
		end
	end

	local function selectOffer(key)
		if not panel.Visible or not page.Visible or not rows[key].box.Visible then
			return
		end
		if key ~= "CoinPack" and (shared:GetAttribute("StylePreview") or player:GetAttribute("Access_" .. key) ~= false) then
			remote:FireServer("Style", key)
			return
		end
		local id = getOffer(key)
		if not id or not prices[key] or player:GetAttribute("DataStatus") ~= "Ready" or os.clock() < promptAfter then
			return
		end
		promptAfter = os.clock() + 2
		local ok = pcall(function()
			if key == "CoinPack" then
				MarketplaceService:PromptProductPurchase(player, id)
			else
				MarketplaceService:PromptGamePassPurchase(player, id)
			end
		end)
		if not ok then
			hint.Text = "Purchase unavailable. Try again later."
		end
	end

	for _, key in keys do
		local item = settings.Passes[key]
		local name = if item then item.Name else settings.CoinPack.Amount .. " Rise Coins"
		local color = if item then item.Color else gold
		local box = Instance.new("Frame")
		box.Name = key
		box.BackgroundTransparency = 1
		box.Size = UDim2.fromOffset(442, 45)
		box.Parent = page
		label(box, "Name", 18, 0, 230, 22, 17, white, Enum.TextXAlignment.Left).Text = name
		label(box, "Effect", 18, 22, 230, 18, 14, color, Enum.TextXAlignment.Left).Text = descriptions[key]
		local control = button(box, "Select", 255, 0, 169)
		rows[key] = { box = box, control = control, color = color }
		control.Activated:Connect(function()
			selectOffer(key)
		end)
		player:GetAttributeChangedSignal("Access_" .. key):Connect(refresh)
		shared:GetAttributeChangedSignal("Offer_" .. key):Connect(function()
			prices[key] = nil
			refresh()
			loadPrice(key)
		end)
	end
	for _, attribute in { "Coins", "PassStyle", "DataStatus" } do
		player:GetAttributeChangedSignal(attribute):Connect(refresh)
	end
	shared:GetAttributeChangedSignal("StylePreview"):Connect(refresh)
	toggle.Activated:Connect(function()
		page.Visible = not page.Visible
		refresh()
		if page.Visible then
			for _, key in keys do
				task.spawn(loadPrice, key)
			end
		end
	end)
	panel:GetPropertyChangedSignal("Visible"):Connect(function()
		if not panel.Visible then
			page.Visible = false
			table.clear(prices)
		end
		refresh()
	end)
	refresh()
end

return PremiumShop
