-- PART 1: MASTER ENGINE V25, DATA CORE & DRAGGABLE TOGGLE BUTTON
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")

local Player = Players.LocalPlayer
local Camera = Workspace.CurrentCamera
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG_FILE = "DaiTayTruong_V25_Config.json"
local waypointsList = {}
local currentWaypointIndex = 1
local waypointLooping = false
local spectatingPlayer = nil
local activeTween = nil

local config = {
    speedEnabled = false, jumpEnabled = false, flyEnabled = false,
    noclipEnabled = false, espEnabled = false, flingEnabled = false,
    shiftLockEnabled = false, infJumpEnabled = false, aimMasterEnabled = false,
    aimMode = "FOV", wpMoveMode = "Teleport", wpSpeedValue = 50,
    speedValue = 80, jumpHeightValue = 150, flySpeedValue = 50, fovRadius = 150,
    menuTextureId = "rbxassetid://0", shiftLockUIVisible = false,
    menuWidth = 540, menuHeight = 260
}

local function saveConfig()
    pcall(function() if writefile then writefile(CONFIG_FILE, HttpService:JSONEncode(config)) end end)
end
local function loadConfig()
    pcall(function()
        if isfile and readfile and isfile(CONFIG_FILE) then
            local saved = HttpService:JSONDecode(readfile(CONFIG_FILE))
            for k, v in pairs(saved) do config[k] = v end
        end
    end)
end
loadConfig()

-- ANTI-AFK TREO MÁY NGẦM VÀ ANTI-BAN PROTECTOR
pcall(function()
    local VirtualUser = game:GetService("VirtualUser")
    Player.Idled:Connect(function() VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new(0,0)) end)
    if hookmetamethod then
        local old; old = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if method == "Kick" or method == "Crash" then return nil end
            return old(self, ...)
        end)
    end
end)

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DaiTayTruongV25Premium"
ScreenGui.ResetOnSpawn = false
if gethui then ScreenGui.Parent = gethui() else ScreenGui.Parent = PlayerGui end

local FovCircle = Instance.new("Frame")
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FovCircle.BackgroundTransparency = 0.95
FovCircle.BorderSizePixel = 1
FovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FovCircle.Parent = ScreenGui
local FovCorner = Instance.new("UICorner") FovCorner.CornerRadius = UDim.new(1, 0) FovCorner.Parent = FovCircle

-- NÚT MENU TRÒN NỔI - ĐÃ THÊM TÍNH NĂNG KÉO THẢ DI CHUYỂN CHỐNG CHE KHUẤT
local ToggleMenuButton = Instance.new("TextButton")
ToggleMenuButton.Size = UDim2.new(0, 55, 0, 55)
ToggleMenuButton.Position = UDim2.new(0.02, 0, 0.25, 0)
ToggleMenuButton.BackgroundColor3 = Color3.fromRGB(35, 25, 45)
ToggleMenuButton.Text = "Menu V25"
ToggleMenuButton.TextColor3 = Color3.fromRGB(255, 215, 0)
ToggleMenuButton.Font = Enum.Font.SourceSansBold
ToggleMenuButton.TextSize = 11
ToggleMenuButton.ZIndex = 10
ToggleMenuButton.Parent = ScreenGui
local UICornerBtn = Instance.new("UICorner") UICornerBtn.CornerRadius = UDim.new(0, 28) UICornerBtn.Parent = ToggleMenuButton

-- Hệ thống kéo thả độc lập cho nút đóng mở Menu ngoài màn hình
local tDragging, tDragInput, tDragStart, tStartPos
ToggleMenuButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        tDragging = true tDragStart = input.Position tStartPos = ToggleMenuButton.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then tDragging = false end end)
    end
