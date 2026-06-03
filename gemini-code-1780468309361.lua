--// Services & Safety Checks
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local ContentProvider = game:GetService("ContentProvider")
local TextService = game:GetService("TextService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Potassium / Exploit Environment Compatibility 
local ParentUI = nil
if gethui then
    ParentUI = gethui()
elseif cloneref then
    ParentUI = cloneref(game:GetService("CoreGui"))
else
    ParentUI = game:GetService("CoreGui")
end

-- Clean old instances if re-executing
if ParentUI:FindFirstChild("aiko hub") then
    ParentUI["aiko hub"]:Destroy()
end
if Camera:FindFirstChild("PunpunVoice") then
	Camera["PunpunVoice"]:Destroy()
end

--// Configuration & Toggles
local Settings = {
	TargetLock = false,
	ESP = false,
	WallCheck = true,
	TeamCheck = false,
	FOV = 120,
	LockInput = Enum.UserInputType.MouseButton2, -- Mapped to Right Click
	ToggleUIKey = Enum.KeyCode.RightShift, 
	ESPToggleKey = Enum.KeyCode.G, 
	LockToggleKey = Enum.KeyCode.T 
}

--// UI Core Container
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "aiko hub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = ParentUI

--======================================================================
-- STARTUP ANIMATION & AUDIO (Aiko Tanaka Aesthetic Pre-load Sequence)
--======================================================================
local IntroFrame = Instance.new("Frame")
IntroFrame.Name = "IntroFrame"
IntroFrame.Size = UDim2.new(0, 280, 0, 90)
IntroFrame.Position = UDim2.new(0.5, -140, 0.45, -45)
IntroFrame.BackgroundColor3 = Color3.fromHex("#0c0d0e") -- Cold Abyssal Black
IntroFrame.BorderSizePixel = 0
IntroFrame.BackgroundTransparency = 1
IntroFrame.Parent = ScreenGui

local IntroCorner = Instance.new("UICorner")
IntroCorner.CornerRadius = UDim.new(0, 6)
IntroCorner.Parent = IntroFrame

local IntroStroke = Instance.new("UIStroke")
IntroStroke.Color = Color3.fromHex("#d4a5b1") -- Melancholic Dusty Pink
IntroStroke.Thickness = 1.5
IntroStroke.Transparency = 1
IntroStroke.Parent = IntroFrame

local IntroText = Instance.new("TextLabel")
IntroText.Size = UDim2.new(1, 0, 1, -15)
IntroText.Position = UDim2.new(0, 0, 0, 0)
IntroText.BackgroundTransparency = 1
IntroText.Text = ""
IntroText.TextColor3 = Color3.fromHex("#e2b9c4")
IntroText.Font = Enum.Font.SourceSansItalic
IntroText.TextSize = 22
IntroText.TextTransparency = 1
IntroText.Parent = IntroFrame

local IntroBar = Instance.new("Frame")
IntroBar.Size = UDim2.new(0, 0, 0, 2)
IntroBar.Position = UDim2.new(0.1, 0, 0.75, 0)
IntroBar.BackgroundColor3 = Color3.fromHex("#d4a5b1")
IntroBar.BorderSizePixel = 0
IntroBar.BackgroundTransparency = 1
IntroBar.Parent = IntroFrame

-- Track active chime sound instance global reference
local ActiveSound = nil

-- New Target Audio Clip Sequence
local function PlaySystemChime()
	-- Prevent sound overlapping
	if ActiveSound then
		ActiveSound:Stop()
		ActiveSound:Destroy()
		ActiveSound = nil
	end

	local sound = Instance.new("Sound")
	sound.SoundId = "rbxassetid://139263412567183" -- Updated Target Audio Asset
	sound.Volume = 3.5
	sound.Parent = Camera
	
	ActiveSound = sound
	sound:Play()
	
	game:GetService("Debris"):AddItem(sound, 3)
	
	task.delay(3, function()
		if ActiveSound == sound then
			ActiveSound = nil
		end
	end)
end

-- Spawn Intro Thread Engine
task.spawn(function()
	-- Fade In
	TweenService:Create(IntroFrame, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
	TweenService:Create(IntroStroke, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Transparency = 0}):Play()
	TweenService:Create(IntroText, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextTransparency = 0}):Play()
	task.wait(0.3)
	
	-- Loading Bar Fill Animation
	TweenService:Create(IntroBar, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {BackgroundTransparency = 0}):Play()
	TweenService:Create(IntroBar, TweenInfo.new(1.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut), {Size = UDim2.new(0.8, 0, 0, 2)}):Play()
	
	-- Typewriter Effect Simulation
	local titleString = "aiko hub  •  あいこ"
	for i = 1, #titleString do
		IntroText.Text = string.sub(titleString, 1, i)
		task.wait(0.04)
	end
	
	-- Fire Audio Mechanics
	PlaySystemChime()
	task.wait(1.5)
	
	-- Fade Out Complete Sequence
	TweenService:Create(IntroFrame, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()
	TweenService:Create(IntroStroke, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Transparency = 1}):Play()
	TweenService:Create(IntroText, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextTransparency = 1}):Play()
	TweenService:Create(IntroBar, TweenInfo.new(0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {BackgroundTransparency = 1}):Play()
	task.wait(0.5)
	
	IntroFrame:Destroy()
end)

