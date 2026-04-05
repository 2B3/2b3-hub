local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Replica = require(ReplicatedStorage.Packages.Replica)

local InboxController = {}
InboxController.Inbox = {
	Recived = {},
	AlreadyPayment = {},
}

InboxController.Replica = Replica.OnNew("Inbox", function(replica)
	print("[InboxController]: Initial replica value", replica.Data.Inbox)

	InboxController.Inbox = replica.Data.Inbox

	replica:OnSet({ "Inbox" }, function(newInbox)
		InboxController.Inbox = newInbox
	end)

	replica:OnSet({ "Inbox", "Recived" }, function(value, index)
		table.insert(InboxController.Inbox.Recived, index, value)
	end)

	replica:OnSet({ "Inbox", "AlreadyPayment" }, function(value, index)
		table.insert(InboxController.Inbox.AlreadyPayment, index, value)
	end)
end)

function InboxController:Get()
	return InboxController.Inbox
end

function InboxController:Start()
	Replica.RequestData()
end

return InboxController