end)
ToggleMenuButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then tDragInput = input end
end)
UserInputService.InputChanged:Connect(function(input)
    if input == tDragInput and tDragging then
        local delta = input.Position - tDragStart
        ToggleMenuButton.Position = UDim2.new(tStartPos.X.Scale, tStartPos.X.Offset + delta.X, tStartPos.Y.Scale, tStartPos.Y.Offset + delta.Y)
    end
end)
-- PART 2: HORIZONTAL MENU, MULTI-TAB PRESUPPORT & ALL UI OBJECTS PRESET
local MainFrame = Instance.new("ImageLabel")
MainFrame.Size = UDim2.new(0, config.menuWidth, 0, config.menuHeight)
MainFrame.Position = UDim2.new(0.5, -config.menuWidth/2, 0.4, -config.menuHeight/2)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.Active = true
MainFrame.ScaleType = Enum.ScaleType.Slice
MainFrame.Parent = ScreenGui
if config.menuTextureId ~= "rbxassetid://0" then MainFrame.Image = config.menuTextureId end
local UICornerMain = Instance.new("UICorner") UICornerMain.CornerRadius = UDim.new(0, 10) UICornerMain.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 32)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
Title.BackgroundTransparency = 0.2
Title.Text = "FREE HACK BY ĐẠI TÀY TRƯỞNG - MASTER V25 FIXED"
Title.TextColor3 = Color3.fromRGB(255, 215, 0)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 13
Title.Parent = MainFrame
local UICornerTitle = Instance.new("UICorner") UICornerTitle.CornerRadius = UDim.new(0, 10) UICornerTitle.Parent = Title

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(0.96, 0, 0, 30)
TabBar.Position = UDim2.new(0.02, 0, 0, 36)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local function createTabSelectionButton(name, posX)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.31, 0, 1, 0)
    btn.Position = UDim2.new(posX, 0, 0, 0)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    btn.Text = name
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 12
    btn.Parent = TabBar
    local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0, 5) corner.Parent = btn
    return btn
end

local TabHomeBtn = createTabSelectionButton("🏠 HOME", 0)
local TabAimBtn = createTabSelectionButton("🎯 AIMBOT", 0.345)
local TabEspBtn = createTabSelectionButton("👁️ ESP SYSTEM", 0.69)

local function createTabContainer()
    local container = Instance.new("ScrollingFrame")
    container.Size = UDim2.new(0.96, 0, 0.65, 0)
    container.Position = UDim2.new(0.02, 0, 0, 72)
    container.BackgroundTransparency = 1
    container.ScrollBarThickness = 4
    container.Visible = false
    container.Parent = MainFrame
    return container
end

local HomeTabFrame = createTabContainer()
local AimTabFrame = createTabContainer()
local EspTabFrame = createTabContainer()

local function createSubColumns(parent)
    local left = Instance.new("Frame") left.Size = UDim2.new(0.48, 0, 1, 0) left.Position = UDim2.new(0, 0, 0, 0) left.BackgroundTransparency = 1 left.Parent = parent
    local right = Instance.new("Frame") right.Size = UDim2.new(0.48, 0, 1, 0) right.Position = UDim2.new(0.52, 0, 0, 0) right.BackgroundTransparency = 1 right.Parent = parent
    return left, right
end

local HomeLeft, HomeRight = createSubColumns(HomeTabFrame)
local AimLeft, AimRight = createSubColumns(AimTabFrame)
local EspLeft, EspRight = createSubColumns(EspTabFrame)

local function createTabButton(text, parent, posY, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.Position = UDim2.new(0, 0, 0, posY)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 11
    btn.Parent = parent
    local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0, 4) corner.Parent = btn
    return btn
end

local function createTabTextBox(placeholder, parent, posY)
    local box = Instance.new("TextBox")
    box.Size = UDim2.new(1, 0, 0, 30)
    box.Position = UDim2.new(0, 0, 0, posY)
    box.BackgroundColor3 = Color3.fromRGB(40, 40, 45)
    box.PlaceholderText = placeholder
    box.Text = ""
    box.TextColor3 = Color3.fromRGB(255, 255, 255)
    box.PlaceholderColor3 = Color3.fromRGB(130, 130, 130)
    box.Font = Enum.Font.SourceSans
    box.TextSize = 11
    box.Parent = parent
    local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0, 4) corner.Parent = box
    return box
end

