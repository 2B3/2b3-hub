local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Stat = require(ReplicatedStorage.Shared.Classes.Stat)

local LeaderstatsService = {}

function LeaderstatsService:Create(player: Player, name: string, value: number | string): Stat.Stat
	return Stat.new(player, name, value)
end

return LeaderstatsService
