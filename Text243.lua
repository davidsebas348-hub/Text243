-- LocalScript en StarterGui (o donde quieras la GUI)
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Workspace = game:GetService("Workspace")

local GUI_NAME = "SpeedDashGUI"
local TARGET_ANIM_IDS = {
    ["10479335397"] = true,
    ["13380255751"] = true,
}
_G.MOVE_SPEED = _G.MOVE_SPEED or 20

-- ===== TOGGLE: destruir GUI existente =====
local oldGui = PlayerGui:FindFirstChild(GUI_NAME)
if oldGui then
    oldGui:Destroy()
    return
end

-- ===== CREAR NUEVA GUI =====
local screenGui = Instance.new("ScreenGui")
screenGui.Name = GUI_NAME
screenGui.ResetOnSpawn = false
screenGui.Parent = PlayerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 250, 0, 80)
frame.Position = UDim2.new(0.5, -125, 0.1, 0)
frame.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
frame.BorderSizePixel = 0
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 25)
title.Position = UDim2.new(0, 0, 0, 0)
title.Text = "SPEED DASH"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.BackgroundTransparency = 1
title.TextScaled = true
title.Parent = frame

local speedBox = Instance.new("TextBox")
speedBox.Size = UDim2.new(0.6, 0, 0, 30)
speedBox.Position = UDim2.new(0.2, 0, 0, 35)
speedBox.PlaceholderText = tostring(_G.MOVE_SPEED)
speedBox.Text = ""
speedBox.ClearTextOnFocus = false
speedBox.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
speedBox.TextColor3 = Color3.fromRGB(255, 255, 255)
speedBox.TextScaled = true
speedBox.Parent = frame

-- Actualizar velocidad
speedBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local val = tonumber(speedBox.Text)
        if val and val > 0 then
            _G.MOVE_SPEED = val
            print("Nueva velocidad:", _G.MOVE_SPEED)
        end
        speedBox.Text = ""
    end
end)

-- ===== GUI MOVIBLE =====
local dragging, dragInput, dragStart, startPos
local function update(input)
    local delta = input.Position - dragStart
    frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                               startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end

frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

game:GetService("UserInputService").InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        update(input)
    end
end)

-- ===== LÓGICA MOVIMIENTO =====
local Live = Workspace:WaitForChild("Live")
local animActive = false
local animConn

local function getMyModel()
    return Live:FindFirstChild(LocalPlayer.Name)
end

local function getRoot(model)
    return model:FindFirstChild("HumanoidRootPart")
        or model:FindFirstChild("Root")
        or model:FindFirstChild("Torso")
        or model.PrimaryPart
end

local function hookAnimations(model)
    local hum = model:FindFirstChildOfClass("Humanoid")
    if not hum then return end
    local animator = hum:FindFirstChildOfClass("Animator")
    if not animator then return end

    if animConn then animConn:Disconnect() end

    animConn = animator.AnimationPlayed:Connect(function(track)
        local animId = tostring(track.Animation.AnimationId:split("/")[3])
        if TARGET_ANIM_IDS[animId] then
            animActive = true
            track.Stopped:Connect(function()
                animActive = false
            end)
        end
    end)
end

-- INIT
local function init()
    local myModel = getMyModel()
    if not myModel then return end
    hookAnimations(myModel)
end

init()

-- respawn / reload
Live.ChildAdded:Connect(function(child)
    if child.Name == LocalPlayer.Name then
        task.wait(1)
        init()
    end
end)

-- Loop principal
RunService.RenderStepped:Connect(function(dt)
    if not animActive then return end

    local myModel = getMyModel()
    if not myModel then return end
    local myRoot = getRoot(myModel)
    if not myRoot then return end

    -- Mover hacia adelante
    myRoot.CFrame = myRoot.CFrame + myRoot.CFrame.LookVector * _G.MOVE_SPEED * dt
end)
