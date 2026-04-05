local ReplicatedStorage = game:GetService("ReplicatedStorage")

local packages = ReplicatedStorage.Packages

local ReactSpring = require(packages.ReactSpring)
local React = require(packages.React)

local e = React.createElement

local gradientContainer = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("050d16")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("041220")),
})

local gradientPattern = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("dadada")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("dadada")),
})

local exitGradient = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("737373")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("d9d9d9")),
})

local cornerExitGradient = ColorSequence.new({
	ColorSequenceKeypoint.new(0, Color3.fromHex("a9a9a9")),
	ColorSequenceKeypoint.new(1, Color3.fromHex("b4b4b4")),
})

export type MenuProps = {
	Name: string,

	GroupTransparency: number,
	Rotation: number?,
	Scale: number?,

	Visible: boolean,
	Shown: boolean?,

	OnExitClick: (() -> ())?,
	children: { any }?,
}

local function Menu(props: MenuProps)
	local hovering, setHovering = React.useState(false)
	local heldDown, setHeldDown = React.useState(false)

	local styles, api = ReactSpring.useSpring(function()
		return {
			exitScale = if heldDown then 0.95 elseif hovering then 1.1 else 1,
			exitColor = if heldDown
				then Color3.fromHex("ffffff")
				elseif hovering then Color3.fromHex("eeeeee")
				else Color3.fromHex("d9d9d9"),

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
				exitScale = if heldDown then 0.95 elseif hovering then 1.1 else 1,
				exitColor = if heldDown
					then Color3.fromHex("ffffff")
					elseif hovering then Color3.fromHex("eeeeee")
					else Color3.fromHex("d9d9d9"),
			},
		})
	end, { hovering, heldDown })

	return e("CanvasGroup", {
		GroupTransparency = props.GroupTransparency,
		Rotation = props.Rotation,
		Visible = props.Visible,

		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.75, 0.75),
		AnchorPoint = Vector2.one * 0.5,
	}, {
		Stroke = e("UIStroke", {
			Color = Color3.fromHex("303b48"),
		}),

		Corner = e("UICorner", {
			CornerRadius = UDim.new(0.03),
		}),

		AspectRatio = e("UIAspectRatioConstraint", {}),

		Scale = e("UIScale", {
			Scale = props.Scale,
		}),

		BackgroundContainer = e("Frame", {
			Size = UDim2.fromScale(1, 1),
		}, {

			Gradient = e("UIGradient", {
				Color = gradientContainer,
				Rotation = -75,
			}),
		}),

		Pattern = e("ImageLabel", {
			Size = UDim2.fromScale(1, 1),
			Image = "rbxassetid://86193094352697",
			BackgroundTransparency = 1,
			ImageTransparency = 0.85,
			ZIndex = 2,
		}, {

			Gradient = e("UIGradient", {
				Color = gradientPattern,
				Rotation = -45,
			}),
		}),

		Topbar = e("Frame", {
			BackgroundColor3 = Color3.fromHex("050d16"),
			Size = UDim2.fromScale(1, 0.159),
			BorderSizePixel = 0,
			ZIndex = 3,
		}, {

			BrLine = e("Frame", {
				Position = UDim2.fromScale(0.5, 1),
				AnchorPoint = Vector2.new(0.5, 1),
				Size = UDim2.new(0.898, 0, 0, 1),
				BackgroundTransparency = 0.85,
			}),

			Title = e("TextLabel", {
				Position = UDim2.fromScale(0.054, 0.55),
				Size = UDim2.fromScale(0.5, 0.45),
				AnchorPoint = Vector2.yAxis * 0.5,
				BackgroundTransparency = 1,

				TextXAlignment = Enum.TextXAlignment.Left,
				TextColor3 = Color3.fromHex("dfeaf5"),
				Font = Enum.Font.FredokaOne,
				TextScaled = true,
				Text = props.Name,
			}),

			ExitButton = e("TextButton", {
				BackgroundColor3 = styles.exitColor,

				Position = UDim2.fromScale(0.907, 0.564),
				Size = UDim2.fromScale(0.5, 0.5),
				AnchorPoint = Vector2.one * 0.5,
				BackgroundTransparency = 0.8,

				AutoButtonColor = false,

				TextColor3 = Color3.fromHex("ffffff"),
				Font = Enum.Font.FredokaOne,
				TextScaled = true,
				Text = "X",

				[React.Event.MouseEnter] = function()
					setHovering(true)
				end,

				[React.Event.MouseButton1Down] = function()
					setHeldDown(true)
				end,

				[React.Event.MouseButton1Up] = function()
					setHeldDown(false)
				end,

				[React.Event.MouseLeave] = function()
					setHovering(false)
					setHeldDown(false)
				end,

				[React.Event.Activated] = props.OnExitClick,
			}, {

				AspectRatio = e("UIAspectRatioConstraint", {}),

				Scale = e("UIScale", {
					Scale = styles.exitScale,
				}),

				Corner = e("UICorner", {
					CornerRadius = UDim.new(0.1),
				}),

				Gradient = e("UIGradient", {
					Color = exitGradient,
					Rotation = -145,
				}),

				Stroke = e("UIStroke", {
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					Color = Color3.fromHex("a9a9a9"),
					Transparency = 0.67,
				}, {

					Gradient = e("UIGradient", {
						Color = cornerExitGradient,
						Rotation = -90,
					}),
				}),

				Padding = e("UIPadding", {
					PaddingBottom = UDim.new(0.25),
					PaddingRight = UDim.new(0.25),
					PaddingLeft = UDim.new(0.25),
					PaddingTop = UDim.new(0.25),
				}),
			}),
		}),

		Content = e("Frame", {
			Position = UDim2.fromScale(0, 0.159),
			Size = UDim2.fromScale(1, 0.841),
			BackgroundTransparency = 1,
			ZIndex = 3,
		}, props.children),
	})
end

return function(props: MenuProps)
	local styles, api = ReactSpring.useSpring(function()
		return {
			groupTransparency = if props.Shown then 0 else 1,
			scale = if props.Shown then 1 else 0.875,
			rotation = if props.Shown then 0 else 3,

			config = {
				damping = 0.75,
				tension = 500,
				friction = 50,
			},
		}
	end)

	React.useEffect(function()
		api.start({
			to = {
				groupTransparency = if props.Shown then 0 else 1,
				scale = if props.Shown then 1 else 0.875,
				rotation = if props.Shown then 0 else 3,
			},
		})
	end, { props.Shown })

	return if props.Shown
		then e(Menu, {
			Name = props.Name,

			Visible = props.Shown,

			GroupTransparency = styles.groupTransparency,
			Rotation = styles.rotation,
			Scale = styles.scale,

			OnExitClick = props.OnExitClick,
		}, props.children)
		else nil
end
