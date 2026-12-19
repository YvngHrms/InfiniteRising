local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local shared = game.ReplicatedStorage.InfiniteRising
local settings = require(shared.Config).Monetization
local DataService = require(script.Parent.DataService)

local Commerce = {}
local preview = RunService:IsStudio() and game.GameId == 0
local live = not RunService:IsStudio() and game.GameId > 0 and game.GameId == settings.UniverseId
local passes = {}
local byId = {}
local product = settings.CoinPack

local function validId(id)
	return type(id) == "number" and id > 0 and id < 2 ^ 53 and id % 1 == 0
end

local function processReceipt(info)
	local pending = Enum.ProductPurchaseDecision.NotProcessedYet
	if not live or not validId(product.Id) or info.ProductId ~= product.Id
		or not validId(product.Amount) or not validId(info.PlayerId)
		or type(info.PurchaseId) ~= "string" or info.PurchaseId == "" then
		return pending
	end
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		return pending
	end
	local ok, granted = pcall(DataService.grantPurchase, player, info.PurchaseId, info.ProductId, product.Amount)
	if not ok then
		warn("[Infinite Rising] Receipt deferred", granted)
	end
	return if ok and granted then Enum.ProductPurchaseDecision.PurchaseGranted else pending
end

local function checkAccess(player, key)
	if preview then
		return settings.Passes[key] ~= nil
	end
	local id = passes[key]
	if not id then
		return false
	end
	local ok, owned = pcall(function()
		return MarketplaceService:UserOwnsGamePassAsync(player.UserId, id)
	end)
	if player.Parent ~= Players then
		return false
	end
	player:SetAttribute("Access_" .. key, if ok then owned else nil)
	if (not ok or not owned) and player:GetAttribute("PassStyle") == key then
		player:SetAttribute("PassStyle", nil)
	end
	return ok and owned == true
end

function Commerce.join(player)
	for key in passes do
		task.spawn(checkAccess, player, key)
	end
end

function Commerce.recheck(player)
	local current = player:GetAttribute("PassStyle")
	if current then
		task.spawn(checkAccess, player, current)
	end
end

function Commerce.selectStyle(player, key)
	if not settings.Passes[key] then
		return
	end
	if player:GetAttribute("PassStyle") == key then
		player:SetAttribute("PassStyle", nil)
	elseif checkAccess(player, key) and player.Parent == Players and player:GetAttribute("Status") ~= "Active" then
		player:SetAttribute("PassStyle", key)
	end
end

local function verifyOffer(key, id, infoType)
	local ok, info = pcall(function()
		return MarketplaceService:GetProductInfoAsync(id, infoType)
	end)
	if not ok or not info or not info.IsForSale then
		return
	end
	local creator = info.Creator
	if not creator or (creator.CreatorTargetId or creator.Id) ~= game.CreatorId
		or creator.CreatorType ~= game.CreatorType.Name then
		warn("[Infinite Rising] Offer creator mismatch", key)
		return
	end
	shared:SetAttribute("Offer_" .. key, id)
end

local function listCoinPack()
	local ok, found = pcall(function()
		local pages = MarketplaceService:GetDeveloperProductsAsync()
		while true do
			for _, entry in pages:GetCurrentPage() do
				if entry.ProductId == product.Id then
					return true
				end
			end
			if pages.IsFinished then
				return false
			end
			pages:AdvanceToNextPageAsync()
		end
	end)
	if ok and found then
		verifyOffer("CoinPack", product.Id, Enum.InfoType.Product)
	end
end

function Commerce.start()
	-- Unresolved purchases can arrive on join, even after sales have stopped.
	MarketplaceService.ProcessReceipt = processReceipt
	shared:SetAttribute("StylePreview", preview)
	if not live then
		return
	end
	local counts = {}
	for _, item in settings.Passes do
		if validId(item.Id) then
			counts[item.Id] = (counts[item.Id] or 0) + 1
		end
	end
	for key, item in settings.Passes do
		if validId(item.Id) and counts[item.Id] == 1 then
			passes[key] = item.Id
			byId[item.Id] = key
			if settings.Enabled then
				task.spawn(verifyOffer, key, item.Id, Enum.InfoType.GamePass)
			end
		end
	end
	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player, id, purchased)
		local key = byId[id]
		if key and purchased then
			checkAccess(player, key)
		end
	end)
	if settings.Enabled and validId(product.Id) and validId(product.Amount) then
		task.spawn(listCoinPack)
	end
end

return Commerce