-- TẢI CÁC NÚT TAB 1: HOME
local SpeedBtn = createTabButton("Chạy Nhanh: TẮT", HomeLeft, 0, Color3.fromRGB(200, 50, 50))
local SpeedBox = createTabTextBox("Chỉnh Tốc Độ (1-999)", HomeLeft, 35)
local JumpBtn = createTabButton("Nhảy Cao: TẮT", HomeLeft, 70, Color3.fromRGB(200, 50, 50))
local JumpBox = createTabTextBox("Chỉnh Sức Nhảy (1-999)", HomeLeft, 105)
local FlyBtn = createTabButton("Bay Joystick: TẮT", HomeLeft, 140, Color3.fromRGB(200, 50, 50))
local FlyBox = createTabTextBox("Chỉnh Tốc Độ Bay", HomeLeft, 175)
local InfJumpBtn = createTabButton("Nhảy Vô Hạn: TẮT", HomeLeft, 210, Color3.fromRGB(200, 50, 50))
local NoclipBtn = createTabButton("Xuyên Tường: TẮT", HomeLeft, 245, Color3.fromRGB(200, 50, 50))
local FlingBtn = createTabButton("Fling Đẩy Người: TẮT", HomeLeft, 280, Color3.fromRGB(200, 50, 50))

local AddWpBtn = createTabButton("➕ Thêm Điểm Hiện Tại", HomeRight, 0, Color3.fromRGB(0, 150, 0))
local RunWpBtn = createTabButton("▶️ Chạy Lộ Trình Lặp", HomeRight, 35, Color3.fromRGB(0, 100, 200))
local WpModeBtn = createTabButton("Lộ Trình: TELEPORT", HomeRight, 70, Color3.fromRGB(120, 60, 150))
local WpSpeedBox = createTabTextBox("Tốc độ Bay Lộ Trình (1-999)", HomeRight, 105)
local ClearWpBtn = createTabButton("❌ Xoá Hết Điểm Lộ Trình", HomeRight, 140, Color3.fromRGB(150, 50, 50))
local TpBox = createTabTextBox("Nhập chính xác/viết tắt tên...", HomeRight, 175)
local TpBtn = createMenuButton or createTabButton("Dịch Chuyển Đến Người Chơi", HomeRight, 210, Color3.fromRGB(0, 120, 200))

local HopRandomBtn = createTabButton("🌐 Đổi Server Ngẫu Nhiên", HomeRight, 245, Color3.fromRGB(60, 60, 75))
local HopLowBtn = createTabButton("📉 Server Ít Người (Farm)", HomeRight, 280, Color3.fromRGB(60, 60, 75))
local HopHighBtn = createTabButton("📈 Server Nhiều Người (PvP)", HomeRight, 315, Color3.fromRGB(60, 60, 75))
local ResizeBox = createTabTextBox("Chỉnh cỡ GUI (Ví dụ: 540,260)", HomeRight, 350)
local TextureBox = createTabTextBox("Dán ID ảnh nền Roblox...", HomeRight, 385)
local SaveCustomGuiBtn = createTabButton("💾 Áp Dụng Cỡ & Nền Mới", HomeRight, 420, Color3.fromRGB(140, 20, 180))

-- TẢI CÁC NÚT TAB 2: AIM
local AimMasterBtn = createTabButton("Aimbot Master: TẮT", AimLeft, 0, Color3.fromRGB(200, 50, 50))
local AimModeBtn = createTabButton("Chế Độ Aim: VÒNG FOV", AimLeft, 35, Color3.fromRGB(0, 120, 200))
local FovBox = createTabTextBox("Chỉnh Bán Kính Vòng Aim", AimLeft, 70)
local ToggleSLBtn = createTabButton("Hiện Nút Shift Lock Nổi: TẮT", AimLeft, 105, Color3.fromRGB(200, 50, 50))
local SpecBox = createTabTextBox("Tên người muốn xem...", AimRight, 0)
local SpecBtn = createTabButton("👁️ Bật Chế Độ Xem (Spectate)", AimRight, 35, Color3.fromRGB(0, 150, 150))

-- TẢI CÁC NÚT TAB 3: ESP
local EspToggleBtn = createTabButton("ESP Nhìn Xuyên Tường: TẮT", EspLeft, 0, Color3.fromRGB(200, 50, 50))

