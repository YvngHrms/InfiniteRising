local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local shared = game.ReplicatedStorage:WaitForChild("InfiniteRising")
local settings = require(shared:WaitForChild("Config")).Music
local round = shared:WaitForChild("Round")

local Music = {}

function Music.start(button)
	local audio = Instance.new("AudioPlayer")
	audio.Name = "Infinite Void"
	audio.Volume = 0
	audio.Looping = true
	audio.AutoLoad = true
	audio.Asset = settings.Asset
	local output = Instance.new("AudioDeviceOutput")
	output.Player = game:GetService("Players").LocalPlayer
	output.Parent = audio
	local wire = Instance.new("Wire")
	wire.SourceInstance = audio
	wire.TargetInstance = output
	wire.Parent = audio

	local muted = false
	local function update()
		local playing = round:GetAttribute("Phase") == "Climb"
		local volume = if playing then settings.ClimbVolume else settings.LobbyVolume
		button.Text = if muted then "Music off" else "Music on"
		TweenService:Create(audio, TweenInfo.new(0.35), { Volume = if muted then 0 else volume }):Play()
	end
	local function playWhenReady()
		if audio.IsReady and not audio.IsPlaying then
			audio:Play()
		end
	end
	button.Activated:Connect(function()
		muted = not muted
		update()
	end)
	round:GetAttributeChangedSignal("Phase"):Connect(update)
	audio:GetPropertyChangedSignal("IsReady"):Connect(playWhenReady)
	audio.Parent = SoundService
	playWhenReady()
	update()
end

return Music
