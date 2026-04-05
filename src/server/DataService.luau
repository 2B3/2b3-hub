--[=[
   DataService
   -----------
   Provide the player data managment.
   
   COMPROMISES:
		. Provide a optimized data managment.
		. Not mix build database with live.
		. Secure and efficient.
]=]

--// Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

--// Constants
local API_DISABLED_MESSAGE = "Can't use roblox api services - enable in experience settings."
local LIVE_NAMESPACE_IN_STUDIO_MESSAGE = "Can't use live datastorage namesspace in studio."
local FAILED_LOAD_DATA_MESSAGE = "Profile load fail - Please rejoin."
local SESSION_ENDED_MESSAGE = "Profile session end - Please rejoin."
local INVALID_NAMESPACE_MESSAGE = "Invalid DATA_NAMESPACE."

local DATA_NAMESPACE: DataNamespace = "dev_build_v1"

--// Requires
local gameHasApiServices = require(ReplicatedStorage.Shared.Utils.gameHasApiServices)
local ProfileTemplate = require(ReplicatedStorage.Shared.Const.ProfileTemplate)
local ProfileStore = require(ServerStorage.ServerPackages.ProfileStore)

--// Constructors
local playerStore = ProfileStore.New(DATA_NAMESPACE, ProfileTemplate)

--// Types
type Profile = typeof(playerStore:StartSessionAsync())
type DataNamespace = "live" | string

--// Variables
local DataService = {}
DataService.Profiles = {} :: { [Player]: Profile }

--// Private methods

-- assert but if the value does not exist, kick the player provided.
local function isValidNamespace(value: string): boolean
	return value == "live" or value:match("^dev_build_v%d+$") ~= nil
end

local function exception(value: any, player: Player, message: string?)
	if value then
		return
	end

	player:Kick((player.Parent ~= Players and FAILED_LOAD_DATA_MESSAGE) or message)
end

local function onSessionEnd(player: Player)
	DataService.Profiles[player] = nil
	player:Kick(SESSION_ENDED_MESSAGE)
end

local function onPlayerAdded(player: Player)
	local profile = playerStore:StartSessionAsync(tostring(player.UserId), {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	exception(profile, player)

	--[[ General Data Protection Regulation.
            https://gdpr-info.eu/
   ]]
	profile:AddUserId(player.UserId)

	-- Fill missing values from PROFILE_TEMPLATE.
	profile:Reconcile()

	profile.OnSessionEnd:Connect(function()
		onSessionEnd(player)
	end)

	-- The player has left before the profile session started.
	if player.Parent ~= Players then
		profile:EndSession()
	end

	DataService.Profiles[player] = profile
	player:SetAttribute("DataLoaded", true)
end

local function onPlayerRemoving(player: Player)
	local profile = DataService.Profiles[player]

	if profile then
		profile:EndSession()
	end
end

--// Public methods
function DataService:GetData(player: Player)
	if DataService.Profiles[player] then
		return DataService.Profiles[player].Data
	end

	player:GetAttributeChangedSignal("DataLoaded"):Wait()
	return DataService.Profiles[player].Data
end

function DataService:SendMessage(userId: string, message: { Perform: string, Data: { any } })
	if not userId or typeof(userId) ~= "string" then
		warn("[DataService]: UserId is not a string.")
		return
	end

	if not message or typeof(message) ~= "table" then
		warn("[DataService]: message is not a table.")
		return
	end

	playerStore:MessageAsync(userId, message)
end

function DataService:ListenMessage(player: Player, resolve: (message: { Perform: string, Data: { any } }) -> boolean)
	local playerProfile = self.Profiles[player]

	if not playerProfile then
		warn("[DataService]: player data is not loaded or does not exist.")
		return
	end

	playerProfile:MessageHandler(function(message, processed)
		if resolve(message) then
			processed()
		end
	end)
end

function DataService:Init()
	-- Check if roblox api services(datastore) is enabled.
	assert(gameHasApiServices(), API_DISABLED_MESSAGE)

	-- Check if the namespace is valid, can be dev_build_v<number> or live.
	assert(isValidNamespace(DATA_NAMESPACE), INVALID_NAMESPACE_MESSAGE)

	-- Detects if you are using the live database for building.
	assert(not (RunService:IsStudio() and DATA_NAMESPACE == "live"), LIVE_NAMESPACE_IN_STUDIO_MESSAGE)

	-- In case Players have joined the server earlier than this script ran.
	for _, player in Players:GetPlayers() do
		task.spawn(onPlayerAdded, player)
	end

	Players.PlayerRemoving:Connect(onPlayerRemoving)
	Players.PlayerAdded:Connect(onPlayerAdded)
end

return DataService
