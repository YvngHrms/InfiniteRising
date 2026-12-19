local DataStoreService = game:GetService("DataStoreService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")
local shared = game.ReplicatedStorage.InfiniteRising
local Config = require(shared.Config)
local settings = Config.Data
local Profile = require(script.Parent.Profile)
local Rankings = require(script.Parent.Rankings)

local DataService = {}
local profiles = {}
local store, heights, dailyHeights
local scope = if RunService:IsStudio() then "Studio" else "Live"
local day = 0
local closing = false
local requestType = Enum.DataStoreRequestType
local read = { requestType.StandardRead }
local write = { requestType.StandardRead, requestType.StandardWrite }
local ordered = { requestType.OrderedRead, requestType.OrderedWrite }
local list = { requestType.OrderedList }

local function request(budgets, action)
	local problem
	for attempt = 1, settings.Attempts do
		local ok, value = pcall(function()
			for _, budget in budgets do
				if DataStoreService:GetRequestBudgetForRequestType(budget) < 1 then
					error("DataStore budget exhausted")
				end
			end
			return action()
		end)
		if ok then
			return true, value
		end
		problem = value
		if attempt < settings.Attempts then
			task.wait(2 ^ (attempt - 1))
		end
	end
	return false, problem
end

local function publish(profile)
	if profile.leaving then
		return
	end
	local player = profile.player
	-- Include rounds completed while the last save was in flight.
	local current = Profile.merge(profile.saved, profile.session)
	player:SetAttribute("Best", current.best / 10)
	player:SetAttribute("DailyBest", if current.day == day then current.dailyBest / 10 else 0)
	player:SetAttribute("Played", current.played)
	player:SetAttribute("Wins", current.wins)
	player:SetAttribute("Coins", current.coins)
	for id in Config.Cosmetics do
		player:SetAttribute("Owns_" .. id, current.owned[id] == true)
	end
	-- Pass access is verified separately and never restored from profile data.
	player:SetAttribute("Equipped", if Config.Cosmetics[current.equipped] then current.equipped else "None")
	player:SetAttribute("DataStatus", profile.status)
	Rankings.updateServer()
end

local function saveProfile(profile)
	local snapshot = table.clone(profile.session)
	local order = profile.order
	local purchase = profile.purchase
	profile.dirty = false
	local ok, value = request(write, function()
		return store:UpdateAsync(profile.key, function(old, keyInfo)
			local updated = Profile.merge(old, snapshot, order, purchase)
			if not updated then
				return nil
			end
			return updated, { profile.player.UserId }, if keyInfo then keyInfo:GetMetadata() else nil
		end)
	end)
	if ok and value then
		profile.saved = value
		profile.status = "Ready"
	elseif ok then
		profile.status = "Session"
		profile.persistent = false
		warn("[Infinite Rising] Unsupported saved data. Writes disabled for " .. profile.key)
	else
		profile.dirty = true
		profile.status = "Pending"
		warn("[Infinite Rising] Save pending for " .. profile.key, value)
	end
	if purchase then
		profile.purchase = nil
		purchase.granted = ok and value ~= nil and value.purchases ~= nil
			and value.purchases[purchase.id] == purchase.product
	end
	if order then
		profile.order = nil
		local expected = if order.action == "Remove" then "None" else order.id
		local confirmed = ok and value and value.equipped == expected
		if confirmed then
			profile.player:SetAttribute("PassStyle", nil)
		end
		profile.player:SetAttribute("ShopStatus", if confirmed then "" else "Could not confirm. Try again.")
	end
	publish(profile)
end

local function syncHeight(profile, index, best)
	local ok, problem = request(ordered, function()
		return index:UpdateAsync(profile.key, function(old)
			if old == nil or best > old then
				return best
			end
			return nil
		end)
	end)
	if not ok then
		warn("[Infinite Rising] Record sync pending for " .. profile.key, problem)
	end
	return ok
end

local function syncRecords(profile)
	local saved = profile.saved
	if heights and saved.best > profile.indexed and syncHeight(profile, heights, saved.best) then
		profile.indexed = saved.best
	end
	if dailyHeights and saved.day == day and saved.dailyBest > 0
		and (profile.indexDay ~= day or saved.dailyBest > profile.indexDaily)
		and syncHeight(profile, dailyHeights, saved.dailyBest) then
		profile.indexDay, profile.indexDaily = saved.day, saved.dailyBest
	end
