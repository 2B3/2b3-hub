local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LeaderstatsService = require(script.Parent.LeaderstatsService)
local DataService = require(script.Parent.DataService)

local PlayerDataService = {}

local function toHMS(s)
	return string.format("%02i:%02i:%02i", s / 60 ^ 2, s / 60 % 60, s % 60)
end

local function onPlayerAdded(player: Player)
	local playerData = DataService:GetData(player)
	local timePlayedStat = LeaderstatsService:Create(player, "Time Played", toHMS(playerData.TimePlayed))

	local timeElapsed = playerData.TimePlayed
	local conn = RunService.Heartbeat:Connect(function(deltaTime)
		timeElapsed += deltaTime

		timePlayedStat:Set(toHMS(playerData.TimePlayed))
		playerData.TimePlayed = math.abs(timeElapsed)
	end)

	player.Destroying:Once(function()
		conn:Disconnect()
		conn = nil
	end)
end

function PlayerDataService:Start()
	for _, player in Players:GetChildren() do
		onPlayerAdded(player)
	end

	Players.PlayerAdded:Connect(onPlayerAdded)
end

return PlayerDataService
