local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local packages = ReplicatedStorage.Packages

local ReactSpring = require(packages.ReactSpring)
local React = require(packages.React)

local e = React.createElement

export type TopbarWidgetProps = {
	IconScale: number,
	IconImage: string,

	Enabled: boolean,

	Bind: Enum.KeyCode,

	OnClick: (() -> ())?,
}

local function TopbarWidget(props: TopbarWidgetProps)
	local hovering, setHovering = React.useState(false)
	local heldDown, setHeldDown = React.useState(false)

	local style, api = ReactSpring.useSpring(function()
		return {
			overlayTransparency = if heldDown then 0.9 elseif hovering then 0.95 else 1,

			config = {
				damping = 0.75,
				tension = 500,
				friction = 50,
				mass = 0.1,
			},
		}
	end)

	React.useEffect(function()
		api.start({
			overlayTransparency = if props.Enabled then 0.8 elseif heldDown then 0.7 elseif hovering then 0.85 else 1,
		})
	end, { hovering, heldDown, props.Enabled })

	React.useEffect(function()
		local binding = UserInputService.InputEnded:Connect(function(input)
			if input.KeyCode ~= props.Bind then
				return
			end

			if props.OnClick then
				props.OnClick()
			end
		end)

		return function()
			binding:Disconnect()
		end
	end, { props.Enabled })

	return e("Frame", {
		BackgroundColor3 = Color3.fromHex("121215"),
		Size = UDim2.fromOffset(44, 44),
		AnchorPoint = Vector2.one * 0.5,
	}, {

		Corner = e("UICorner", {
			CornerRadius = UDim.new(1),
		}),

		ClickRegion = e("TextButton", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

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

			[React.Event.Activated] = props.OnClick,
		}),

		Overlay = e("Frame", {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.81, 0.81),
			AnchorPoint = Vector2.one * 0.5,

			BackgroundTransparency = style.overlayTransparency,
		}, {

			Corner = e("UICorner", {
				CornerRadius = UDim.new(1),
			}),
		}),

		Icon = e("ImageLabel", {
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.one * 0.5,

			ScaleType = Enum.ScaleType.Fit,
			BackgroundTransparency = 1,
			Image = props.IconImage,
			ZIndex = 15,
		}, {

			Aspect = e("UIAspectRatioConstraint", {}),

			Scale = e("UIScale", {
				Scale = props.IconScale,
			}),
		}),

		Bind = e("TextLabel", {
			BackgroundColor3 = Color3.fromHex("d3dddb"),
			Position = UDim2.fromScale(1.028, 0.365),
			Size = UDim2.fromOffset(18, 18),
			AnchorPoint = Vector2.one,

			Visible = props.Bind ~= nil,

			Text = props.Bind ~= nil and props.Bind.Name or "None",
			TextColor3 = Color3.fromHex("171919"),
			Font = Enum.Font.FredokaOne,
			TextSize = 12,
		}, {

			Corner = e("UICorner", {
				CornerRadius = UDim.new(1),
			}),
		}),
	})
end

return TopbarWidget
