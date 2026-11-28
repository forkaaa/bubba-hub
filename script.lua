 --[[
    ULTIMATE COMBAT UTILITY (Game Detection + Loading Sequence)
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local Camera = Workspace.CurrentCamera

local LocalPlayer = Players.LocalPlayer
local TARGET_PLACE_ID = 13621938427
local IS_SUPPORTED = (game.PlaceId == TARGET_PLACE_ID)

-- Wait for the game's native loading to completely finish before doing anything
if not game:IsLoaded() then
    game.Loaded:Wait()
end
task.wait(0.5) -- Brief pause to let the game's scripts initialize

-- =========================================================
-- 1. CONFIGURATION & BYPASSES
-- =========================================================
local CONFIG = {
    ESP_Enabled = IS_SUPPORTED,
    Dodge_Enabled = IS_SUPPORTED,
    DodgeMode = "Normal",
    BoxColor = Color3.fromRGB(255, 255, 255),
    TracerColor = Color3.fromRGB(255, 50, 50),
    TextColor = Color3.fromRGB(255, 255, 255),
    TracerOrigin = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y),
    MaxTracerDistance = 100
}

-- BroadcastCamera Bypass (Delta specific)
local oldRequire = require
require = function(target)
    pcall(function()
        if typeof(target) == "Instance" and (target.Name == "BroadcastCamera" or (target.Parent and target.Parent.Name == "BroadcastCamera")) then
            local setIdentity = syn and syn.set_thread_identity or setidentity or setthreadcontext
            if setIdentity then pcall(setIdentity, 6) end
        end
    end)
    return oldRequire(target)
end

-- DashShared Require
local DashShared
if IS_SUPPORTED then
    local success, err = pcall(function()
        DashShared = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("DashShared"))
    end)
    if not success then warn("[AutoDodge] Failed to load DashShared: " .. tostring(err)) end
end

-- =========================================================
-- 2. UI CREATION & DETECTION
-- =========================================================
local gui = Instance.new("ScreenGui")
gui.Name = "CombatUtilityGui"
gui.ResetOnSpawn = false
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Loading Screen Frame
local loadingFrame = Instance.new("Frame")
loadingFrame.Size = UDim2.fromOffset(200, 50)
loadingFrame.Position = UDim2.new(0.5, -100, 0.5, -25)
loadingFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
loadingFrame.BorderSizePixel = 0
loadingFrame.Parent = gui
Instance.new("UICorner", loadingFrame).CornerRadius = UDim.new(0, 8)

local loadText = Instance.new("TextLabel")
loadText.Size = UDim2.new(1, 0, 1, 0)
loadText.BackgroundTransparency = 1
loadText.TextColor3 = Color3.fromRGB(255, 255, 255)
loadText.Font = Enum.Font.GothamBold
loadText.TextSize = 14
loadText.Text = "Scanning Environment..."
loadText.Parent = loadingFrame

-- Main UI Frame
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.fromOffset(200, 190)
mainFrame.Position = UDim2.new(0, 10, 0, 10)
mainFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
mainFrame.BackgroundTransparency = 0.2
mainFrame.BorderSizePixel = 0
mainFrame.Visible = false 
mainFrame.Parent = gui
Instance.new("UICorner", mainFrame).CornerRadius = UDim.new(0, 8)

local uiList = Instance.new("UIListLayout")
uiList.Padding = UDim.new(0, 5)
uiList.SortOrder = Enum.SortOrder.LayoutOrder
uiList.HorizontalAlignment = Enum.HorizontalAlignment.Center
uiList.Parent = mainFrame

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 10)
padding.Parent = mainFrame

local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.fromOffset(180, 20)
statusLabel.BackgroundTransparency = 1
statusLabel.Font = Enum.Font.GothamBold
statusLabel.TextSize = 13
statusLabel.LayoutOrder = 0
statusLabel.Parent = mainFrame

