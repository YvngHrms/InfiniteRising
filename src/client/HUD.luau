local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("InfiniteRising")
local Config = require(shared:WaitForChild("Config"))
local state = shared:WaitForChild("Round")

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
local function resize()
	local size = screen.AbsoluteSize
	local factor = math.clamp(math.min(size.X / 520, size.Y / 390), 0.4, 1.15)
	scale.Scale = factor
	canvas.Size = UDim2.fromScale(1 / factor, 1 / factor)
end
screen:GetPropertyChangedSignal("AbsoluteSize"):Connect(resize)
resize()

local function roundCorners(box, radius)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, radius)
	corner.Parent = box
end

local function panel(name, width, height, position, anchor)
	local box = frame(canvas, name, UDim2.fromOffset(width, height), position, ink)
	box.AnchorPoint = anchor
	box.BackgroundTransparency = 0.08
	box.Visible = false
	roundCorners(box, 14)
	local border = Instance.new("UIStroke")
	border.Color = Color3.fromRGB(102, 150, 203)
	border.Transparency = 0.55
	border.Parent = box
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
local lobby = panel("Lobby", 330, 72, UDim2.new(0.5, 0, 0, 10), top)
local nextRound = label(lobby, "Timer", 10, 7, 310, 32, 23, white)
local tip = label(lobby, "Tip", 10, 39, 310, 23, 15, cyan)
tip.Text = "Climb higher than the lava."

local stats = panel("Height", 204, 129, UDim2.fromOffset(12, 12), Vector2.zero)
local biomeName = label(stats, "Biome", 15, 8, 177, 22, 14, cyan, left)
local height = label(stats, "Meters", 14, 29, 180, 44, 35, white, left)
local peak = label(stats, "Peak", 15, 77, 177, 19, 15, muted, left)
local best = label(stats, "Best", 15, 99, 177, 19, 15, cyan, left)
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
label(gauge, "Caption", 0, 148, 92, 22, 14, amber).Text = "LAVA"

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
		TweenService:Create(countdown, TweenInfo.new(0.28), { TextSize = 64 }):Play()
	end
end

local out = panel("Elimination", 340, 170, UDim2.fromScale(0.5, 0.35), centered)
local message = label(out, "Headline", 10, 11, 320, 31, 23, white)
local score = label(out, "Score", 10, 45, 320, 24, 16, cyan)
local remaining = label(out, "Remaining", 10, 74, 320, 22, 15, muted)
HUD.watch = button(out, "Spectate", 70, 113, 200)
local spectating = panel("Watching", 300, 85, UDim2.new(0.5, 0, 1, -12), Vector2.new(0.5, 1))
local name = label(spectating, "Player", 6, 4, 288, 29, 15, white)
HUD.next = button(spectating, "Next", 10, 35, 136)
HUD.exit = button(spectating, "Lobby", 154, 35, 136)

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
			local prefix = if item.record then "New personal best!   " else "Your climb   "
			notice.Text = prefix .. meters(item.height) .. "    /    Best   " .. meters(player:GetAttribute("Best") or 0)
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

local function updateStats(subject, biome, seconds)
	local current = subject:GetAttribute("Height") or 0
	local high = subject:GetAttribute("Peak") or 0
	local record = math.max(high, subject:GetAttribute("Best") or 0)
	local lava = (state:GetAttribute("LavaY") or Config.Tower.BaseY) - Config.Tower.BaseY
	local distance = math.max(0, current - lava / Config.StudsPerMeter)
	local margin = math.clamp(distance / 25, 0, 1)
	local danger = distance * Config.StudsPerMeter < Config.Lava.WarningDistance
	local accent = if danger then amber else biome.Accent
	biomeName.Text = string.upper(biome.Name)
	biomeName.TextColor3 = biome.Accent
	height.Text = meters(math.max(0, current))
	peak.Text = "Peak     " .. meters(high)
	best.Text = "Best     " .. meters(record)
	alive.Text = string.format("%d ALIVE", state:GetAttribute("Alive") or 0)
	clock.Text = timer(seconds)
	gap.Text = meters(distance)
	gap.TextColor3 = accent
	safety.Size = UDim2.fromScale(1, margin)
	safety.BackgroundColor3 = accent
	melt.Position = UDim2.fromScale(0.5, margin)
end

function HUD.render(phase, subject, biome, seconds)
	local playing = phase == "Climb" or phase == "Countdown"
	local watching = subject and subject ~= player
	lobby.Visible = phase == "Lobby" or phase == "Waiting"
	out.Visible = playing and not subject
	stats.Visible = playing and subject ~= nil
	round.Visible = stats.Visible
	gauge.Visible = stats.Visible
	spectating.Visible = watching == true
	if phase == "Results" and not results.Visible then
		showResults()
	end
	results.Visible = phase == "Results"
	local number = ""
	if lobby.Visible then
		nextRound.Text = if phase == "Waiting" then "Getting ready" else "Next climb in " .. seconds .. "s"
	elseif results.Visible then
		nextStart.Text = "Next climb in " .. (seconds + Config.Round.Intermission) .. "s"
	elseif out.Visible then
		local status = player:GetAttribute("Status")
		local high = player:GetAttribute("Peak") or 0
		local personal = math.max(player:GetAttribute("Best") or 0, high)
		if status == "Out" then
			message.Text = if player:GetAttribute("Record") then "New personal best!" else "Climb over"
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
		updateStats(subject, biome, if phase == "Countdown" then Config.Round.Duration else seconds)
		if watching then
			name.Text = "Watching   " .. subject.Name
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
