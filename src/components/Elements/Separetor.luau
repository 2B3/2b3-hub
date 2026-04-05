local ReplicatedStorage = game:GetService("ReplicatedStorage")

local packages = ReplicatedStorage.Packages

local ReactSpring = require(packages.ReactSpring)
local React = require(packages.React)

local e = React.createElement

export type SeparetorProps = {
	Name: string,
	Color: Color3?,

	GroupTransparency: number?,
	LayoutOrder: number?,
	Scale: number?,
}

local function Separetor(props: SeparetorProps)
	return e("CanvasGroup", {
		Size = UDim2.fromScale(0.9, 0.075),
		AnchorPoint = Vector2.xAxis * 0.5,
		BackgroundTransparency = 1,

		GroupTransparency = props.GroupTransparency,
		LayoutOrder = props.LayoutOrder,
	}, {

		Scale = e("UIScale", {
			Scale = props.Scale,
		}),

		Line = e("Frame", {
			Size = UDim2.new(0, 3, 1),
			BackgroundColor3 = props.Color or Color3.fromHex("246079"),
		}),

		Label = e("TextLabel", {
			Size = UDim2.fromScale(0.976, 0.65),
			Position = UDim2.fromScale(1, 0.5),
			AnchorPoint = Vector2.new(1, 0.5),
			BackgroundTransparency = 1,

			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = Color3.fromHex("8095a8"),
			Font = Enum.Font.FredokaOne,
			TextScaled = true,
			Text = props.Name,
		}),
	})
end

return function(props: SeparetorProps)
	local styles, api = ReactSpring.useSpring(function()
		return {
			backgroundTransparency = 1,
			scale = 0.8,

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
				backgroundTransparency = 0,
				scale = 1,
			},
		})
	end, {})

	return e(Separetor, {
		Name = props.Name,
		Color = props.Color,

		LayoutOrder = props.LayoutOrder,

		GroupTransparency = styles.backgroundTransparency,
		Scale = styles.scale,
	})
end
