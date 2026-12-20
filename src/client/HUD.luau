local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Effects = require(script.Parent:WaitForChild("Effects"))
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("InfiniteRising")
local Config = require(shared:WaitForChild("Config"))
local state = shared:WaitForChild("Round")
local remote = shared:WaitForChild("LobbyAction")
local Shop = require(script.Parent:WaitForChild("Shop"))
local GuiService = game:GetService("GuiService")
local input = game:GetService("UserInputService")

local HUD = {}
local white = Color3.fromRGB(243, 249, 255)
local muted = Color3.fromRGB(175, 198, 226)
local cyan = Color3.fromRGB(87, 231, 255)
local amber = Color3.fromRGB(255, 164, 92)
local red = Color3.fromRGB(255, 93, 65)
local ink = Color3.fromRGB(11, 20, 38)

local screen = Instance.new("ScreenGui")
screen.Name = "ClimbHUD"
screen.ResetOnSpawn = false
screen.ScreenInsets = Enum.ScreenInsets.CoreUISafeInsets
screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screen.Parent = player:WaitForChild("PlayerGui")

local function frame(parent, name, size, position, color)
	local box = Instance.new("Frame")
	box.Name = name
	box.BorderSizePixel = 0
	box.Size = size
	box.Position = position
	box.BackgroundColor3 = color or ink
	box.BackgroundTransparency = if color then 0 else 1
	box.Parent = parent
	return box
end

local canvas = frame(screen, "Canvas", UDim2.fromScale(1, 1), UDim2.new())
local scale = Instance.new("UIScale", canvas)

