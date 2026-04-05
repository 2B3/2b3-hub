local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local packages = ReplicatedStorage.Packages

local InboxController = require(StarterPlayer.StarterPlayerScripts.Client.InboxController)
local MenuScroll = require(ReplicatedStorage.Components.Elements.MenuScroll)
local Payment = require(ReplicatedStorage.Components.Elements.Payment)
local Menu = require(ReplicatedStorage.Components.Elements.Menu)
local Separetor = require(ReplicatedStorage.Components.Elements.Separetor)
local React = require(packages.React)

local e = React.createElement

export type InboxProps = {
	OnExitClick: (() -> ())?,
	Shown: boolean,
}

local function Inbox(props: InboxProps)
	local inbox = InboxController.Inbox

	local children = {
		Layout = e("UIListLayout", {
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 5),
		}),

		Padding = e("UIPadding", {
			PaddingBottom = UDim.new(0, 5),
			PaddingTop = UDim.new(0, 5),
		}),

		RecivedSeparator = e(Separetor, {
			Name = "Recived",
			LayoutOrder = 1,
		}),

		SuccessSeparator = e(Separetor, {
			Name = "Success",
			LayoutOrder = #inbox * 2 + 1,
		}),
	}

	for i, payment in ipairs(inbox) do
		children["Payment " .. payment.ProductId] = e(Payment, {
			Requested = payment.Requested,
			ProductId = payment.ProductId,
			Time = payment.Time,
			LayoutOrder = i * 2,
		})
	end

	return e(Menu, {
		Name = "Inbox",

		OnExitClick = props.OnExitClick,
		Shown = props.Shown,
	}, {
		Scroll = e(MenuScroll, {
			ScrollingDirection = Enum.ScrollingDirection.Y,
		}, children),
	})
end

return Inbox