-- Detection Logic
task.spawn(function()
    task.wait(1) 
    if IS_SUPPORTED then
        loadText.Text = "Game Detected!"
        loadText.TextColor3 = Color3.fromRGB(40, 170, 70)
        statusLabel.Text = "Status: Supported Game"
        statusLabel.TextColor3 = Color3.fromRGB(40, 170, 70)
    else
        loadText.Text = "Unsupported Game"
        loadText.TextColor3 = Color3.fromRGB(170, 40, 40)
        statusLabel.Text = "Status: Unsupported"
        statusLabel.TextColor3 = Color3.fromRGB(170, 40, 40)
    end
    
    task.wait(1)
    loadingFrame:Destroy()
    mainFrame.Visible = true
end)

local function createButton(text, layoutOrder, width)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.fromOffset(width or 180, 30)
    btn.BackgroundColor3 = IS_SUPPORTED and Color3.fromRGB(40, 170, 70) or Color3.fromRGB(80, 80, 80)
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 14
    btn.Text = text
    btn.LayoutOrder = layoutOrder
    btn.Parent = mainFrame
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = btn
    return btn
end

local espBtn = createButton("ESP: " .. (CONFIG.ESP_Enabled and "ON" or "OFF"), 1)
local dodgeBtn = createButton("AutoDodge: " .. (CONFIG.Dodge_Enabled and "ON" or "OFF"), 2)

local modeFrame = Instance.new("Frame")
modeFrame.Size = UDim2.fromOffset(180, 30)
modeFrame.BackgroundTransparency = 1
modeFrame.LayoutOrder = 3
modeFrame.Parent = mainFrame

local modeLayout = Instance.new("UIListLayout")
modeLayout.FillDirection = Enum.FillDirection.Horizontal
modeLayout.Padding = UDim.new(0, 5)
modeLayout.Parent = modeFrame

local trashBtn = createButton("Trash", 4, 56)
trashBtn.Parent = modeFrame
trashBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)

local normalBtn = createButton("Normal", 5, 57)
normalBtn.Parent = modeFrame
normalBtn.BackgroundColor3 = IS_SUPPORTED and Color3.fromRGB(40, 170, 70) or Color3.fromRGB(80, 80, 80)

local blatantBtn = createButton("Blatant", 6, 57)
blatantBtn.Parent = modeFrame
blatantBtn.BackgroundColor3 = Color3.fromRGB(80, 80, 80)

local function UpdateDodgeButtons()
    if not IS_SUPPORTED then return end
    trashBtn.BackgroundColor3 = (CONFIG.DodgeMode == "Trash") and Color3.fromRGB(40, 170, 70) or Color3.fromRGB(80, 80, 80)
    normalBtn.BackgroundColor3 = (CONFIG.DodgeMode == "Normal") and Color3.fromRGB(40, 170, 70) or Color3.fromRGB(80, 80, 80)
    blatantBtn.BackgroundColor3 = (CONFIG.DodgeMode == "Blatant") and Color3.fromRGB(40, 170, 70) or Color3.fromRGB(80, 80, 80)
end

trashBtn.MouseButton1Click:Connect(function() if IS_SUPPORTED then CONFIG.DodgeMode = "Trash" UpdateDodgeButtons() end end)
normalBtn.MouseButton1Click:Connect(function() if IS_SUPPORTED then CONFIG.DodgeMode = "Normal" UpdateDodgeButtons() end end)
blatantBtn.MouseButton1Click:Connect(function() if IS_SUPPORTED then CONFIG.DodgeMode = "Blatant" UpdateDodgeButtons() end end)

espBtn.MouseButton1Click:Connect(function()
    if not IS_SUPPORTED then return end
    CONFIG.ESP_Enabled = not CONFIG.ESP_Enabled
    espBtn.Text = "ESP: " .. (CONFIG.ESP_Enabled and "ON" or "OFF")
    espBtn.BackgroundColor3 = CONFIG.ESP_Enabled and Color3.fromRGB(40, 170, 70) or Color3.fromRGB(170, 40, 40)
end)

dodgeBtn.MouseButton1Click:Connect(function()
    if not IS_SUPPORTED then return end
    CONFIG.Dodge_Enabled = not CONFIG.Dodge_Enabled
    dodgeBtn.Text = "AutoDodge: " .. (CONFIG.Dodge_Enabled and "ON" or "OFF")
    dodgeBtn.BackgroundColor3 = CONFIG.Dodge_Enabled and Color3.fromRGB(40, 170, 70) or Color3.fromRGB(170, 40, 40)
end)