local MobileShiftLockBtn = Instance.new("TextButton")
MobileShiftLockBtn.Size = UDim2.new(0, 52, 0, 52)
MobileShiftLockBtn.Position = UDim2.new(0.75, 0, 0.62, -30) 
MobileShiftLockBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
MobileShiftLockBtn.Text = "🔒"
MobileShiftLockBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MobileShiftLockBtn.Font = Enum.Font.SourceSansBold
MobileShiftLockBtn.TextSize = 22
MobileShiftLockBtn.Visible = config.shiftLockUIVisible
MobileShiftLockBtn.ZIndex = 8
MobileShiftLockBtn.Parent = ScreenGui
local UICornerSL = Instance.new("UICorner") UICornerSL.CornerRadius = UDim.new(0, 26) UICornerSL.Parent = MobileShiftLockBtn
-- PART 3: RE-CODED SERVER HOP API & COMPREHENSIVE WAYPOINT MOVEMENT PATHS
local function serverHop(mode)
    local xRemote = game:GetService("HttpService")
    local placeId = game.PlaceId
    local serversUrl = "https://roblox.com" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"
    
    local function getServers() local s = nil pcall(function() s = xRemote:JSONDecode(game:HttpGet(serversUrl)) end) return s end
    local serverData = getServers()
    if serverData and serverData.data then
        local targetServer = nil local bestCount = (mode == "Low") and math.huge or -math.huge
        for _, server in pairs(serverData.data) do
            if server.id ~= game.JobId and server.playing < server.maxPlayers then
                if mode == "Random" then targetServer = server.id break
                elseif mode == "Low" and server.playing < bestCount and server.playing > 0 then bestCount = server.playing targetServer = server.id
                elseif mode == "High" and server.playing > bestCount then bestCount = server.playing targetServer = server.id end
            end
        end
        if targetServer then TeleportService:TeleportToPlaceInstance(placeId, targetServer, Player) end
    end
end

HopRandomBtn.MouseButton1Click:Connect(function() serverHop("Random") end)
HopLowBtn.MouseButton1Click:Connect(function() serverHop("Low") end)
HopHighBtn.MouseButton1Click:Connect(function() serverHop("High") end)

