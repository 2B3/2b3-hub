return function()
	local DataStoreService = game:GetService("DataStoreService")
	local RunService = game:GetService("RunService")

	local IsStudio = RunService:IsStudio()

	local api_services_enabled = true
	local has_internet = true

	if IsStudio == true then
		local status, message = pcall(function()
			-- This will error if current instance has no Studio API access:
			DataStoreService:GetDataStore("____PS"):SetAsync("____PS", os.time())
		end)
		local no_internet_access = status == false and string.find(message, "ConnectFail", 1, true) ~= nil
		if no_internet_access == true then
			has_internet = false
		end
		if
			status == false
			and (
				string.find(message, "403", 1, true) ~= nil -- Cannot write to DataStore from studio if API access is not enabled
				or string.find(message, "must publish", 1, true) ~= nil -- Game must be published to access live keys
				or no_internet_access == true
			)
		then -- No internet access
			api_services_enabled = false
		end
	end

	assert(has_internet, "Server has not internet access.")

	return api_services_enabled
end