-- =========================================================
-- 3. ESP & DODGE LOGIC
-- =========================================================
local Drawings = {}
local Billboards = {}
local Highlights = {}
local lastPerfectTimestamp = nil

local function CreateESP(player, char)
    if not IS_SUPPORTED or player == LocalPlayer then return end
    
    if not Drawings[player] then
        local box = Drawing.new("Square")
        box.Color = CONFIG.BoxColor
        box.Thickness = 1
        box.Filled = false
        box.Transparency = 1

        local tracer = Drawing.new("Line")
        tracer.Color = CONFIG.TracerColor
        tracer.Thickness = 1
        tracer.Transparency = 1

        Drawings[player] = { Box = box, Tracer = tracer }
    end

    local hrp = char:FindFirstChild("HumanoidRootPart")
    if hrp and not Highlights[player] then
        local highlight = Instance.new("Highlight")
        highlight.Name = "ESP_Highlight"
        highlight.Adornee = char
        highlight.FillTransparency = 1
        highlight.OutlineTransparency = 0
        highlight.OutlineColor = CONFIG.BoxColor
        highlight.DepthMode = Enum.HighlightDepthMode.Occluded
        highlight.Parent = char
        Highlights[player] = highlight
    end

    local head = char:FindFirstChild("Head")
    if head and not Billboards[player] then
        local bb = Instance.new("BillboardGui")
        bb.Name = "StyleESP"
        bb.Adornee = head
        bb.Size = UDim2.new(0, 150, 0, 30)
        bb.StudsOffset = Vector3.new(0, 2.8, 0)
        bb.AlwaysOnTop = true
        bb.Parent = head

        local text = Instance.new("TextLabel")
        text.Size = UDim2.new(1, 0, 1, 0)
        text.BackgroundTransparency = 1
        text.TextColor3 = CONFIG.TextColor
        text.Font = Enum.Font.GothamBold
        text.TextSize = 16
        text.Text = "Loading..."
        text.Parent = bb
        
        local stroke = Instance.new("UIStroke")
        stroke.Color = Color3.new(0, 0, 0)
        stroke.Thickness = 2
        stroke.Parent = text

        Billboards[player] = bb
    end
end

local function UpdateStyleText(player)
    local bb = Billboards[player]
    if not bb then return end
    local textLabel = bb:FindFirstChildOfClass("TextLabel")
    if not textLabel then return end

    local states = Workspace:FindFirstChild("States")
    if states then
        local playerState = states:FindFirstChild(player.Name)
        if playerState then
            local playerData = playerState:FindFirstChild("PlayerData")
            if playerData then
                local style = playerData:GetAttribute("Style") 
                if not style then
                    local styleObj = playerData:FindFirstChild("Style")
                    if styleObj then style = styleObj.Value end
                end
                textLabel.Text = style and tostring(style) or "No Style"
            end
        end
    end
end

local DashController = nil
local function SetupDodge(char)
    if not IS_SUPPORTED or not DashShared then return end
    pcall(function() DashController = DashShared.New({ Character = char }) end)
end

if IS_SUPPORTED then
    LocalPlayer.CharacterAdded:Connect(function(char) task.wait(1) SetupDodge(char) end)
    if LocalPlayer.Character then SetupDodge(LocalPlayer.Character) end
end

