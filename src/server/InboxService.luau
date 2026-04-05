local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local ProfileTemplate = require(ReplicatedStorage.Shared.Const.ProfileTemplate)
local Replica = require(ReplicatedStorage.Packages.Replica)
local DataService = require(script.Parent.DataService)

local token = Replica.Token("Inbox")

local InboxService = {}

InboxService.Replicas = {}

local function onChatted(player: Player, message: string)
	local userId, productId = string.match(message, "^/requestPay (%d+) (%d+)$")
	if not userId and not productId then
		return
	end

	local isValidProduct = pcall(function()
		MarketplaceService:GetProductInfoAsync(productId, Enum.InfoType.Product)
	end)

	local isValidUser = pcall(function()
		Players:GetNameFromUserIdAsync(userId)
	end)

	if not isValidUser or not isValidProduct then
		return
	end

	DataService:SendMessage(userId, {
		Perform = "RequestPayment",
		Data = {
			ProductId = tonumber(productId),
			Requested = player.UserId,
			Time = os.time(),
		},
	})

	print("[InboxService]: Send payment to " .. userId)
end

local function onPlayerAdded(player: Player)
	local replica = Replica.New({
		Token = token,
		Data = {
			Inbox = {
				Recived = {},
				AlreadyPay = {},
			} :: { ProfileTemplate.Payment },
		},
	})

	InboxService.Replicas[player] = replica

	local playerData = DataService:GetData(player)

	replica:Set({ "Inbox" }, playerData.PaymentRequest)

	DataService:ListenMessage(player, function(message)
		if message.Perform ~= "RequestPayment" then
			return
		end

		for _, payment in playerData.PaymentRequest do
			if payment.ProductId == message.Data.ProductId then
				warn("[InboxService]: Payment already sended, ignore duplicated.")
				return
			end
		end

		table.insert(playerData.PaymentRequest, message.Data)
		replica:TableInsert({ "Inbox", "Recived" }, message.Data)
		replica:Replicate()

		return true
	end)

	player.Chatted:Connect(function(message)
		onChatted(player, message)
	end)

	replica:Replicate()
end

function InboxService:SetupPayments()
	MarketplaceService.PromptProductPurchaseFinished:Connect(function(userId, productId, isPurchased)
		if not isPurchased then
			return
		end

		local player = Players:GetPlayerByUserId(userId)
		if not player then
			warn("[InboxService]: Player does not exist.")
			return
		end

		local playerData = DataService:GetData(player)

		local paymentPurchared = nil
		for _, recived in playerData.PaymentRequest.Recived do
			if recived.ProductId == productId then
				paymentPurchared = recived
				break
			end
		end

		local productInfo = MarketplaceService:GetProductInfoAsync(paymentPurchared.ProductId, Enum.InfoType.Product)

		if not paymentPurchared then
			warn("[InboxService]: Payment purchared does not exist.")
			return
		end

		table.remove(playerData.PaymentRequest.Recived, table.find(playerData.PaymentRequest.Recived, paymentPurchared))
		table.insert(playerData.PaymentRequest.AlreadyPay, paymentPurchared)
		print(`[InboxService]: {player.Name} pay {productInfo.Name} with productId {paymentPurchared.ProductId}.`)
	end)
end

function InboxService:Start()
	for _, player in Players:GetChildren() do
		onPlayerAdded(player)
	end

	self:SetupPayments()
	Players.PlayerAdded:Connect(onPlayerAdded)
end

return InboxService
