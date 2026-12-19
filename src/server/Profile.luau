-- Heights are stored as integer tenths of a game meter, including the ordered index.
local Config = require(game.ReplicatedStorage.InfiniteRising.Config)
local Profile = {}
local maxReceipts = 16

local function natural(value)
	return type(value) == "number" and value >= 0 and value < 2 ^ 53 and value % 1 == 0
end

local function validCounts(row)
	return type(row) == "table" and natural(row.played) and natural(row.wins) and row.wins <= row.played
end

local function upgrade(profile)
	profile.version = 2
	profile.day, profile.dailyBest, profile.coins = 0, 0, 0
	profile.owned, profile.equipped = {}, "None"
	return profile
end

function Profile.read(value)
	if value == nil then
		return upgrade({ best = 0, played = 0, wins = 0, receipts = {} })
	end
	if not validCounts(value) or (value.version ~= 1 and value.version ~= 2) or not natural(value.best) then
		return nil
	end
	if type(value.receipts) ~= "table" or #value.receipts > maxReceipts then
		return nil
	end
	for index, receipt in value.receipts do
		if not natural(index) or index < 1 or index > #value.receipts
			or not validCounts(receipt) or type(receipt.id) ~= "string"
			or (receipt.earned ~= nil and not natural(receipt.earned)) then
			return nil
		end
	end
	if value.version == 1 then
		return upgrade(table.clone(value))
	end
	if not natural(value.coins) or not natural(value.day) or not natural(value.dailyBest)
		or type(value.owned) ~= "table" or type(value.equipped) ~= "string" then
		return nil
	end
	for id, owned in value.owned do
		if type(id) ~= "string" or owned ~= true then
			return nil
		end
	end
	if value.equipped ~= "None" and not value.owned[value.equipped] then
		return nil
	end
	if value.purchases ~= nil and type(value.purchases) ~= "table" then
		return nil
	end
	return value
end

local function applyOrder(result, order)
	if order.action == "Remove" then
		result.equipped = "None"
		return
	end
	local id = order.id
	local item = Config.Cosmetics[id]
	if not item then
		return
	end
	if order.action == "Buy" and not result.owned[id] and result.coins >= item.Price then
		result.coins -= item.Price
		result.owned = table.clone(result.owned)
		result.owned[id] = true
	end
	if result.owned[id] then
		result.equipped = id
	end
end

function Profile.merge(current, session, order, purchase)
	local saved = Profile.read(current)
	if not saved then
		return nil
	end
	-- Each server sends cumulative counters for this visit. A retried UpdateAsync
	-- only adds the part that was not already acknowledged for this session.
	local result = table.clone(saved)
	local receipts = table.clone(saved.receipts)
	local played, wins, earned = 0, 0, 0
	for index, receipt in receipts do
		if receipt.id == session.id then
			played, wins = receipt.played, receipt.wins
			earned = receipt.earned or 0
			table.remove(receipts, index)
			break
		end
	end
	result.best = math.max(saved.best, session.best)
	result.played += math.max(0, session.played - played)
	result.wins += math.max(0, session.wins - wins)
	result.coins += math.max(0, session.earned - earned)
	if session.day > result.day then
		result.day, result.dailyBest = session.day, 0
	end
	if session.day == result.day then
		local goal = Config.Rewards.DailyMeters * 10
		if result.dailyBest < goal and session.dailyBest >= goal then
			result.coins += Config.Rewards.DailyBonus
		end
		result.dailyBest = math.max(result.dailyBest, session.dailyBest)
	end
	-- Debit and ownership are committed together against the latest balance.
	if order then
		applyOrder(result, order)
	end
	-- Purchase IDs must outlive the rolling counters used for gameplay sessions.
	-- One atomic write records both the product and its credit.
	if purchase then
		local purchases = result.purchases or {}
		local previous = purchases[purchase.id]
		if previous == nil then
			result.purchases = table.clone(purchases)
			result.purchases[purchase.id] = purchase.product
			result.coins += purchase.amount
		elseif previous ~= purchase.product then
			return nil
		end
	end
	table.insert(receipts, {
		id = session.id,
		played = math.max(played, session.played),
		wins = math.max(wins, session.wins),
		earned = math.max(earned, session.earned),
	})
	if #receipts > maxReceipts then
		table.remove(receipts, 1)
	end
	result.receipts = receipts
	return result
end

function Profile.reward(entry, won)
	local rewards = Config.Rewards
	if entry.peak < rewards.MinimumMeters then
		return 0
	end
	local amount = rewards.Participation + math.floor(entry.peak / rewards.MetersPerCoin)
	if entry.peak > entry.previousBest then
		amount += rewards.PersonalBest
	end
	if won then
		amount += rewards.Win
	end
	return amount
end

return Profile
