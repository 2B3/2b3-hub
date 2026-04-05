local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local packages = ReplicatedStorage.Packages

local Cmd = require(ReplicatedStorage.Components.Elements.Cmd)
local TopbarWidget = require(ReplicatedStorage.Components.Elements.TopbarWidget)
local Vignette = require(ReplicatedStorage.Components.Elements.Vignette)
local Inbox = require(ReplicatedStorage.Components.Menus.Inbox)
local ReactSpring = require(packages.ReactSpring)
local React = require(packages.React)

local e = React.createElement

local currentCamera = workspace.CurrentCamera

local menuBlur = Instance.new("BlurEffect")
menuBlur.Parent = Lighting
menuBlur.Size = 0

local function App()
	local shown, setShown = React.useState(false)

	local style, api = ReactSpring.useSpring(function()
		return {
			vignetteTransparency = if shown then 0.3 else 1,
			blur = if shown then 20 else 0,
			fov = if shown then 60 else 70,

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
				vignetteTransparency = if shown then 0.3 else 1,
				blur = if shown then 50 else 0,
				fov = if shown then 50 else 70,
			},
		})

		local runConn = RunService.RenderStepped:Connect(function()
			currentCamera.FieldOfView = style.fov:getValue()
			menuBlur.Size = style.blur:getValue()
		end)

		return function()
			runConn:Disconnect()
			runConn = nil
		end
	end, { shown })

	return e("Frame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
	}, {

		Vignette = e(Vignette, {
			Transparency = style.vignetteTransparency,
			Color = Color3.fromHex("000"),
		}),

		Menus = e("Frame", {
			Position = UDim2.fromScale(0, 1),
			AnchorPoint = Vector2.new(0, 1),
			Size = UDim2.new(1, 0, 1, -58),

			BackgroundTransparency = 1,
			ZIndex = 10,
		}, {

			Inbox = e(Inbox, {
				Shown = shown,
				OnExitClick = function()
					setShown(false)
				end,
			}),

			-- Cmd = e(Cmd, {}),
		}),

		Topbar = e("Frame", {
			Position = UDim2.fromOffset(172, 0),
			Size = UDim2.new(1, -172, 0, 56),

			BackgroundTransparency = 1,
			ZIndex = 20,
		}, {

			List = e("UIListLayout", {
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				VerticalAlignment = Enum.VerticalAlignment.Bottom,
				FillDirection = Enum.FillDirection.Horizontal,

				Padding = UDim.new(0, 6),
			}),

			e(TopbarWidget, {
				IconImage = "rbxassetid://121803368057565",
				IconScale = 1,

				Bind = Enum.KeyCode.B,
				Enabled = shown,

				OnClick = function(value: boolean)
					setShown(not shown)
				end,
			}),

			e(TopbarWidget, {
				IconImage = "rbxassetid://136003060209855",
				IconScale = 1.2,

				OnClick = function()
					print("[TopbarWidget]: Click.")
				end,
			}),
		}),
	})
end

return App
