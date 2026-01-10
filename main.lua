-- Hizmetler
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local Debris = game:GetService("Debris")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local hrp = character:WaitForChild("HumanoidRootPart")
local humanoid = character:WaitForChild("Humanoid")

-- GUI CORE (orijinal, bozulmadan)
local function round(obj, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = obj
end

local function stroke(obj, col, th)
    local s = Instance.new("UIStroke")
    s.Color = col
    s.Thickness = th
    s.Parent = obj
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "7fHubV6"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 999
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
screenGui.Parent = player:WaitForChild("PlayerGui")

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 420, 0, 520)
mainFrame.Position = UDim2.new(0.015, 0, 0.06, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(22, 22, 32)
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui
round(mainFrame, 14)
stroke(mainFrame, Color3.fromRGB(90, 180, 255), 2)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 48)
title.Position = UDim2.new(0, 10, 0, 8)
title.BackgroundTransparency = 1
title.Text = "7/f HUB v6 – Steal a Magic"
title.Font = Enum.Font.GothamBold
title.TextSize = 22
title.TextColor3 = Color3.fromRGB(210, 255, 210)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = mainFrame

-- Drag
do
    local dragging, dragStart, startPos = false
    mainFrame.InputBegan:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = i.Position
            startPos = mainFrame.Position
        end
    end)
    UserInputService.InputEnded:Connect(function(i)
        if i.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    UserInputService.InputChanged:Connect(function(i)
        if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = i.Position - dragStart
            mainFrame.Position = UDim2.new(
                startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- Tabs
local tabs, tabButtons = {}, {}
local TAB_Y = 64

local function createTab(name, index)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.5, -12, 0, 42)
    btn.Position = UDim2.new(index == 1 and 0 or 0.5, index == 1 and 8 or 4, 0, TAB_Y)
    btn.BackgroundColor3 = index == 1 and Color3.fromRGB(0,170,0) or Color3.fromRGB(40,40,60)
    btn.Text = name
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 15
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Parent = mainFrame
    round(btn, 8)

    local tab = Instance.new("Frame")
    tab.Size = UDim2.new(1, -20, 1, -(TAB_Y + 60))
    tab.Position = UDim2.new(0, 10, 0, TAB_Y + 52)
    tab.BackgroundTransparency = 1
    tab.Visible = index == 1
    tab.Parent = mainFrame

    tabs[name] = tab
    table.insert(tabButtons, btn)

    btn.MouseButton1Click:Connect(function()
        for _, t in pairs(tabs) do t.Visible = false end
        for _, b in pairs(tabButtons) do b.BackgroundColor3 = Color3.fromRGB(40,40,60) end
        tab.Visible = true
        btn.BackgroundColor3 = Color3.fromRGB(0,170,0)
    end)

    return tab
end

local playersTab = createTab("👥 Players & Base", 1)
local hacksTab   = createTab("⚡ Hacks & Magic", 2)

-- Status Label
local statusLabel = Instance.new("TextLabel")
statusLabel.Size = UDim2.new(0.9, 0, 0, 30)
statusLabel.Position = UDim2.new(0.05, 0, 0.05, 0)
statusLabel.BackgroundTransparency = 1
statusLabel.Text = "Status: Bekleniyor..."
statusLabel.TextColor3 = Color3.fromRGB(255, 200, 100)
statusLabel.Font = Enum.Font.GothamSemibold
statusLabel.TextSize = 14
statusLabel.Parent = playersTab

-- Refresh & Steal Buttons
local refreshBtn = Instance.new("TextButton")
refreshBtn.Size = UDim2.new(0.9, 0, 0, 45)
refreshBtn.Position = UDim2.new(0.05, 0, 0.1, 0)
refreshBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
refreshBtn.TextColor3 = Color3.new(1,1,1)
refreshBtn.Font = Enum.Font.GothamBold
refreshBtn.TextSize = 16
refreshBtn.Text = "🔄 REFRESH PLAYERS"
round(refreshBtn, 8)
refreshBtn.Parent = playersTab

local stealBtn = Instance.new("TextButton")
stealBtn.Size = UDim2.new(0.9, 0, 0, 50)
stealBtn.Position = UDim2.new(0.05, 0, 0.92, -60)
stealBtn.BackgroundColor3 = Color3.fromRGB(255, 60, 60)
stealBtn.TextColor3 = Color3.new(1,1,1)
stealBtn.Font = Enum.Font.GothamBold
stealBtn.TextSize = 18
stealBtn.Text = "🚀 TEKTE ÇAL (Seçilenler)"
round(stealBtn, 8)
stealBtn.Parent = playersTab

-- Scroll Frames
local playerScroll = Instance.new("ScrollingFrame")
playerScroll.Size = UDim2.new(0.9, 0, 0.35, 0)
playerScroll.Position = UDim2.new(0.05, 0, 0.2, 0)
playerScroll.BackgroundTransparency = 1
playerScroll.ScrollBarThickness = 6
playerScroll.Parent = playersTab

local itemScroll = Instance.new("ScrollingFrame")
itemScroll.Size = UDim2.new(0.9, 0, 0.3, 0)
itemScroll.Position = UDim2.new(0.05, 0, 0.55, 0)
itemScroll.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
itemScroll.ScrollBarThickness = 4
round(itemScroll, 8)
itemScroll.Parent = playersTab

-- Base Bulma (TextLabel + OwnerValue)
local function findBase(plr)
    statusLabel.Text = "Base aranıyor: " .. plr.Name .. "..."
    print("[BASE SCAN] " .. plr.Name .. " için tarama başladı")

    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("Folder") then
            -- TextLabel check (plaka/yazı)
            local label = obj:FindFirstChildWhichIsA("TextLabel", true)
            if label and label.Text:lower():find(plr.Name:lower()) then
                print("  TextLabel match bulundu: " .. obj:GetFullName() .. " → " .. label.Text)
                return obj
            end

            -- OwnerValue check
            local ownerVal = obj:FindFirstChild("Owner") or obj:FindFirstChild("OwnerValue")
            if ownerVal and (ownerVal.Value == plr or (ownerVal.Value and ownerVal.Value.Name == plr.Name)) then
                print("  OwnerValue match bulundu: " .. obj:GetFullName())
                return obj
            end
        end
    end

    statusLabel.Text = "Base BULUNAMADI :("
    print("[BASE SCAN] Hiçbir şey bulunamadı")
    return nil
end

-- Items (ProximityPrompt'lu)
local function getItems(base)
    local items = {}
    if base then
        for _, desc in pairs(base:GetDescendants()) do
            if desc:IsA("ProximityPrompt") and desc.Enabled then
                local part = desc.Parent
                if part:IsA("BasePart") or part:IsA("Model") then
                    table.insert(items, {name = part.Name or "Item", part = part, prompt = desc})
                end
            end
        end
    end
    return items
end

-- Player List Update
local function updatePlayers()
    for _, btn in pairs(playerBtns) do btn:Destroy() end
    playerBtns = {}
    local layout = Instance.new("UIListLayout", playerScroll)
    layout.Padding = UDim.new(0, 5)

    for _, plr in pairs(Players:GetPlayers()) do
        if plr ~= player then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, 0, 0, 45)
            btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
            btn.Text = plr.Name
            btn.TextColor3 = Color3.new(1,1,1)
            btn.Font = Enum.Font.GothamSemibold
            btn.TextSize = 16
            btn.Parent = playerScroll
            round(btn, 8)
            table.insert(playerBtns, btn)

            btn.MouseButton1Click:Connect(function()
                selectedPlayer = plr
                selectedBase = findBase(plr)
                selectedItems = {}

                if selectedBase then
                    statusLabel.Text = "Base BULUNDU! Önüne ışınlanıyor... " .. selectedBase:GetFullName()
                    -- AUTO TP base önüne
                    local pivot = selectedBase.PrimaryPart and selectedBase.PrimaryPart.CFrame or selectedBase:GetPivot()
                    hrp.CFrame = pivot * CFrame.new(15, 10, 0)  -- 15 unit önde, 10 yükseklik

                    local items = getItems(selectedBase)
                    for _, tog in pairs(itemBtns) do tog:Destroy() end
                    itemBtns = {}

                    local ilayout = Instance.new("UIListLayout", itemScroll)
                    ilayout.Padding = UDim.new(0, 4)

                    for _, item in pairs(items) do
                        local tog = Instance.new("TextButton")
                        tog.Size = UDim2.new(1, 0, 0, 35)
                        tog.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
                        tog.Text = "☐ " .. item.name
                        tog.TextColor3 = Color3.new(1,1,1)
                        tog.Font = Enum.Font.Gotham
                        tog.TextSize = 14
                        tog.Parent = itemScroll
                        round(tog, 6)
                        table.insert(itemBtns, tog)

                        tog.MouseButton1Click:Connect(function()
                            if selectedItems[item] then
                                selectedItems[item] = nil
                                tog.Text = "☐ " .. item.name
                                tog.BackgroundColor3 = Color3.fromRGB(60,60,80)
                            else
                                selectedItems[item] = true
                                tog.Text = "☑ " .. item.name
                                tog.BackgroundColor3 = Color3.fromRGB(0,180,0)
                            end
                        end)
                    end
                else
                    statusLabel.Text = "Base bulunamadı, F9'a bak!"
                end
            end)
        end
    end
    playerScroll.CanvasSize = UDim2.new(0,0,0, layout.AbsoluteContentSize.Y + 10)
end

refreshBtn.MouseButton1Click:Connect(updatePlayers)

stealBtn.MouseButton1Click:Connect(function()
    if not selectedBase or not next(selectedItems) then
        statusLabel.Text = "Seçili item/base yok!"
        return
    end

    statusLabel.Text = "Çalınıyor... (" .. #selectedItems .. " item)"
    spawn(function()
        toggleNoclip(true)
        for item, _ in pairs(selectedItems) do
            hrp.CFrame = item.part.CFrame * CFrame.new(0, 5, 0)
            task.wait(0.3)
            fireproximityprompt(item.prompt)
            print("Çalındı: " .. item.name)
        end
        toggleNoclip(false)
        statusLabel.Text = "Çalma TAMAM! ✅"
    end)
end)

-- Hacks Tab (fly, noclip, auto prompt, bring magic)
local function toggleNoclip(state)
    if conns.noclip then conns.noclip:Disconnect() end
    if state then
        conns.noclip = RunService.Stepped:Connect(function()
            for _, part in pairs(character:GetDescendants()) do
                if part:IsA("BasePart") then part.CanCollide = false end
            end
        end)
    end
end

local function toggleFly(state)
    if conns.fly then conns.fly:Disconnect() end
    if hrp:FindFirstChild("BodyVelocity") then hrp.BodyVelocity:Destroy() end
    if hrp:FindFirstChild("BodyGyro") then hrp.BodyGyro:Destroy() end
    if state then
        local bv = Instance.new("BodyVelocity", hrp)
        bv.MaxForce = Vector3.new(1e9,1e9,1e9)
        local bg = Instance.new("BodyGyro", hrp)
        bg.MaxTorque = Vector3.new(1e9,1e9,1e9)
        conns.fly = RunService.Heartbeat:Connect(function()
            local cam = workspace.CurrentCamera
            bg.CFrame = cam.CFrame
            local vel = Vector3.new()
            if UserInputService:IsKeyDown(Enum.KeyCode.W) then vel += cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then vel -= cam.CFrame.LookVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then vel -= cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then vel += cam.CFrame.RightVector end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) then vel += Vector3.new(0,1,0) end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then vel -= Vector3.new(0,1,0) end
            bv.Velocity = vel * 70
        end)
    end
end

local function toggleInstantPrompt(state)
    if conns.prompt then conns.prompt:Disconnect() end
    if state then
        conns.prompt = RunService.Heartbeat:Connect(function()
            for _, pr in pairs(workspace:GetDescendants()) do
                if pr:IsA("ProximityPrompt") and pr.Enabled then fireproximityprompt(pr) end
            end
        end)
    end
end

local function autoBringMagic()
    local closest, dist = nil, math.huge
    for _, pr in pairs(workspace:GetDescendants()) do
        if pr:IsA("ProximityPrompt") and pr.Enabled and pr.Parent:IsA("BasePart") then
            local d = (hrp.Position - pr.Parent.Position).Magnitude
            if d < dist and d < 600 then closest = {part=pr.Parent, prompt=pr, name=pr.Parent.Name}; dist = d end
        end
    end
    if closest then
        closest.part.Anchored = false
        local bp = Instance.new("BodyPosition", closest.part)
        bp.MaxForce = Vector3.new(1e5,1e5,1e5)
        bp.Position = hrp.Position + Vector3.new(0,3,5)
        Debris:AddItem(bp, 3)
        task.wait(1.2)
        fireproximityprompt(closest.prompt)
        closest.part.Anchored = true
        statusLabel.Text = "Magic getirildi & çalındı: " .. closest.name
    else
        statusLabel.Text = "Yakın magic yok!"
    end
end

-- Hacks Butonları
local y = 20
local hacks = {
    {name="✈️ Fly", func=toggleFly},
    {name="👻 Noclip", func=toggleNoclip},
    {name="🚪 Auto Interact", func=toggleInstantPrompt}
}

for _, h in ipairs(hacks) do
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 50)
    btn.Position = UDim2.new(0.05, 0, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)
    btn.TextColor3 = Color3.new(1,1,1)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 16
    btn.Text = h.name .. ": OFF"
    round(btn, 8)
    btn.Parent = hacksTab

    local enabled = false
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        btn.Text = h.name .. ": " .. (enabled and "ON" or "OFF")
        btn.BackgroundColor3 = enabled and Color3.fromRGB(0,200,0) or Color3.fromRGB(200,0,0)
        h.func(enabled)
    end)
    y = y + 60
end

-- Auto Bring Magic
local bringBtn = Instance.new("TextButton")
bringBtn.Size = UDim2.new(0.9, 0, 0, 55)
bringBtn.Position = UDim2.new(0.05, 0, 0, y)
bringBtn.BackgroundColor3 = Color3.fromRGB(255, 140, 0)
bringBtn.TextColor3 = Color3.new(1,1,1)
bringBtn.Font = Enum.Font.GothamBold
bringBtn.TextSize = 17
bringBtn.Text = "🎯 AUTO BRING MAGIC"
round(bringBtn, 8)
bringBtn.Parent = hacksTab
bringBtn.MouseButton1Click:Connect(autoBringMagic)

-- Respawn Fix
player.CharacterAdded:Connect(function(new)
    character = new
    hrp = new:WaitForChild("HumanoidRootPart")
    humanoid = new:WaitForChild("Humanoid")
end)

-- Başlangıç
updatePlayers()
print("7/f HUB v6 LOADED! Base scan güçlendirildi, F9'a bak 😈")
