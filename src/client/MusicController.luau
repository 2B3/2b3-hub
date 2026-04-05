local ReplicatedStorage = game:GetService("ReplicatedStorage")
local SoundService = game:GetService("SoundService")

local Musics = require(ReplicatedStorage.Shared.Const.Musics)

local musicPlayer = Instance.new("AudioPlayer")
musicPlayer.Parent = SoundService

local outputWire = Instance.new("Wire")
outputWire.TargetInstance = SoundService:WaitForChild("AudioDeviceOutput", 20)
outputWire.SourceInstance = musicPlayer
outputWire.Parent = SoundService

local MusicController = {}

function MusicController:GetRandomMusic()
	return Musics[math.random(1, #Musics)]
end

function MusicController:_LoopMusics()
	while true do
		local musicData = self:GetRandomMusic()
		print("[MusicController]: Now playing " .. musicData.Name .. ".")

		musicPlayer.PlaybackSpeed = musicData.PlaybackSpeed
		musicPlayer.Asset = "rbxassetid://" .. musicData.Id

		musicPlayer:Play()
		musicPlayer.Ended:Wait()
	end
end

function MusicController:Start()
	task.spawn(self._LoopMusics, self)
end

return MusicController
