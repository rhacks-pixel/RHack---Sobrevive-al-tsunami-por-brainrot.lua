-- ==========================================
-- RHack V17: TRUE TSUNAMI EDITION (ENGLISH)
-- ==========================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local player = Players.LocalPlayer
local UI_ID = "RHack_V17_Final"

-- 1. SINGLE-INSTANCE (AUTO-CLEAN)
local oldUI = player.PlayerGui:FindFirstChild(UI_ID)
if oldUI then oldUI:Destroy() end

local DEFAULTS = { jump = 50, multi = false, auto = true }
local _G_DATA = { 
	jump = DEFAULTS.jump, 
	multiJump = DEFAULTS.multi, 
	autoPrompt = DEFAULTS.auto 
}

-- 2. NEON UI SETUP
local sg = Instance.new("ScreenGui", player.PlayerGui)
sg.Name = UI_ID
sg.ResetOnSpawn = false

-- NEON TOGGLE BUTTON (RH)
local openBtn = Instance.new("TextButton", sg)
openBtn.Name = "RH_Toggle"
openBtn.Size = UDim2.new(0, 55, 0, 55)
openBtn.Position = UDim2.new(0, 20, 0.5, -27)
openBtn.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
openBtn.Text = "RH"
openBtn.TextColor3 = Color3.new(1, 1, 1)
openBtn.Font = Enum.Font.GothamBlack
openBtn.TextSize = 22

Instance.new("UICorner", openBtn).CornerRadius = UDim.new(1, 0)
local btnStroke = Instance.new("UIStroke", openBtn)
btnStroke.Color = Color3.fromRGB(0, 255, 255) -- Bright Cyan Neon
btnStroke.Thickness = 3

-- MAIN PANEL
local main = Instance.new("Frame", sg)
main.Size = UDim2.new(0, 260, 0, 350)
main.Position = UDim2.new(0.5, -130, 0.5, -175)
main.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
main.Visible = false
Instance.new("UICorner", main)

local mainStroke = Instance.new("UIStroke", main)
mainStroke.Color = Color3.fromRGB(0, 160, 255)
mainStroke.Thickness = 2

-- CORRECTED HEADER TEXT
local header = Instance.new("TextLabel", main)
header.Size = UDim2.new(1, 0, 0, 60)
header.BackgroundTransparency = 1
header.Text = "RHack - survive brainrot tsunamis" -- EXACT ENGLISH TRANSLATION
header.TextColor3 = Color3.fromRGB(0, 255, 255)
header.Font = Enum.Font.GothamBold
header.TextSize = 14
header.TextWrapped = true

-- DRAGGING
local function makeDrag(obj)
	local dragging, dragInput, dragStart, startPos
	obj.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true; dragStart = input.Position; startPos = obj.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = input.Position - dragStart
			obj.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
		end
	end)
	obj.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = false end end)
end
makeDrag(openBtn); makeDrag(main)

-- BUTTON BUILDER
local function createBtn(txt, y, color, cb)
	local b = Instance.new("TextButton", main)
	b.Size = UDim2.new(0.85, 0, 0, 38)
	b.Position = UDim2.new(0.075, 0, 0, y)
	b.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
	b.Text = txt
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 12
	Instance.new("UICorner", b)
	
	local s = Instance.new("UIStroke", b)
	s.Color = color
	s.Thickness = 1
	
	b.MouseButton1Click:Connect(cb)
	return b, s
end

local btnJumpP = createBtn("INCREASE JUMP", 70, Color3.fromRGB(0, 255, 120), function() _G_DATA.jump = _G_DATA.jump + 15 end)
local btnJumpM = createBtn("DECREASE JUMP", 115, Color3.fromRGB(255, 60, 60), function() _G_DATA.jump = math.max(50, _G_DATA.jump - 15) end)
local btnMulti, sMulti = createBtn("INFINITE JUMP: OFF", 175, Color3.fromRGB(100, 100, 100), function() _G_DATA.multiJump = not _G_DATA.multiJump end)
local btnAuto, sAuto = createBtn("AUTO-INTERACT: ON", 225, Color3.fromRGB(0, 180, 255), function() _G_DATA.autoPrompt = not _G_DATA.autoPrompt end)

createBtn("RESET SETTINGS", 290, Color3.fromRGB(255, 140, 0), function()
	_G_DATA.jump = DEFAULTS.jump
	_G_DATA.multiJump = DEFAULTS.multi
	_G_DATA.autoPrompt = DEFAULTS.auto
end)

-- CLOSE BUTTON
local close = Instance.new("TextButton", main)
close.Size = UDim2.new(0, 30, 0, 30)
close.Position = UDim2.new(1, -35, 0, 5)
close.BackgroundTransparency = 1
close.Text = "X"
close.TextColor3 = Color3.new(1, 0, 0)
close.Font = Enum.Font.GothamBold
close.MouseButton1Click:Connect(function() main.Visible = false end)

openBtn.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

-- 3. FUNCTIONALITY
UserInputService.JumpRequest:Connect(function()
	if _G_DATA.multiJump then
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
	end
end)

ProximityPromptService.PromptShown:Connect(function(p)
	if _G_DATA.autoPrompt then
		task.spawn(function()
			p:InputHoldBegin()
			task.wait(p.HoldDuration + 0.02)
			p:InputHoldEnd()
		end)
	end
end)

RunService.RenderStepped:Connect(function()
	btnMulti.Text = "INFINITE JUMP: " .. (_G_DATA.multiJump and "ON" or "OFF")
	sMulti.Color = _G_DATA.multiJump and Color3.fromRGB(0, 255, 255) or Color3.fromRGB(100, 100, 100)
	
	btnAuto.Text = "AUTO-INTERACT: " .. (_G_DATA.autoPrompt and "ON" or "OFF")
	sAuto.Color = _G_DATA.autoPrompt and Color3.fromRGB(0, 255, 150) or Color3.fromRGB(255, 50, 50)

	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.UseJumpPower = true
		hum.JumpPower = _G_DATA.jump
	end
end)

print("RHack V17 Initialized. Survive the brainrots!")
