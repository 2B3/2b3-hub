export type Stat = {
	_Value: ValueBase,

	Set: (string | number) -> (),
	Get: () -> string | number,

	Changed: RBXScriptSignal,
}

local Stat = {}
Stat.__index = Stat

function createLeaderstats(player: Player): Folder
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"
	leaderstats.Parent = player

	return leaderstats
end

function Stat.new(player: Player, name: string, value: number | string): Stat
	local leaderstats = player:FindFirstChild("leaderstats") or createLeaderstats(player)

	local self = setmetatable({}, Stat)

	self._Value = Instance.new(typeof(value):gsub("^%l", string.upper) .. "Value")
	self._Value.Parent = leaderstats
	self._Value.Value = value
	self._Value.Name = name

	self.Changed = self._Value:GetPropertyChangedSignal("Value")

	return self
end

function Stat:Get()
	return self._Value.Value
end

function Stat:Set(value: number | string)
	self._Value.Value = value
end

return Stat