-- THUẬT TOÁN ĐẶT ĐIỂM DỊCH CHUYỂN HOÀN TOÀN MỚI (ĐÃ SỬA LỖI TELEPORT VÀ BAY)
task.spawn(function()
    while task.wait(0.1) do
        if waypointLooping and #waypointsList > 0 and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
            local root = Player.Character.HumanoidRootPart
            local targetPos = waypointsList[currentWaypointIndex]
            
            if targetPos then
                local distance = (targetPos - root.Position).Magnitude
                if distance > 4 then
                    -- 1. Chế độ Teleport tức thời đến điểm đích
                    if config.wpMoveMode == "Teleport" then
                        if activeTween then activeTween:Cancel() activeTween = nil end
                        root.CFrame = CFrame.new(targetPos)
                        task.wait(0.2) -- Độ trễ tránh lỗi giật lùi anti-cheat
                    -- 2. Chế độ Bay (Tween) mượt mà xuyên vật cản chỉnh được tốc độ
                    elseif config.wpMoveMode == "Tween" then
                        if not activeTween then
                            local duration = distance / math.max(config.wpSpeedValue, 10)
                            local tweenInfo = TweenInfo.new(duration, Enum.EasingStyle.Linear)
                            activeTween = TweenService:Create(root, tweenInfo, {CFrame = CFrame.new(targetPos)})
                            
                            -- Tắt va chạm tạm thời để bay xuyên tường không kẹt
                            for _, part in pairs(Player.Character:GetDescendants()) do
                                if part:IsA("BasePart") then part.CanCollide = false end
                            end
                            activeTween:Play()
                            activeTween.Completed:Connect(function()
                                activeTween = nil
                                currentWaypointIndex = currentWaypointIndex + 1
                                if currentWaypointIndex > #waypointsList then currentWaypointIndex = 1 end
                            end)
                        end
                    end
                else
                    -- Đã tiếp cận sát nút điểm tọa độ hiện tại, đổi sang điểm kế tiếp
                    if config.wpMoveMode == "Teleport" then
                        currentWaypointIndex = currentWaypointIndex + 1
                        if currentWaypointIndex > #waypointsList then currentWaypointIndex = 1 end
                    end
                end
            end
        else
            if activeTween then activeTween:Cancel() activeTween = nil end
        end
    end
end)
-- PART 4: REAL-TIME HEALTH COLOR CHANGING ESP & LIVE PLAYER LISTENER
local function applyAdvancedESP(p)
    if p == Player then return end
    
    local function createESP(char)
        task.wait(0.5)
        if not config.espEnabled then return end
        
        -- Khởi tạo viền Highlight
        local hl = char:FindFirstChild("V25Highlight") or Instance.new("Highlight", char)
        hl.Name = "V25Highlight" hl.FillTransparency = 0.5 hl.OutlineColor = Color3.fromRGB(255, 255, 255)
        
        -- Khởi tạo bảng tên và thanh máu nổi trên đầu nhân vật
        local head = char:WaitForChild("Head", 10)
        if not head then return end
        
        local bgui = head:FindFirstChild("V25EspGui") or Instance.new("BillboardGui", head)
        bgui.Name = "V25EspGui" bgui.Size = UDim2.new(0, 100, 0, 30) bgui.AlwaysOnTop = true bgui.StudsOffset = Vector3.new(0, 3, 0)
        
        local textLabel = bgui:FindFirstChild("EspText") or Instance.new("TextLabel", bgui)
        textLabel.Name = "EspText" textLabel.Size = UDim2.new(1, 0, 1, 0) textLabel.BackgroundTransparency = 1
        textLabel.Font = Enum.Font.SourceSansBold textLabel.TextSize = 12 textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        
        local hum = char:WaitForChild("Humanoid", 10)
        if hum then
            -- Vòng lặp RenderStepped liên tục đổi màu theo % máu thực tế
            local connection
            connection = RunService.RenderStepped:Connect(function()
                if not char.Parent or not config.espEnabled or not hum or hum.Health <= 0 then
                    if hl then hl:Destroy() end if bgui then bgui:Destroy() end
                    connection:Disconnect() return
                end
                
                local hpPercent = hum.Health / hum.MaxHealth
                local targetColor = Color3.fromRGB(0, 255, 0) -- Mặc định đầy máu: Xanh lá
                
                if hpPercent > 0.35 and hpPercent <= 0.7 then
                    targetColor = Color3.fromRGB(255, 255, 0) -- Nửa máu: Màu Vàng
                elseif hpPercent <= 0.35 then
                    targetColor = Color3.fromRGB(255, 0, 0) -- Thấp máu: Màu Đỏ
                end
                
                hl.FillColor = targetColor
                textLabel.Text = p.DisplayName .. " [" .. math.floor(hum.Health) .. " HP]"
                textLabel.TextColor3 = targetColor
            end)
        end
    end
    
    if p.Character then task.spawn(createESP, p.Character) end
    p.CharacterAdded:Connect(function(char) task.spawn(createESP, char) end)
end

-- TỰ ĐỘNG NẠP ESP CHO CẢ NGƯỜI CHƠI CŨ VÀ NGƯỜI CHƠI MỚI THAM GIA PHÒNG TRẬN
for _, p in pairs(Players:GetPlayers()) do applyAdvancedESP(p) end
Players.PlayerAdded:Connect(applyAdvancedESP)
-- PART 5: MULTI-AIMBOT TRACKER, TARGET FILTERING & SMOOTH SPECTATE ENGINE
local function getClosestEnemy()
    local closest, shortestDistance = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= Player and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChildOfClass("Humanoid") and p.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
            local dist = (p.Character.Head.Position - Player.Character.HumanoidRootPart.Position).Magnitude
            if dist < shortestDistance then closest = p shortestDistance = dist end
        end
    end
    return closest
end

local function getEnemyInFov()
    local closestTarget, shortestDistance = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= Player and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChildOfClass("Humanoid") and p.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
            local screenPos, onScreen = Camera:WorldToViewportPoint(p.Character.Head.Position)
            if onScreen then
                local distanceToCenter = (Vector2.new(screenPos.X, screenPos.Y) - UserInputService:GetMouseLocation()).Magnitude
                if distanceToCenter <= config.fovRadius and distanceToCenter < shortestDistance then closestTarget = p shortestDistance = distanceToCenter end
            end
        end
    end
    return closestTarget
end

