local ReplicatedStorage = game:GetService("ReplicatedStorage")

local React = require(ReplicatedStorage.Packages.React)

local e = React.createElement

local font = Font.new("rbxassetid://12187362578")

export type CmdProps = {}

local function Cmd(props: CmdProps)
	local latestText, setLatestText = React.useState("")
	local focus, setFocus = React.useState(false)
	local text, setText = React.useState("")

	return e("CanvasGroup", {
		BackgroundColor3 = Color3.fromHex("2d353b"),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(617, 367),
		AnchorPoint = Vector2.one * 0.5,
	}, {

		Stroke = e("UIStroke", {
			Color = Color3.fromHex("3a464b"),
			Thickness = 2,
		}),

		Corner = e("UICorner", {
			CornerRadius = UDim.new(0.04),
		}),

		TextBox = e("TextBox", {
			TextColor3 = Color3.fromHex("8e9294"),
			Position = UDim2.fromScale(0.5, 0.5),
			AnchorPoint = Vector2.one * 0.5,
			Size = UDim2.fromScale(1, 1),

			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,

			BackgroundTransparency = 1,
			ClearTextOnFocus = false,
			TextWrapped = true,
			FontFace = font,
			TextSize = 19,

			[React.Event.Focused] = function()
				setFocus(true)
			end,

			[React.Change.Text] = function(textBox: TextBox)
				if not textBox then
					warn("[Cmd Component]: TextBox does not exist.")
					return
				end

				if textBox.Text:find(latestText, 1, true) then
					return
				end

				setText(latestText)
				textBox.CursorPosition = #latestText + 1
			end,

			[React.Change.CursorPosition] = function(textBox: TextBox)
				textBox.CursorPosition = if textBox.CursorPosition < #latestText + 1
					then #latestText + 1
					else textBox.CursorPosition
			end,

			[React.Event.FocusLost] = function(textBox: TextBox, enterPressed: boolean)
				setFocus(false)

				if not enterPressed then
					return
				end

				if not textBox then
					warn("[Cmd Component]: TextBox does not exist.")
					return
				end

				print("[Cmd Component]: Text changed to " .. text)
				setLatestText(text .. "\n")
				textBox:CaptureFocus()
			end,
		}, {
			Padding = e("UIPadding", {
				PaddingBottom = UDim.new(0, 26),
				PaddingRight = UDim.new(0, 26),
				PaddingLeft = UDim.new(0, 26),
				PaddingTop = UDim.new(0, 26),
			}),
		}),
	})
end

return Cmd