--======================================================================
-- MAIN INTERFACE FRAME (Aiko Tanaka Panel Setup)
--======================================================================
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 240, 0, 415)
MainFrame.Position = UDim2.new(0.05, 0, 0.3, 0)
MainFrame.BackgroundColor3 = Color3.fromHex("#0c0d0e")
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true 
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 5)
UICorner.Parent = MainFrame

local UIBorder = Instance.new("UIStroke")
UIBorder.Color = Color3.fromHex("#d4a5b1")
UIBorder.Thickness = 1.5
UIBorder.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.BackgroundTransparency = 1
Title.Text = "aiko hub  •  あいこ"
Title.TextColor3 = Color3.fromHex("#d4a5b1")
Title.Font = Enum.Font.SourceSansItalic
Title.TextSize = 17
Title.Parent = MainFrame

local Layout = Instance.new("UIListLayout")
Layout.Padding = UDim.new(0, 8)
Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
Layout.SortOrder = Enum.SortOrder.LayoutOrder
Layout.Parent = MainFrame

local Space = Instance.new("Frame") 
Space.Size = UDim2.new(1, 0, 0, 40)
Space.BackgroundTransparency = 1
Space.LayoutOrder = 0
Space.Parent = MainFrame

local function CreateToggleButton(text, layoutOrder, defaultState, callback)
	local Button = Instance.new("TextButton")
	Button.Size = UDim2.new(0, 205, 0, 38)
	Button.BackgroundColor3 = defaultState and Color3.fromHex("#22181a") or Color3.fromHex("#141619")
	Button.Text = text .. (defaultState and " (active)" or " (inactive)")
	Button.TextColor3 = defaultState and Color3.fromHex("#e2b9c4") or Color3.fromHex("#555a60")
	Button.Font = Enum.Font.SourceSans
	Button.TextSize = 14
	Button.LayoutOrder = layoutOrder
	Button.AutoButtonColor = false
	Button.Parent = MainFrame
	
	local BtnCorner = Instance.new("UICorner")
	BtnCorner.CornerRadius = UDim.new(0, 3)
	BtnCorner.Parent = Button
	
	local BtnStroke = Instance.new("UIStroke")
	BtnStroke.Color = defaultState and Color3.fromHex("#d4a5b1") or Color3.fromHex("#25282c")
	BtnStroke.Thickness = 1
	BtnStroke.Parent = Button

	local state = defaultState
	local function toggle()
		state = not state
		Button.BackgroundColor3 = state and Color3.fromHex("#22181a") or Color3.fromHex("#141619")
		Button.Text = text .. (state and " (active)" or " (inactive)")
		Button.TextColor3 = state and Color3.fromHex("#e2b9c4") or Color3.fromHex("#555a60")
		BtnStroke.Color = state and Color3.fromHex("#d4a5b1") or Color3.fromHex("#25282c")
		callback(state)
	end

	Button.MouseButton1Click:Connect(toggle)
	return toggle
end

local toggleLockVisual = CreateToggleButton("target lock [t]", 1, Settings.TargetLock, function(v) Settings.TargetLock = v end)
local toggleESPVisual = CreateToggleButton("visual esp [g]", 2, Settings.ESP, function(v) Settings.ESP = v end)
local toggleWallVisual = CreateToggleButton("wall check", 3, Settings.WallCheck, function(v) Settings.WallCheck = v end)
local toggleTeamVisual = CreateToggleButton("team check", 4, Settings.TeamCheck, function(v) Settings.TeamCheck = v end)

--// FOV Slider Construction
local SliderContainer = Instance.new("Frame")
SliderContainer.Size = UDim2.new(0, 205, 0, 45)
SliderContainer.BackgroundTransparency = 1
SliderContainer.LayoutOrder = 5
SliderContainer.Parent = MainFrame