-- =========================================================
-- 4. MAIN RENDER LOOP
-- =========================================================
RunService.RenderStepped:Connect(function()
    if not IS_SUPPORTED then return end 

    local localChar = LocalPlayer.Character
    if not localChar or not localChar:FindFirstChild("HumanoidRootPart") then return end
    
    -- 1. AutoDodge
    if CONFIG.Dodge_Enabled and DashController and localChar:FindFirstChild("Humanoid") and localChar.Humanoid.Health > 0 then
        local perfect = localChar:GetAttribute("Perfect")
        if perfect and perfect ~= lastPerfectTimestamp then
            lastPerfectTimestamp = perfect
            local needed = localChar:GetAttribute("NeededDirection")
            if needed then
                if CONFIG.DodgeMode == "Trash" then
                    task.delay(0.2, function() pcall(function() DashController:TryDash({ Direction = needed }) end) end)
                elseif CONFIG.DodgeMode == "Normal" then
                    local randomDelay = math.random(10, 50) / 1000
                    task.delay(randomDelay, function() pcall(function() DashController:TryDash({ Direction = needed }) end) end)
                elseif CONFIG.DodgeMode == "Blatant" then
                    pcall(function() DashController:TryDash({ Direction = needed }) end)
                end
            end
        end
        if localChar:GetAttribute("Perfect") == nil then lastPerfectTimestamp = nil end
    end

    -- 2. ESP Logic
    if not CONFIG.ESP_Enabled then
        for _, d in pairs(Drawings) do d.Box.Visible = false d.Tracer.Visible = false end
        for _, h in pairs(Highlights) do h.Enabled = false end
        for _, b in pairs(Billboards) do b.Enabled = false end
        return 
    end

    local closestPlayer = nil
    local closestDistance = CONFIG.MaxTracerDistance
    
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character and player.Character:FindFirstChild("HumanoidRootPart") and player.Character:FindFirstChild("Humanoid") and player.Character.Humanoid.Health > 0 then
            local distance = (localChar.HumanoidRootPart.Position - player.Character.HumanoidRootPart.Position).Magnitude
            if distance < closestDistance then
                closestDistance = distance
                closestPlayer = player
            end
        end
    end

    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        
        local char = player.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        local humanoid = char and char:FindFirstChild("Humanoid")
        
        if hrp and humanoid and humanoid.Health > 0 then
            CreateESP(player, char)
            
            local drawings = Drawings[player]
            local highlight = Highlights[player]
            local bb = Billboards[player]
            
            local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            
            if onScreen and drawings then
                local height = (Camera:WorldToViewportPoint(hrp.Position + Vector3.new(0, 3, 0)).Y - Camera:WorldToViewportPoint(hrp.Position - Vector3.new(0, 2.5, 0)).Y)
                local width = height / 2
                
                drawings.Box.Size = Vector2.new(width, height)
                drawings.Box.Position = Vector2.new(screenPos.X - (width / 2), screenPos.Y - (height / 2))
                drawings.Box.Visible = true
                
                if player == closestPlayer then
                    drawings.Tracer.From = CONFIG.TracerOrigin
                    drawings.Tracer.To = Vector2.new(screenPos.X, screenPos.Y - (height / 2))
                    drawings.Tracer.Visible = true
                else
                    drawings.Tracer.Visible = false
                end
            else
                if drawings then
                    drawings.Box.Visible = false
                    drawings.Tracer.Visible = false
                end
            end
            
            if highlight then highlight.Enabled = true end
            if bb then bb.Enabled = true end
            
        else
            if Drawings[player] then
                Drawings[player].Box.Visible = false
                Drawings[player].Tracer.Visible = false
            end
            if Highlights[player] then Highlights[player].Enabled = false end
            if Billboards[player] then Billboards[player].Enabled = false end
        end
    end
end)

-- =========================================================
-- 5. CLEANUP
-- =========================================================
if IS_SUPPORTED then
    Players.PlayerAdded:Connect(function(player)
        player.CharacterAdded:Connect(function(char) task.wait(1) CreateESP(player, char) end)
    end)

    Players.PlayerRemoving:Connect(function(player)
        if Drawings[player] then Drawings[player].Box:Remove() Drawings[player].Tracer:Remove() Drawings[player] = nil end
        if Billboards[player] then Billboards[player]:Destroy() Billboards[player] = nil end
        if Highlights[player] then Highlights[player]:Destroy() Highlights[player] = nil end
    end)

    task.spawn(function()
        while task.wait(1) do
            if CONFIG.ESP_Enabled then
                for _, player in ipairs(Players:GetPlayers()) do
                    if player ~= LocalPlayer and player.Character then UpdateStyleText(player) end
                end
            end
        end
    end)
end