local function getLowestHealthPlayer()
    local target, lowestH = nil, math.huge
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= Player and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChildOfClass("Humanoid") then
            local h = p.Character:FindFirstChildOfClass("Humanoid")
            if h and h.Health > 0 and h.Health < lowestH then lowestH = h.Health target = p end
        end
    end
    return target
end

-- VÒNG LẶP ĐỒNG BỘ HOÀN TOÀN CỦA PHÂN VÙNG CAMERA (AIMBOT VÀ VÁ SHIFTLOCK MOBILE)
RunService.RenderStepped:Connect(function()
    FovCircle.Size = UDim2.new(0, config.fovRadius * 2, 0, config.fovRadius * 2)
    FovCircle.Visible = (config.aimMasterEnabled and config.aimMode == "FOV")
    
    if config.aimMasterEnabled then
        local aimTarget = nil
        if config.aimMode == "FOV" then aimTarget = getEnemyInFov()
        elseif config.aimMode == "Closest" then aimTarget = getClosestEnemy()
        elseif config.aimMode == "LowestHealth" then aimTarget = getLowestHealthPlayer() end
        
        if aimTarget and aimTarget.Character and aimTarget.Character:FindFirstChild("Head") then
            Camera.CFrame = CFrame.new(Camera.CFrame.Position, aimTarget.Character.Head.Position)
        end
    end
    
    if spectatingPlayer and spectatingPlayer.Character and spectatingPlayer.Character:FindFirstChildOfClass("Humanoid") then
        Camera.CameraSubject = spectatingPlayer.Character:FindFirstChildOfClass("Humanoid")
    else
        if Player.Character and Camera.CameraSubject ~= Player.Character:FindFirstChildOfClass("Humanoid") then
            Camera.CameraSubject = Player.Character:FindFirstChildOfClass("Humanoid")
        end
    end
    
    -- VÁ LỖI KHÓA GÓC NHÌN SHIFTLOCK CHO ĐIỆN THOẠI CẢM ỨNG (FIXED MOBILE LOOK)
    if config.shiftLockEnabled and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
        UserInputService.MouseBehavior = Enum.MouseBehavior.LockCenter
        local root = Player.Character.HumanoidRootPart
        local camLook = Camera.CFrame.LookVector
        root.CFrame = CFrame.new(root.Position, Vector3.new(root.Position.X + camLook.X, root.Position.Y, root.Position.Z + camLook.Z))
    end
end)
-- PART 6: NATIVE PHYSICAL HANDLING AND ACTIVE TAB TOGGLING
RunService.Stepped:Connect(function()
    if config.noclipEnabled and Player.Character then for _, p in pairs(Player.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
    if config.flingEnabled and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then Player.Character.HumanoidRootPart.AssemblyAngularVelocity = Vector3.new(0, 99999, 0) end
    if config.speedEnabled and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") and Player.Character:FindFirstChildOfClass("Humanoid") then
        local hum = Player.Character:FindFirstChildOfClass("Humanoid")
        if hum.MoveDirection.Magnitude > 0 then Player.Character.HumanoidRootPart.CFrame = Player.Character.HumanoidRootPart.CFrame + (hum.MoveDirection * (config.speedValue / 100)) end
    end
end)

UserInputService.JumpRequest:Connect(function() 
    if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then 
        if config.jumpEnabled then Player.Character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(Player.Character.HumanoidRootPart.AssemblyLinearVelocity.X, config.jumpHeightValue, Player.Character.HumanoidRootPart.AssemblyLinearVelocity.Z) end 
        if config.infJumpEnabled then Player.Character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(Player.Character.HumanoidRootPart.AssemblyLinearVelocity.X, 60, Player.Character.HumanoidRootPart.AssemblyLinearVelocity.Z) end 
    end 
end)

local function switchTab(activeFrame) 
    HomeTabFrame.Visible = false AimTabFrame.Visible = false EspTabFrame.Visible = false activeFrame.Visible = true 
end

TabHomeBtn.MouseButton1Click:Connect(function() switchTab(HomeTabFrame) end)
TabAimBtn.MouseButton1Click:Connect(function() switchTab(AimTabFrame) end)
TabEspBtn.MouseButton1Click:Connect(function() switchTab(EspTabFrame) end)
switchTab(HomeTabFrame)
-- PART 7: GUI RESIZING, SPECTATING AND EVENT VALUE SYNC
SaveCustomGuiBtn.MouseButton1Click:Connect(function()
    local text = ResizeBox.Text
    if text ~= "" then
        local w, h = string.match(text, "([^,]+),([^,]+)")
        if tonumber(w) and tonumber(h) then
            config.menuWidth, config.menuHeight = math.clamp(tonumber(w), 300, 1000), math.clamp(tonumber(h), 200, 800)
            MainFrame.Size = UDim2.new(0, config.menuWidth, 0, config.menuHeight)
            MainFrame.Position = UDim2.new(0.5, -config.menuWidth/2, 0.4, -config.menuHeight/2) saveConfig()
        end
    end
    local id = tonumber(TextureBox.Text) if id then MainFrame.Image = "rbxassetid://" .. id config.menuTextureId = "rbxassetid://" .. id saveConfig() end
end)

SpecBtn.MouseButton1Click:Connect(function()
    if spectatingPlayer then spectatingPlayer = nil SpecBtn.Text = "👁️ Bật Chế Độ Xem (Spectate)" SpecBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 150)
    else
        local txt = string.lower(SpecBox.Text) if txt ~= "" then
            for _, p in pairs(Players:GetPlayers()) do if p ~= Player and (string.sub(string.lower(p.Name), 1, #txt) == txt or string.sub(string.lower(p.DisplayName), 1, #txt) == txt) then spectatingPlayer = p SpecBtn.Text = "👁️ Đang Xem: " .. p.DisplayName SpecBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 50) break end end
        end
    end
end)

local function refreshVisuals()
    SpeedBtn.Text = config.speedEnabled and "Chạy Nhanh: BẬT" or "Chạy Nhanh: TẮT"
    SpeedBtn.BackgroundColor3 = config.speedEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    JumpBtn.Text = config.jumpEnabled and "Nhảy Cao: BẬT" or "Nhảy Cao: TẮT"
    JumpBtn.BackgroundColor3 = config.jumpEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    FlyBtn.Text = config.flyEnabled and "Bay Joystick: BẬT" or "Bay Joystick: TẮT"
    FlyBtn.BackgroundColor3 = config.flyEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    InfJumpBtn.Text = config.infJumpEnabled and "Nhảy Vô Hạn: BẬT" or "Nhảy Vô Hạn: TẮT"
    InfJumpBtn.BackgroundColor3 = config.infJumpEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    NoclipBtn.Text = config.noclipEnabled and "Xuyên Tường: BẬT" or "Xuyên Tường: TẮT"
    NoclipBtn.BackgroundColor3 = config.noclipEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    FlingBtn.Text = config.flingEnabled and "Fling Đẩy Người: BẬT" or "Fling Đẩy Người: TẮT"
    FlingBtn.BackgroundColor3 = config.flingEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    EspToggleBtn.Text = config.espEnabled and "ESP Nhìn Xuyên Tường: BẬT" or "ESP Nhìn Xuyên Tường: TẮT"
    EspToggleBtn.BackgroundColor3 = config.espEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    ToggleSLBtn.Text = config.shiftLockUIVisible and "Nút Shift Lock Nổi: BẬT" or "Nút Shift Lock Nổi: TẮT"
    ToggleSLBtn.BackgroundColor3 = config.shiftLockUIVisible and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    AimMasterBtn.Text = config.aimMasterEnabled and "Aimbot Master: BẬT" or "Aimbot Master: TẮT"
    AimMasterBtn.BackgroundColor3 = config.aimMasterEnabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(200, 50, 50)
    WpModeBtn.Text = "Lộ Trình: " .. string.upper(config.wpMoveMode)
    MobileShiftLockBtn.Visible = config.shiftLockUIVisible
    
    if config.aimMode == "FOV" then AimModeBtn.Text = "Chế Độ Aim: VÒNG FOV"
    elseif config.aimMode == "Closest" then AimModeBtn.Text = "Chế Độ Aim: GẦN NHẤT"
    elseif config.aimMode == "LowestHealth" then AimModeBtn.Text = "Chế Độ Aim: ÍT MÁU NHẤT" end
end

SpeedBtn.MouseButton1Click:Connect(function() config.speedEnabled = not config.speedEnabled saveConfig() refreshVisuals() end)
JumpBtn.MouseButton1Click:Connect(function() config.jumpEnabled = not config.jumpEnabled saveConfig() refreshVisuals() end)
FlyBtn.MouseButton1Click:Connect(function() config.flyEnabled = not config.flyEnabled saveConfig() refreshVisuals() end)
InfJumpBtn.MouseButton1Click:Connect(function() config.infJumpEnabled = not config.infJumpEnabled saveConfig() refreshVisuals() end)
NoclipBtn.MouseButton1Click:Connect(function() config.noclipEnabled = not config.noclipEnabled saveConfig() refreshVisuals() end)
FlingBtn.MouseButton1Click:Connect(function() config.flingEnabled = not config.flingEnabled saveConfig() refreshVisuals() end)
EspToggleBtn.MouseButton1Click:Connect(function() config.espEnabled = not config.espEnabled saveConfig() refreshVisuals() if config.espEnabled then for _, v in pairs(Players:GetPlayers()) do applyAdvancedESP(v) end end end)
ToggleSLBtn.MouseButton1Click:Connect(function() config.shiftLockUIVisible = not config.shiftLockUIVisible saveConfig() refreshVisuals() end)
AimMasterBtn.MouseButton1Click:Connect(function() config.aimMasterEnabled = not config.aimMasterEnabled saveConfig() refreshVisuals() end)
WpModeBtn.MouseButton1Click:Connect(function() config.wpMoveMode = (config.wpMoveMode == "Teleport") and "Tween" or "Teleport" saveConfig() refreshVisuals() end)

AddWpBtn.MouseButton1Click:Connect(function() if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then table.insert(waypointsList, Player.Character.HumanoidRootPart.Position) end end)
RunWpBtn.MouseButton1Click:Connect(function() waypointLooping = not waypointLooping refreshVisuals() end)
ClearWpBtn.MouseButton1Click:Connect(function() waypointsList = {} currentWaypointIndex = 1 waypointLooping = false end)
TpBtn.MouseButton1Click:Connect(function() local txt = string.lower(TpBox.Text) if txt == "" then return end for _, p in pairs(Players:GetPlayers()) do if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then if string.sub(string.lower(p.Name), 1, #txt) == txt or string.sub(string.lower(p.DisplayName), 1, #txt) == txt then Player.Character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0) break end end end end)

MobileShiftLockBtn.MouseButton1Click:Connect(function() config.shiftLockEnabled = not config.shiftLockEnabled MobileShiftLockBtn.BackgroundColor3 = config.shiftLockEnabled and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(50, 50, 50) MobileShiftLockBtn.Text = config.shiftLockEnabled and "🔓" or "🔒" end)

SpeedBox.FocusLost:Connect(function() local n = tonumber(SpeedBox.Text) if n then config.speedValue = math.clamp(n, 1, 999) saveConfig() end end)
JumpBox.FocusLost:Connect(function() local n = tonumber(JumpBox.Text) if n then config.jumpHeightValue = math.clamp(n, 1, 999) saveConfig() end end)
FlyBox.FocusLost:Connect(function() local n = tonumber(FlyBox.Text) if n then config.flySpeedValue = n saveConfig() end end)
FovBox.FocusLost:Connect(function() local n = tonumber(FovBox.Text) if n then config.fovRadius = n saveConfig() end end)
WpSpeedBox.FocusLost:Connect(function() local n = tonumber(WpSpeedBox.Text) if n then config.wpSpeedValue = math.clamp(n, 1, 999) saveConfig() end end)

AimModeBtn.MouseButton1Click:Connect(function()
    if config.aimMode == "FOV" then config.aimMode = "Closest" elseif config.aimMode == "Closest" then config.aimMode = "LowestHealth" else config.aimMode = "FOV" end saveConfig() refreshVisuals()
end)

ToggleMenuButton.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)
local dragging, dragInput, dragStart, startPos
MainFrame.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true dragStart = input.Position startPos = MainFrame.Position input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end) end end)
MainFrame.InputChanged:Connect(function(input) if input == dragInput and dragging then local delta = input.Position - dragStart MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) end end)

refreshVisuals()
print("free hack by dai tay truong V25 Fully Completed!")