local SliderLabel = Instance.new("TextLabel")
SliderLabel.Size = UDim2.new(1, 0, 0, 18)
SliderLabel.BackgroundTransparency = 1
SliderLabel.Text = "fov radius: " .. tostring(Settings.FOV) .. "px"
SliderLabel.TextColor3 = Color3.fromHex("#555a60")
SliderLabel.Font = Enum.Font.SourceSans
SliderLabel.TextSize = 13
SliderLabel.TextXAlignment = Enum.TextXAlignment.Left
SliderLabel.Parent = SliderContainer

local SliderTrack = Instance.new("TextButton")
SliderTrack.Size = UDim2.new(1, 0, 0, 6)
SliderTrack.Position = UDim2.new(0, 0, 0, 24)
SliderTrack.BackgroundColor3 = Color3.fromHex("#141619")
SliderTrack.BorderSizePixel = 0
SliderTrack.Text = ""
SliderTrack.AutoButtonColor = false
SliderTrack.Parent = SliderContainer

local SliderTrackCorner = Instance.new("UICorner")
SliderTrackCorner.CornerRadius = UDim.new(0, 2)
SliderTrackCorner.Parent = SliderTrack

local SliderFill = Instance.new("Frame")
local initialPercent = math.clamp((Settings.FOV - 30) / (300 - 30), 0, 1)
SliderFill.Size = UDim2.new(initialPercent, 0, 1, 0)
SliderFill.BackgroundColor3 = Color3.fromHex("#d4a5b1")
SliderFill.BorderSizePixel = 0
SliderFill.Parent = SliderTrack

local SliderFillCorner = Instance.new("UICorner")
SliderFillCorner.CornerRadius = UDim.new(0, 2)
SliderFillCorner.Parent = SliderFill

local SliderKnob = Instance.new("Frame")
SliderKnob.Size = UDim2.new(0, 12, 0, 12)
SliderKnob.Position = UDim2.new(initialPercent, -6, 0.5, -6)
SliderKnob.BackgroundColor3 = Color3.fromHex("#e2b9c4")
SliderKnob.BorderSizePixel = 0
SliderKnob.Parent = SliderTrack

local KnobCorner = Instance.new("UICorner")
KnobCorner.CornerRadius = UDim.new(1, 0)
KnobCorner.Parent = SliderKnob

local KnobStroke = Instance.new("UIStroke")
KnobStroke.Color = Color3.fromHex("#d4a5b1")
KnobStroke.Thickness = 1
KnobStroke.Parent = SliderKnob

local sliding = false
local function UpdateSlider(input)
	local relativeX = math.clamp((input.Position.X - SliderTrack.AbsolutePosition.X) / SliderTrack.AbsoluteSize.X, 0, 1)
	SliderFill.Size = UDim2.new(relativeX, 0, 1, 0)
	SliderKnob.Position = UDim2.new(relativeX, -6, 0.5, -6)
	local targetValue = math.floor(30 + (relativeX * (300 - 30)))
	Settings.FOV = targetValue
	SliderLabel.Text = "fov radius: " .. tostring(targetValue) .. "px"
end

SliderTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		sliding = true
		UpdateSlider(input)
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
		UpdateSlider(input)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		sliding = false
	end
end)

local Info = Instance.new("TextLabel")
Info.Size = UDim2.new(1, 0, 0, 35)
Info.BackgroundTransparency = 1
Info.Text = "\"You won't forget me, right?\"\n[RShift] close  |  hold [Right Click] lock"
Info.TextColor3 = Color3.fromHex("#555a60") 
Info.Font = Enum.Font.SourceSansItalic
Info.TextSize = 12
Info.LayoutOrder = 6
Info.Parent = MainFrame

-- Base visibility delay 
task.spawn(function()
	task.wait(3.2)
	MainFrame.Visible = true
end)

--// Drawing Vector FOV Ring Configuration
local FOVCircle = Drawing.new("Circle")
FOVCircle.Color = Color3.fromHex("#d4a5b1")
FOVCircle.Thickness = 1
FOVCircle.NumSides = 45
FOVCircle.Radius = Settings.FOV
FOVCircle.Filled = false
FOVCircle.Visible = false

--// Engine Traversal Mechanics
local function IsVisible(targetPart)
	if not Settings.WallCheck then return true end
	local character = LocalPlayer.Character
	if not character then return false end
	
	local raycastParams = RaycastParams.new()
	raycastParams.FilterType = Enum.RaycastFilterType.Exclude
	raycastParams.FilterDescendantsInstances = {character, targetPart.Parent}
	raycastParams.IgnoreWater = true
	
	local origin = Camera.CFrame.Position
	local direction = targetPart.Position - origin
	local raycastResult = workspace:Raycast(origin, direction, raycastParams)
	return raycastResult == nil