local function roundCorners(box, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = box
end

local function panel(name, width, height, position, anchor)
	local box = frame(canvas, name, UDim2.fromOffset(width, height), position, white)
	box.AnchorPoint = anchor
	box.BackgroundTransparency = 0.08
	box.Visible = false
	roundCorners(box, 14)
	local gradient = Instance.new("UIGradient")
	gradient.Color = ColorSequence.new(Color3.fromRGB(25, 45, 76), ink)
	gradient.Rotation = 55
	gradient.Parent = box
	local border = Instance.new("UIStroke")
	border.Color = Color3.fromRGB(102, 150, 203)
	border.Transparency = 0.55
	border.Parent = box
	local opening = Instance.new("UIScale", box)
	box:GetPropertyChangedSignal("Visible"):Connect(function()
		if box.Visible then
			opening.Scale = 0.94
			Effects.transition(opening, 0.22, { Scale = 1 })
		end
	end)
	return box
end

local function label(parent, name, x, y, width, height, fontSize, color, alignment)
	local text = Instance.new("TextLabel")
	text.Name = name
	text.Position = UDim2.fromOffset(x, y)
	text.Size = UDim2.fromOffset(width, height)
	text.BackgroundTransparency = 1
	text.Text = ""
	text.TextSize = fontSize
	text.Font = Enum.Font.GothamBold
	text.TextColor3 = color
	text.TextXAlignment = alignment or Enum.TextXAlignment.Center
	text.TextTruncate = Enum.TextTruncate.AtEnd
	text.Parent = parent
	return text
end

local function button(parent, title, x, y, width)
	local control = Instance.new("TextButton")
	control.Name = title
	control.Size = UDim2.fromOffset(width, 40)
	control.Position = UDim2.fromOffset(x, y)
	control.Font = Enum.Font.GothamBold
	control.TextSize = 16
	control.TextColor3 = ink
	control.BackgroundColor3 = cyan
	control.Text = title
	control.Parent = parent
	roundCorners(control, 9)
	return control
end

local function timer(seconds)
	return string.format("%d:%02d", math.floor(seconds / 60), seconds % 60)
end

local function meters(height)
	return string.format("%.1f m", height)
end

local left = Enum.TextXAlignment.Left
local right = Enum.TextXAlignment.Right
local centered = Vector2.new(0.5, 0.5)
local top = Vector2.new(0.5, 0)
local lobby = panel("Lobby", 434, 174, UDim2.new(0.5, 0, 0, 10), top)
local nextRound = label(lobby, "Timer", 10, 7, 414, 30, 22, white)
local tip = label(lobby, "Tip", 9, 37, 416, 21, 14, cyan)
local personal = label(lobby, "Personal", 8, 61, 418, 20, 15, white)
local storage = label(lobby, "Storage", 17, 83, 190, 22, 14, muted, left)
local wallet = label(lobby, "Wallet", 212, 83, 205, 22, 15, amber, right)
HUD.music = button(canvas, "Music on", 12, 150, 112)
HUD.music.BackgroundColor3 = muted
HUD.music.TextSize = 14
HUD.rankings = button(lobby, "Rankings", 12, 113, 132)
HUD.mode = button(lobby, "Daily", 151, 113, 132)
HUD.shop = button(lobby, "Shop", 290, 113, 132)
HUD.shop.BackgroundColor3 = amber

local stats = panel("Height", 204, 129, UDim2.fromOffset(12, 12), Vector2.zero)
local biomeName = label(stats, "Biome", 15, 8, 177, 22, 14, cyan, left)
local height = label(stats, "Meters", 14, 29, 180, 44, 35, white, left)
local peak = label(stats, "Peak", 15, 77, 177, 19, 15, muted, left)
local best = label(stats, "Best", 15, 99, 177, 19, 15, cyan, left)
local banner = panel("Milestone", 204, 34, UDim2.fromOffset(12, 150), Vector2.zero)
local achievement = label(banner, "Caption", 6, 0, 192, 34, 15, white)
local round = panel("Round", 180, 42, UDim2.new(1, -12, 0, 12), Vector2.new(1, 0))
local alive = label(round, "Alive", 10, 0, 87, 42, 15, cyan)
local clock = label(round, "Time", 96, 0, 74, 42, 19, white)

local gauge = panel("Distance", 92, 178, UDim2.new(1, -12, 0.47, 0), Vector2.new(1, 0.5))
local gap = label(gauge, "Gap", 0, 6, 92, 21, 15, white)
local track = frame(gauge, "Track", UDim2.fromOffset(6, 106), UDim2.fromOffset(43, 35), Color3.fromRGB(70, 91, 126))
local safety = frame(track, "Margin", UDim2.fromScale(1, 1), UDim2.new(), cyan)
local melt = frame(track, "Lava", UDim2.fromOffset(26, 5), UDim2.fromScale(0.5, 1), red)
melt.AnchorPoint = centered
local marker = frame(track, "Climber", UDim2.fromOffset(15, 15), UDim2.fromScale(0.5, 0), white)
marker.AnchorPoint = centered
local markerCorner = Instance.new("UICorner", marker)
markerCorner.CornerRadius = UDim.new(1, 0)
local lavaLabel = label(gauge, "Caption", 0, 148, 92, 22, 14, amber)
lavaLabel.Text = "LAVA"

local countdown = label(canvas, "Countdown", -110, -44, 220, 88, 64, white)
countdown.Position = UDim2.new(0.5, -110, 0.33, -44)
countdown.TextStrokeColor3 = ink
countdown.TextStrokeTransparency = 0.16
local lastNumber = ""
local function showNumber(number)
	if lastNumber == number then
		return
	end
	lastNumber = number
	countdown.Text = number
	if number ~= "" then
		countdown.TextSize = 80
		Effects.transition(countdown, 0.28, { TextSize = 64 })
	end
end

local out = panel("Elimination", 340, 222, UDim2.fromScale(0.5, 0.4), centered)
local message = label(out, "Headline", 10, 11, 320, 31, 23, white)
local score = label(out, "Score", 10, 45, 320, 24, 16, cyan)
local remaining = label(out, "Remaining", 10, 74, 320, 22, 15, muted)
HUD.watch = button(out, "Spectate", 10, 110, 155)
HUD.outRankings = button(out, "Rankings", 175, 110, 155)
HUD.outRankings.BackgroundColor3 = muted
HUD.outMode = button(out, "Daily", 10, 165, 155)
HUD.outShop = button(out, "Shop", 175, 165, 155)
HUD.outShop.BackgroundColor3 = amber
local spectating = panel("Watching", 362, 96, UDim2.new(0.5, 0, 1, -12), Vector2.new(0.5, 1))
local name = label(spectating, "Player", 6, 4, 350, 29, 16, white)
HUD.previous = button(spectating, "Previous", 10, 36, 110)
HUD.next = button(spectating, "Next", 126, 36, 110)
HUD.exit = button(spectating, "Lobby", 242, 36, 110)
HUD.exit.BackgroundColor3 = muted

local board = panel("Rankings", 442, 360, UDim2.fromScale(0.5, 0.5), centered)
local boardTitle = label(board, "Title", 12, 8, 418, 32, 21, white)
local boardInfo = label(board, "Info", 12, 38, 418, 23, 14, muted)
HUD.switchBoard = button(board, "Global", 14, 297, 201)
HUD.closeBoard = button(board, "Close", 227, 297, 201)
HUD.closeBoard.BackgroundColor3 = muted

local shop = panel("Shop", 442, 360, UDim2.fromScale(0.5, 0.5), centered)
HUD.closeShop = button(shop, "Close", 14, 301, 414)
local firstItem = Shop.mount(shop, label, button, remote, HUD.closeShop)

function HUD.toggleShop()
	if shop.Visible then
		shop.Visible = false
		return true
	end
	if not lobby.Visible and not out.Visible then
		return false
	end
	lobby.Visible = false
	out.Visible = false
	shop.Visible = true
	if input.PreferredInput == Enum.PreferredInput.Gamepad then
		GuiService.SelectedObject = firstItem
	end
	return true
end

function HUD.changeMode()
	if not lobby.Visible and not out.Visible then
		return false
	end
	local daily = player:GetAttribute("Preference") == "Daily"
	remote:FireServer("Mode", if daily then "Classic" else "Daily")
	return true
end

HUD.mode.Activated:Connect(HUD.changeMode)
HUD.outMode.Activated:Connect(HUD.changeMode)
HUD.shop.Activated:Connect(HUD.toggleShop)
HUD.outShop.Activated:Connect(HUD.toggleShop)
HUD.closeShop.Activated:Connect(HUD.toggleShop)

local function resize()
	local size = screen.AbsoluteSize
	local factor = math.clamp(math.min(size.X / 466, size.Y / 384), 0.4, 1.15)
	scale.Scale = factor
	canvas.Size = UDim2.fromScale(1 / factor, 1 / factor)
	local compact = size.Y < 525 or size.X < 600
	stats.Size = UDim2.fromOffset(204, if compact then 102 else 129)
	height.Position = UDim2.fromOffset(14, if compact then 19 else 29)
	height.TextSize = if compact then 27 else 35
	peak.Position = UDim2.fromOffset(15, if compact then 58 else 77)
	best.Position = UDim2.fromOffset(15, if compact then 78 else 99)
	gauge.Size = UDim2.fromOffset(92, if compact then 116 else 178)
	gauge.Position = if compact then UDim2.new(1, -12, 0, 122) else UDim2.new(1, -12, 0.47, 0)
	track.Size = UDim2.fromOffset(6, if compact then 44 else 106)
	lavaLabel.Position = UDim2.fromOffset(0, if compact then 86 else 148)
	spectating.Position = if size.X < size.Y then UDim2.fromScale(0.5, 0.74) else UDim2.new(0.5, 0, 1, -12)
	local buttonHeight = math.clamp(42 / factor, 40, 52)
	banner.Position = UDim2.fromOffset(12, stats.Size.Y.Offset + 28 + buttonHeight)
	for _, control in { HUD.previous, HUD.next, HUD.exit, HUD.watch, HUD.rankings, HUD.music,
		HUD.outRankings, HUD.switchBoard, HUD.closeBoard, HUD.closeShop, HUD.mode, HUD.outMode, HUD.shop, HUD.outShop } do
		control.Size = UDim2.fromOffset(control.Size.X.Offset, buttonHeight)
	end
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()

local results = panel("Results", 442, 360, UDim2.fromScale(0.5, 0.5), centered)
local winner = label(results, "Winner", 10, 10, 422, 34, 22, white)
local notice = label(results, "Summary", 10, 45, 422, 22, 15, cyan)
local nextStart = label(results, "Timer", 10, 325, 422, 25, 16, muted)
local rows = Instance.new("ScrollingFrame")
rows.BackgroundTransparency = 1
rows.BorderSizePixel = 0
rows.Position = UDim2.fromOffset(14, 75)
rows.Size = UDim2.fromOffset(414, 240)
rows.ScrollBarThickness = 4
rows.Parent = results

local standings = rows:Clone()
standings.Position = UDim2.fromOffset(14, 66)
standings.Size = UDim2.fromOffset(414, 220)
standings.Parent = board
local category = "Server"
local nextCategory = { Server = "World", World = "Daily", Daily = "Server" }
local titles = { Server = "Server", World = "Global", Daily = "Daily" }

local function drawBoard()
	if not board.Visible then
		return
	end
	local global = category ~= "Server"
	local status = shared:GetAttribute(category .. "Status")
	local data = HttpService:JSONDecode(shared:GetAttribute(category .. "Scores") or "[]")
	local localDaily = category == "Daily" and #data == 0
		and (status == "Offline" or player:GetAttribute("DataStatus") == "Session")
	if localDaily then
		for _, row in HttpService:JSONDecode(shared:GetAttribute("ServerScores") or "[]") do
			if (row.daily or 0) > 0 then
				table.insert(data, { name = row.name, height = row.daily })
			end
		end
		table.sort(data, function(a, b)
			return a.height > b.height
		end)
	end
	boardTitle.Text = titles[category] .. " bests"
	HUD.switchBoard.Text = titles[nextCategory[category]]
	standings:ClearAllChildren()
	standings.CanvasSize = UDim2.fromOffset(0, #data * 22)
	if localDaily then
		boardInfo.Text = if #data > 0 then "Today on this server" else "No daily climbs on this server yet"
	elseif global then
		if status == "Offline" or status == "Loading" and player:GetAttribute("DataStatus") == "Session" then
			boardInfo.Text = if #data > 0 then "Last available scores" else "Global rankings unavailable"
		elseif status ~= "Ready" then
			boardInfo.Text = "Loading global rankings…"
		else
			local subtitle = if category == "Daily" then "Today worldwide   /   Resets at 00:00 UTC" else "Highest recorded climbs"
			boardInfo.Text = if #data > 0 then subtitle else "No records yet"
		end
	else
		boardInfo.Text = if #data > 0 then "Games played   /   Wins   /   Personal best" else "Loading players…"
	end
	for rank, item in data do
		local color = if item.name == player.Name then cyan else white
		local y = (rank - 1) * 22
		label(standings, "Rank", 0, y, 26, 22, 14, muted).Text = tostring(rank)
		label(standings, "Name", 32, y, if global then 264 else 165, 22, 14, color, left).Text = item.name
		if not global then
			label(standings, "Played", 199, y, 50, 22, 14, muted, right).Text = tostring(item.played)
			label(standings, "Wins", 251, y, 46, 22, 14, muted, right).Text = tostring(item.wins)
		end
		label(standings, "Best", 301, y, 98, 22, 15, color, right).Text = meters(item.height)
	end
end

function HUD.openBoard()
	if not board.Visible and not lobby.Visible and not out.Visible then
		return false
	end
	category = if board.Visible then nextCategory[category] else "Server"
	board.Visible = true
	lobby.Visible = false
	out.Visible = false
	standings.CanvasPosition = Vector2.zero
	drawBoard()
	return true
end

function HUD.dismissBoard()
	local visible = board.Visible or shop.Visible
	board.Visible = false
	shop.Visible = false
	return visible
end

HUD.rankings.Activated:Connect(HUD.openBoard)
HUD.outRankings.Activated:Connect(HUD.openBoard)
HUD.switchBoard.Activated:Connect(HUD.openBoard)
HUD.closeBoard.Activated:Connect(HUD.dismissBoard)
for _, key in { "ServerScores", "WorldScores", "WorldStatus", "DailyScores", "DailyStatus" } do
	shared:GetAttributeChangedSignal(key):Connect(drawBoard)
end

local function bestFor(subject)
	local daily = state:GetAttribute("Mode") == "Daily"
	return subject:GetAttribute(if daily then "DailyBest" else "Best") or 0
end

local function showResults()
	local data = HttpService:JSONDecode(state:GetAttribute("Results") or "[]")
	rows:ClearAllChildren()
	rows.CanvasPosition = Vector2.zero
	rows.CanvasSize = UDim2.fromOffset(0, #data * 20)
	local first = data[1]
	winner.Text = if first and first.height > 0 then first.name .. " wins!" else "Round over"
	notice.Text = "Highest climbs"
	for rank, item in data do
		local self = item.name == player.Name
		local color = if self then cyan else white
		local y = (rank - 1) * 20
		label(rows, "Rank", 0, y, 34, 20, 14, muted).Text = tostring(rank)
		label(rows, "Name", 40, y, 213, 20, 15, color, left).Text = item.name
		label(rows, "PB", 252, y, 56, 20, 13, amber).Text = if item.record then "BEST" else ""
		label(rows, "Score", 311, y, 88, 20, 15, color, right).Text = meters(item.height)
		if self then
			local record = if state:GetAttribute("Mode") == "Daily" then "Daily best" else "Best"
			local best = math.max(item.height, bestFor(player))
			notice.Text = string.format("%s   %s     +%d Rise Coins", record, meters(best), item.coins or 0)
		end
	end
	if player:GetAttribute("Status") == "Invalid" then
		notice.Text = "Run unranked"
	end
end

state:GetAttributeChangedSignal("Results"):Connect(function()
	if results.Visible then
		showResults()
	end
end)

local function lavaDistance(subject)
	if not subject then
		return math.huge
	end
	local lava = (state:GetAttribute("LavaY") or Config.Tower.BaseY) - Config.Tower.BaseY
	return math.max(0, (subject:GetAttribute("Height") or 0) - lava / Config.StudsPerMeter)
end

local highestStage
local recordShown = false
local messageUntil = 0
local function updateBanner(subject, biome, stage)
	if subject ~= player then
		highestStage = nil
		recordShown = false
		banner.Visible = false
		messageUntil = 0
		return
	end
	local text
	if highestStage and stage > highestStage then
		text = string.format("%d m  %s", (stage - 1) * Config.BiomeMeters, biome.Name)
	elseif not recordShown and player:GetAttribute("Record") and bestFor(player) > 0 then
		text = if state:GetAttribute("Mode") == "Daily" then "New daily best!" else "New personal best!"
		recordShown = true
	end
	highestStage = math.max(highestStage or 1, stage)
	if text then
		achievement.Text = text
		achievement.TextColor3 = biome.Accent
		messageUntil = os.clock() + 2.4
	end
	banner.Visible = os.clock() < messageUntil
end

local function updateStats(subject, biome, stage, seconds, distance, danger)
	local current = subject:GetAttribute("Height") or 0
	local high = subject:GetAttribute("Peak") or 0
	local record = math.max(high, bestFor(subject))
	local margin = math.clamp(distance / 25, 0, 1)
	local accent = if danger then amber else biome.Accent
	biomeName.Text = string.format("%02d  %s", stage, string.upper(biome.Name))
	biomeName.TextColor3 = biome.Accent
	height.Text = meters(math.max(0, current))
	peak.Text = "Peak     " .. meters(high)
	local prefix = if state:GetAttribute("Mode") == "Daily" then "Daily   " else "Best     "
	best.Text = prefix .. meters(record)
	alive.Text = string.format("%d ALIVE", state:GetAttribute("Alive") or 0)
	clock.Text = timer(seconds)
	gap.Text = meters(distance)
	gap.TextColor3 = accent
	lavaLabel.Text = if danger then "LAVA!" else "LAVA"
	lavaLabel.TextColor3 = if danger then red else amber
	gauge.UIStroke.Color = if danger then red else muted
	safety.Size = UDim2.fromScale(1, margin)
	safety.BackgroundColor3 = accent
	melt.Position = UDim2.fromScale(0.5, margin)
end

function HUD.render(phase, subject, seconds)
	if (player:GetAttribute("EliminationEndsAt") or 0) > workspace:GetServerTimeNow() then
		phase = "Elimination"
		subject = nil
	end
	local playing = phase == "Climb" or phase == "Countdown"
	local watching = subject and subject ~= player
	local distance = lavaDistance(subject)
	local biome, danger, stage = Effects.update(playing, subject, distance)
	updateBanner(subject, biome, stage)
	if subject or phase == "Results" or phase == "Elimination" then
		board.Visible = false
		shop.Visible = false
	end
	local free = not board.Visible and not shop.Visible
	lobby.Visible = free and (phase == "Lobby" or phase == "Waiting")
	out.Visible = free and playing and not subject
	stats.Visible = playing and subject ~= nil
	HUD.music.Visible = lobby.Visible or stats.Visible or out.Visible
	if lobby.Visible then
		HUD.music.Position = UDim2.new(0.5, -56, 0, 192)
	elseif out.Visible then
		HUD.music.Position = UDim2.new(0.5, -56, 0.4, 120)
	elseif stats.Visible then
		HUD.music.Position = UDim2.fromOffset(12, stats.Size.Y.Offset + 21)
	end
	round.Visible = stats.Visible
	gauge.Visible = stats.Visible
	spectating.Visible = watching == true
	if phase == "Results" and not results.Visible then
		showResults()
	end
	results.Visible = phase == "Results"
	local number = ""
	if lobby.Visible or out.Visible then
		local switch = if player:GetAttribute("Preference") == "Daily" then "Pick Classic" else "Pick Daily"
		local prefix = if input.PreferredInput == Enum.PreferredInput.Gamepad then "L1  " else ""
		HUD.mode.Text = prefix .. switch
		HUD.outMode.Text = HUD.mode.Text
	end
	if lobby.Visible then
		local mode = state:GetAttribute("NextMode") or "Classic"
		nextRound.Text = if phase == "Waiting" then "Getting ready" else mode .. " in " .. seconds .. "s"
		wallet.Text = (player:GetAttribute("Coins") or 0) .. " Rise Coins"
		local status = player:GetAttribute("DataStatus") or "Loading"
		local loading = status == "Loading"
		personal.Text = if loading then "Loading stats…" else string.format("Best  %.1f m     Games  %d     Wins  %d",
			player:GetAttribute("Best") or 0, player:GetAttribute("Played") or 0, player:GetAttribute("Wins") or 0)
		storage.Text = if status == "Session" then "Session only" elseif status == "Pending" then "Save pending"
			elseif status == "Ready" then "Saving enabled" else ""
		storage.TextColor3 = if status == "Ready" then muted else amber
		local dailyBest = player:GetAttribute("DailyBest") or 0
		if dailyBest < Config.Rewards.DailyMeters then
			tip.Text = string.format("Daily   /   Reach %d m for +%d Rise Coins", Config.Rewards.DailyMeters, Config.Rewards.DailyBonus)
		else
			tip.Text = "Daily complete    /    " .. meters(dailyBest) .. "    /    Resets at 00:00 UTC"
		end
	elseif results.Visible then
		nextStart.Text = "Next climb in " .. (seconds + Config.Round.Intermission) .. "s"
	elseif out.Visible then
		local status = player:GetAttribute("Status")
		local high = player:GetAttribute("Peak") or 0
		local personal = math.max(bestFor(player), high)
		if status == "Out" then
			message.Text = if player:GetAttribute("Record") then "New best!" else "Climb over"
			score.Text = "Peak   " .. meters(high) .. "    /    Best   " .. meters(personal)
		elseif status == "Invalid" then
			message.Text = "Run unranked"
			score.Text = "Movement outside the course"
		else
			message.Text = "Climb in progress"
			score.Text = "You’re in the next round."
		end
		remaining.Text = "Time limit   " .. timer(if phase == "Countdown" then Config.Round.Duration else seconds)
	elseif stats.Visible then
		local timeLeft = if phase == "Countdown" then Config.Round.Duration else seconds
		updateStats(subject, biome, stage, timeLeft, distance, danger)
		if watching then
			name.Text = "Watching   " .. subject.Name
			local canSwitch = (state:GetAttribute("Alive") or 0) > 1
			HUD.previous.Visible = canSwitch
			HUD.next.Visible = canSwitch
			HUD.exit.Position = UDim2.fromOffset(if canSwitch then 242 else 126, 36)
		end
		if phase == "Countdown" then
			number = tostring(math.max(1, seconds))
		elseif seconds > Config.Round.Duration - 1 then
			number = "GO!"
		end
	end
	showNumber(number)
end

return HUD