end

local function flush(profile)
	if not profile.persistent then
		if profile.leaving then
			profiles[profile.player] = nil
		end
		return
	end
	if profile.busy then
		profile.again = true
		return
	end
	profile.busy = true
	task.spawn(function()
		repeat
			profile.again = false
			if profile.dirty then
				saveProfile(profile)
			end
			-- Only index records acknowledged by the primary store.
			if profile.persistent then
				syncRecords(profile)
			end
		until not profile.again or not profile.persistent
		profile.busy = false
		if profile.leaving then
			profiles[profile.player] = nil
		end
	end)
end

function DataService.load(player)
	if profiles[player] or closing then
		return
	end
	local profile = {
		player = player, key = tostring(player.UserId), status = "Loading",
		indexed = 0, indexDay = 0, indexDaily = 0,
		session = {
			id = HttpService:GenerateGUID(false), played = 0, wins = 0, best = 0,
			day = 0, dailyBest = 0, earned = 0,
		},
	}
	profiles[player] = profile
	player:SetAttribute("DataStatus", "Loading")
	if store and player.UserId > 0 then
		local ok, value = request(read, function()
			local options = Instance.new("DataStoreGetOptions")
			options.UseCache = false
			return store:GetAsync(profile.key, options)
		end)
		if profile.leaving then
			return
		end
		local saved = ok and Profile.read(value)
		if saved then
			profile.saved = saved
			profile.persistent = true
		else
			warn("[Infinite Rising] Session only. Load failed for " .. profile.key,
				if ok then "Unrecognized profile" else value)
		end
	end
	profile.status = if profile.persistent then "Ready" else "Session"
	publish(profile)
end

-- Called exclusively from ProcessReceipt. Serialize with round and shop saves.
function DataService.grantPurchase(player, purchaseId, productId, amount)
	local deadline = os.clock() + 20
	local profile = profiles[player]
	while (not profile or profile.status == "Loading" or profile.purchase) and os.clock() < deadline do
		if closing or not player.Parent or (profile and profile.leaving) then
			return false
		end
		task.wait(0.1)
		profile = profiles[player]
	end
	if not profile or not profile.persistent or profile.leaving or closing or profile.purchase then
		return false
	end
	local purchase = { id = purchaseId, product = productId, amount = amount }
	profile.purchase = purchase
	profile.dirty = true
	flush(profile)
	while purchase.granted == nil and profile.persistent and os.clock() < deadline do
		task.wait(0.1)
	end
	return purchase.granted == true
end

function DataService.shop(player, action, id)
	local profile = profiles[player]
	local item = Config.Cosmetics[id]
	if not profile or profile.leaving or profile.status == "Loading" or profile.order or not item then
		return
	end
	local current = Profile.merge(profile.saved, profile.session)
	if action == "Buy" then
		if current.owned[id] or current.coins < item.Price then
			return
		end
	elseif action == "Equip" then
		if not current.owned[id] then
			return
		end
		if current.equipped == id then
			player:SetAttribute("PassStyle", nil)
			return
		end
	elseif action ~= "Remove" or current.equipped ~= id then
		return
	end
	local order = { action = action, id = id }
	if profile.persistent then
		profile.order = order
		profile.dirty = true
		player:SetAttribute("ShopStatus", "Saving…")
		flush(profile)
	else
		profile.saved = Profile.merge(profile.saved, profile.session, order)
		player:SetAttribute("PassStyle", nil)
		player:SetAttribute("ShopStatus", "")
		publish(profile)
	end
end

function DataService.beginRun(entry)
	local profile = profiles[entry.player]
	if not profile or profile.leaving or profile.entry == entry then
		return
	end
	profile.entry = entry
	profile.session.played += 1
	profile.dirty = true
	entry.started = true
	publish(profile)
end

local function recordPeak(profile)
	local entry = profile.entry
	if entry and not entry.invalid and not entry.suspectSince then
		local score = math.round(entry.peak * 10)
		if entry.day then
			if profile.session.day ~= entry.day then
				profile.session.day, profile.session.dailyBest = entry.day, 0
			end
			profile.session.dailyBest = math.max(profile.session.dailyBest, score)
			profile.dirty = true
		elseif score > profile.session.best then
			profile.session.best = score
			profile.dirty = true
		end
	end