end

local function GetClosestPlayer()
	if not Settings.TargetLock then return nil end
	local closestPlayer = nil
	local shortestDistance = Settings.FOV
	local mousePos = UserInputService:GetMouseLocation()

	for _, player in ipairs(Players:GetPlayers()) do
		if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
			if Settings.TeamCheck and player.Team == LocalPlayer.Team then
				continue
			end
			
			local hrp = player.Character.HumanoidRootPart
			local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
			if onScreen then
				local distance = (Vector2.new(screenPos.X, screenPos.Y) - mousePos).Magnitude
				if distance < shortestDistance then
					if IsVisible(hrp) then
						shortestDistance = distance
						closestPlayer = hrp
					end
				end
			end
		end
	end
	return closestPlayer
end

--// Drawing Engine API Boxes & Distance Labels
local espObjects = {}

local function CreateESP(player)
	if espObjects[player] then return end
	
	local box = Drawing.new("Square")
	box.Color = Color3.fromHex("#d4a5b1")
	box.Thickness = 1
	box.Filled = false
	box.Visible = false
	
	local text = Drawing.new("Text")
	text.Color = Color3.fromHex("#e2b9c4")
	text.Size = 13
	text.Center = true
	text.Outline = true
	text.OutlineColor = Color3.fromHex("#0c0d0e")
	text.Visible = false
	
	espObjects[player] = {Box = box, Text = text}
end

local function RemoveESP(player)
	if espObjects[player] then
		espObjects[player].Box:Remove()
		espObjects[player].Text:Remove()
		espObjects[player] = nil
	end
end

Players.PlayerAdded:Connect(CreateESP)
Players.PlayerRemoving:Connect(RemoveESP)
for _, p in ipairs(Players:GetPlayers()) do if p ~= LocalPlayer then CreateESP(p) end end

--// Direct Hardware Integration Frame Loop
RunService.RenderStepped:Connect(function()
	local mousePos = UserInputService:GetMouseLocation()
	FOVCircle.Position = mousePos
	FOVCircle.Radius = Settings.FOV
	FOVCircle.Visible = Settings.TargetLock

	-- Target lock core tracking calculation
	if Settings.TargetLock and UserInputService:IsMouseButtonPressed(Settings.LockInput) then
		local target = GetClosestPlayer()
		if target then
			Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, target.Position)
		end
	end

	for player, esp in pairs(espObjects) do
		local allowedByTeamCheck = not Settings.TeamCheck or (player.Team ~= LocalPlayer.Team)
		
		if Settings.ESP and allowedByTeamCheck and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
			local hrp = player.Character.HumanoidRootPart
			
			-- Calculate WorldToViewport tracking heights for scaled 3D bounding
			local topPos, topOnScreen = Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0))
			local bottomPos, bottomOnScreen = Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 3.5, 0))
			
			if topOnScreen and bottomOnScreen then
				-- Calculate actual physical magnitude spacing
				local distance = math.floor((Camera.CFrame.Position - hrp.Position).Magnitude)
				
				-- Dynamic box scaling engine matrices
				local height = math.abs(topPos.Y - bottomPos.Y)
				local width = height / 1.6
				
				-- Render Box Adjustments
				esp.Box.Size = Vector2.new(width, height)
				esp.Box.Position = Vector2.new(topPos.X - (width / 2), topPos.Y)
				esp.Box.Visible = true
				
				-- Render Stud Text Adjustments
				esp.Text.Text = tostring(distance) .. " studs"
				esp.Text.Position = Vector2.new(topPos.X, bottomPos.Y + 4)
				esp.Text.Visible = true
			else
				esp.Box.Visible = false
				esp.Text.Visible = false
			end
		else
			if esp.Box then esp.Box.Visible = false end
			if esp.Text then esp.Text.Visible = false end
		end
	end
end)

--// Global Keyboard Callbacks
UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Settings.ToggleUIKey then
		local willBeVisible = not MainFrame.Visible
		MainFrame.Visible = willBeVisible
		
		if willBeVisible then
			PlaySystemChime()
		else
			-- Explicitly mute and terminate any running sound when closing with Right Shift
			if ActiveSound then
				ActiveSound:Stop()
				ActiveSound:Destroy()
				ActiveSound = nil
			end
		end
	elseif input.KeyCode == Settings.LockToggleKey then
		toggleLockVisual()
	elseif input.KeyCode == Settings.ESPToggleKey then
		toggleESPVisual()
	end
end)