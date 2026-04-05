local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local components = ReplicatedStorage.Components
local packages = ReplicatedStorage.Packages

local ReactRoblox = require(packages.ReactRoblox)
local React = require(packages.React)
local App = require(components.App)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer.PlayerGui

local UIController = {}

type Root = typeof(ReactRoblox.createRoot(Instance.new("ScreenGui")))

local function createRoot(): Root
	local rootScreen = Instance.new("ScreenGui")
	rootScreen.Name = "ReactRootScreen"
	rootScreen.Parent = playerGui

	rootScreen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	rootScreen.ClipToDeviceSafeArea = false
	rootScreen.IgnoreGuiInset = true
	rootScreen.ResetOnSpawn = false

	return ReactRoblox.createRoot(rootScreen)
end

function UIController:RenderApp()
	local root = createRoot()
	local app = React.createElement(App)

	root:render(app)
end

function UIController:Start()
	self:RenderApp()
end

return UIController
