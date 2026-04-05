local ReplicatedStorage = game:GetService("ReplicatedStorage")

local packages = ReplicatedStorage.Packages

-- local ReactSpring = require(packages.ReactSpring)
local React = require(packages.React)

local e = React.createElement

export type VignetteProps = {
	Color: Color3,
	Transparency: number,
}

local function Vignette(props: VignetteProps)
	return e("ImageLabel", {
		ImageTransparency = props.Transparency,
		Image = "rbxassetid://130612309480543",
		ImageColor3 = props.Color,

		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	})
end

return Vignette