end

function DataService.finishRun(entry, won)
	local profile = profiles[entry.player]
	if not profile or profile.leaving or profile.entry ~= entry then
		return
	end
	local previousCoins = entry.player:GetAttribute("Coins") or 0
	recordPeak(profile)
	if not entry.invalid and not entry.suspectSince then
		if won and entry.peak > 0 then
			profile.session.wins += 1
		end
		profile.session.earned += Profile.reward(entry, won)
		profile.dirty = true
	end
	profile.entry = nil
	publish(profile)
	entry.coins = entry.player:GetAttribute("Coins") - previousCoins
	flush(profile)
end

function DataService.remove(player)
	local profile = profiles[player]
	if not profile or profile.leaving then
		return
	end
	profile.leaving = true
	player:SetAttribute("DataStatus", "Leaving")
	Rankings.updateServer()
	recordPeak(profile)
	flush(profile)
end

-- A round keeps its UTC date even if midnight arrives during the climb.
function DataService.rotateDay()
	local today = tonumber(os.date("!%Y%m%d"))
	if today == day then
		return day
	end
	day = today
	shared:SetAttribute("Day", day)
	shared:SetAttribute("DailyScores", nil)
	dailyHeights = nil
	if store then
		local ok, result = pcall(function()
			return DataStoreService:GetOrderedDataStore(settings.DailyBest, scope .. "_" .. day)
		end)
		if ok then
			dailyHeights = result
		else
			warn("[Infinite Rising] Daily index unavailable", result)
		end
	end
	shared:SetAttribute("DailyStatus", if dailyHeights then "Loading" else "Offline")
	for _, profile in profiles do
		if profile.status ~= "Loading" then
			publish(profile)
		end
	end
	return day
end

local function refresh(index, category)
	if not index then
		return
	end
	local ok, page = request(list, function()
		return index:GetSortedAsync(false, settings.WorldSize):GetCurrentPage()
	end)
	if category == "Daily" and index ~= dailyHeights then
		return
	end
	if ok then
		Rankings.updateWorld(page, category)
	else
		shared:SetAttribute(category .. "Status", "Offline")
		warn("[Infinite Rising] Rankings unavailable", page)
	end
end

local function maintenance()
	local nextSave = os.clock() + settings.Autosave
	local nextRefresh = 0
	while not closing do
		local now = os.clock()
		local online = false
		for _, profile in profiles do
			if profile.persistent and not profile.leaving then
				online = true
				if now >= nextSave then
					flush(profile)
				end
			end
		end
		if now >= nextSave then
			nextSave = now + settings.Autosave
		end
		if online and now >= nextRefresh then
			nextRefresh = now + settings.WorldRefresh
			refresh(heights, "World")
			refresh(dailyHeights, "Daily")
		end
		task.wait(2)
	end
end

function DataService.start()
	if game.GameId > 0 then
		local ok, problem = pcall(function()
			store = DataStoreService:GetDataStore(settings.Profiles, scope)
		end)
		if not ok then
			warn("[Infinite Rising] DataStore unavailable", problem)
		end
	end
	shared:SetAttribute("WorldStatus", "Offline")
	if store then
		local ok, problem = pcall(function()
			heights = DataStoreService:GetOrderedDataStore(settings.WorldBest, scope)
		end)
		if ok then
			shared:SetAttribute("WorldStatus", "Loading")
		else
			warn("[Infinite Rising] World index unavailable", problem)
		end
	else
		warn("[Infinite Rising] Session only. DataStore unavailable. Progress resets on exit.")
	end
	DataService.rotateDay()
	if store then
		task.spawn(maintenance)
	end
	game:BindToClose(function()
		closing = true
		for player in profiles do
			DataService.remove(player)
		end
		local deadline = os.clock() + 25
		while next(profiles) and os.clock() < deadline do
			task.wait(0.1)
		end
		if next(profiles) then
			warn("[Infinite Rising] Shutdown with saves still pending")
		end
	end)
end

return DataService
