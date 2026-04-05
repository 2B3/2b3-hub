local MarketplaceService = game:GetService("MarketplaceService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserService = game:GetService("UserService")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local formatTime = require(ReplicatedStorage.Shared.Utils.formatTime)
local ReactSpring = require(ReplicatedStorage.Packages.ReactSpring)
local React = require(ReplicatedStorage.Packages.React)

local e = React.createElement

local payGradient = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("41d39b")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("1ea58f")),
})

local paySuccessGradient = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("616161")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("3e3e3e")),
})

export type PaymentProps = {
	Requested: number,

	ProductId: number,
	Time: number,

	LayoutOrder: number?,
	AlreadyPay: boolean,

	OnClick: (() -> ())?,
}

local function Payment(props: PaymentProps)
	local paymentRef = React.createRef()

	local time, setTime = React.useState(formatTime(props.Time))
	local thumbnail, setThumbnail = React.useState(nil)
	local userInfo, setUserInfo = React.useState({})
	local loading, setLoading = React.useState(true)
	local product, setProduct = React.useState({})

	local hovering, setHovering = React.useState(false)
	local heldDown, setHeldDown = React.useState(false)

	React.useEffect(function()
		local cancelled = false

		task.spawn(function()
			local requestPrice = MarketplaceService:GetProductInfoAsync(props.ProductId, Enum.InfoType.Product)
			local info = UserService:GetUserInfosByUserIdsAsync({ props.Requested })[1]
			local thumb = Players:GetUserThumbnailAsync(
				props.Requested,
				Enum.ThumbnailType.HeadShot,
				Enum.ThumbnailSize.Size420x420
			)

			if cancelled then
				return
			end

			if requestPrice and requestPrice.PriceInRobux then
				setProduct(requestPrice)
			end

			setThumbnail(thumb)
			setUserInfo(info)
			setLoading(false)
		end)

		local timeConn = RunService.RenderStepped:Connect(function()
			setTime(function(prev)
				return formatTime(props.Time)
			end)
		end)

		return function()
			timeConn:Disconnect()
			timeConn = nil

			cancelled = true
		end
	end, {})

	local styles, api = ReactSpring.useSpring(function()
		return {
			padding = if loading then UDim.new() else UDim.new(0, 9),
			transparency = if loading then 1 else 0,
			scale = if loading then 0.8 else 1,

			config = {
				damping = 0.8,
				tension = 250,
				friction = 10,
				mass = 0.1,
			},
		}
	end)

	React.useEffect(function()
		api.start({
			to = {
				padding = if loading then UDim.new() else UDim.new(0, 9),
				transparency = if loading then 1 else 0,
				scale = if loading then 0.8 else 1,
			},
		})
	end, { loading })

	local buttonStyle, buttonApi = ReactSpring.useSpring(function()
		return {
			scale = if heldDown then 0.985 elseif hovering then 1.015 else 1,

			config = {
				damping = 0.8,
				tension = 250,
				friction = 10,
				mass = 0.1,
			},
		}
	end)

	React.useEffect(function()
		buttonApi.start({
			to = {
				scale = if heldDown then 0.975 elseif hovering then 1.015 else 1,
			},
		})
	end, { hovering, heldDown })

	return e("CanvasGroup", {
		BackgroundColor3 = Color3.fromHex("0c1c2a"),
		GroupTransparency = styles.transparency,
		Size = UDim2.fromScale(0.9, 0.375),
		LayoutOrder = props.LayoutOrder,
	}, {

		ref = paymentRef,

		Scale = e("UIScale", {
			Scale = styles.Scale,
		}),

		Stroke = e("UIStroke", {
			Color = Color3.fromHex("1f3749"),
			Transparency = styles.transparency,
		}),

		Aspect = e("UIAspectRatioConstraint", {
			AspectRatio = 3.066,
		}),

		Corner = e("UICorner", {
			CornerRadius = UDim.new(0.06),
		}),

		Padding = e("UIPadding", {
			PaddingBottom = styles.padding,
			PaddingRight = styles.padding,
			PaddingLeft = styles.padding,
			PaddingTop = styles.padding,
		}),

		PayButton = e("TextButton", {
			Position = UDim2.fromScale(0.5, 1),
			AnchorPoint = Vector2.new(0.5, 1),
			Size = UDim2.fromScale(1, 0.315),

			Interactable = not props.AlreadyPay,
			Text = "",

			[React.Event.MouseEnter] = function()
				setHovering(true)
			end,

			[React.Event.MouseLeave] = function()
				setHovering(false)
				setHeldDown(false)
			end,

			[React.Event.MouseButton1Down] = function()
				setHeldDown(true)
			end,

			[React.Event.MouseButton1Up] = function()
				setHeldDown(false)
			end,

			[React.Event.Activated] = function()
				MarketplaceService:PromptProductPurchase(Players.LocalPlayer, props.ProductId)
			end,
		}, {

			Corner = e("UICorner", {
				CornerRadius = UDim.new(0.08),
			}),

			Scale = e("UIScale", {
				Scale = buttonStyle.scale,
			}),

			Stroke = e("UIStroke", {
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				Color = Color3.fromHex("43887f"),
			}),

			Gradient = e("UIGradient", {
				Color = props.AlreadyPay and paySuccessGradient or payGradient,
				Rotation = 90,
			}),

			Label = e("TextLabel", {
				Position = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.one * 0.5,
				Size = UDim2.fromScale(1, 0.55),
				BackgroundTransparency = 1,

				TextColor3 = Color3.fromHex("ffffff"),
				Font = Enum.Font.FredokaOne,
				TextScaled = true,
				Text = "Pay",
			}),
		}),

		RobuxIcon = e("ImageLabel", {
			Position = UDim2.fromScale(0, 0.435),
			Size = UDim2.fromScale(0.054, 0.147),
			BackgroundTransparency = 1,

			ImageColor3 = Color3.fromHex("c0d0de"),
			Image = "rbxassetid://139345573865491",
			ScaleType = Enum.ScaleType.Fit,
		}),

		Reason = e("TextLabel", {
			TextColor3 = Color3.fromHex("c0d0de"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Position = UDim2.fromScale(0.058, 0.5),
			Size = UDim2.fromScale(0.376, 0.191),
			AnchorPoint = Vector2.yAxis * 0.5,
			Font = Enum.Font.FredokaOne,
			BackgroundTransparency = 1,
			TextScaled = true,

			Text = product.Name,
		}),

		Amount = e("TextLabel", {
			TextColor3 = Color3.fromHex("849aad"),
			TextXAlignment = Enum.TextXAlignment.Right,
			Position = UDim2.fromScale(1, 0.524),
			Size = UDim2.fromScale(0.376, 0.129),
			AnchorPoint = Vector2.new(1, 0.5),
			Font = Enum.Font.FredokaOne,
			BackgroundTransparency = 1,
			TextScaled = true,

			Text = `{(product.PriceInRobux or "?")}rbx`,
		}),

		Name = e("TextLabel", {
			Position = UDim2.fromScale(0.111, 0.126),
			Size = UDim2.fromScale(0.376, 0.141),
			AnchorPoint = Vector2.yAxis * 0.5,

			TextColor3 = Color3.fromHex("c0d0de"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.FredokaOne,
			BackgroundTransparency = 1,
			TextScaled = true,

			Text = userInfo.DisplayName,
		}),

		Username = e("TextLabel", {
			Position = UDim2.fromScale(0.114, 0.238),
			Size = UDim2.fromScale(0.366, 0.091),
			AnchorPoint = Vector2.yAxis * 0.5,

			TextColor3 = Color3.fromHex("8ea3b7"),
			TextXAlignment = Enum.TextXAlignment.Left,
			Font = Enum.Font.FredokaOne,
			BackgroundTransparency = 1,
			TextScaled = true,

			Text = userInfo.Username,
		}),

		Time = e("TextLabel", {
			TextColor3 = Color3.fromHex("3f4259"),
			TextXAlignment = Enum.TextXAlignment.Right,
			Position = UDim2.fromScale(1, 0.108),
			Size = UDim2.fromScale(0.376, 0.112),
			AnchorPoint = Vector2.new(1, 0.5),
			Font = Enum.Font.FredokaOne,
			BackgroundTransparency = 1,
			TextScaled = true,

			Text = time,
		}),

		PlayerIcon = e("ImageLabel", {
			BackgroundColor3 = Color3.fromHex("10263a"),
			Size = UDim2.fromScale(0.098, 0.422),
			Image = thumbnail,
		}, {

			Aspect = e("UIAspectRatioConstraint", {}),

			Corner = e("UICorner", {
				CornerRadius = UDim.new(1),
			}),

			Stroke = e("UIStroke", {
				Color = Color3.fromHex("52889f"),
				Transparency = 0.75,
			}),
		}),
	})
end

return Payment
