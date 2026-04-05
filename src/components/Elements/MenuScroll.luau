local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)

local e = React.createElement

export type MenuScrollProps = {
	ScrollingDirection: Enum.ScrollingDirection,
	children: { any }?,
}

local function MenuScroll(props: MenuScrollProps)
	return e("ScrollingFrame", {
		ScrollBarImageColor3 = Color3.fromHex("537c8d"),
		ScrollingDirection = props.ScrollingDirection,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		CanvasSize = UDim2.new(),
		ScrollBarThickness = 3,
		BorderSizePixel = 0,

		ZIndex = 3,
	}, props.children)
end

return MenuScroll
