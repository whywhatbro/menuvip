-- PART 1: ADVANCED ANTI-BAN CORE, DATA SYSTEM & MEMORY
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

local CONFIG_FILE = "DaiTayTruong_V20_Config.json"
local waypointsList = {}
local currentWaypointIndex = 1
local waypointLooping = false
local spectatingPlayer = nil

local config = {
    speedEnabled = false, jumpEnabled = false, flyEnabled = false,
    noclipEnabled = false, espEnabled = false, flingEnabled = false,
    shiftLockEnabled = false, infJumpEnabled = false, autoHeal = false,
    aimMode = "FOV", speedValue = 80, jumpHeightValue = 150, flySpeedValue = 50, 
    fovRadius = 150, menuTextureId = "rbxassetid://0", shiftLockUIVisible = false,
    menuWidth = 560, menuHeight = 340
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
    Player.Idled:Connect(function()
        VirtualUser:CaptureController() VirtualUser:ClickButton2(Vector2.new(0,0))
    end)
    -- Xóa dấu vết can thiệp log của game (Anti-Ban)
    if hookmetamethod then
        local old; old = hookmetamethod(game, "__namecall", function(self, ...)
            local method = getnamecallmethod()
            if method == "Kick" or method == "Crash" then return nil end
            return old(self, ...)
        end)
    end
end)
-- PART 2: HORIZONTAL CONTAINER, NAVIGATION TABS CREATION & CUSTOM RESIZE SYSTEM
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "DaiTayTruongV20Premium"
ScreenGui.ResetOnSpawn = false
if gethui then ScreenGui.Parent = gethui() else ScreenGui.Parent = PlayerGui end

-- Vòng tròn FOV phục vụ tính năng ngắm bắn
local FovCircle = Instance.new("Frame")
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
FovCircle.BackgroundTransparency = 0.95
FovCircle.BorderSizePixel = 1
FovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FovCircle.Parent = ScreenGui
local FovCorner = Instance.new("UICorner") FovCorner.CornerRadius = UDim.new(1, 0) FovCorner.Parent = FovCircle

-- Nút tròn nổi dùng để Đóng/Mở Menu chính
local ToggleMenuButton = Instance.new("TextButton")
ToggleMenuButton.Size = UDim2.new(0, 50, 0, 50)
ToggleMenuButton.Position = UDim2.new(0.02, 0, 0.15, 0)
ToggleMenuButton.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
ToggleMenuButton.Text = "Menu V20"
ToggleMenuButton.TextColor3 = Color3.fromRGB(255, 215, 0)
ToggleMenuButton.Font = Enum.Font.SourceSansBold
ToggleMenuButton.TextSize = 12
ToggleMenuButton.ZIndex = 10
ToggleMenuButton.Parent = ScreenGui
local UICornerBtn = Instance.new("UICorner") UICornerBtn.CornerRadius = UDim.new(0, 25) UICornerBtn.Parent = ToggleMenuButton

-- KHUNG MENU CHÍNH DẠNG NGANG (Hỗ trợ cấu hình co giãn kích thước tùy chỉnh)
local MainFrame = Instance.new("ImageLabel")
MainFrame.Size = UDim2.new(0, config.menuWidth, 0, config.menuHeight)
MainFrame.Position = UDim2.new(0.5, -config.menuWidth/2, 0.4, -config.menuHeight/2)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
MainFrame.Active = true
MainFrame.ScaleType = Enum.ScaleType.Slice
MainFrame.Parent = ScreenGui
if config.menuTextureId ~= "rbxassetid://0" then MainFrame.Image = config.menuTextureId end
local UICornerMain = Instance.new("UICorner") UICornerMain.CornerRadius = UDim.new(0, 10) UICornerMain.Parent = MainFrame

-- Thanh Tiêu đề của Menu
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 32)
Title.BackgroundColor3 = Color3.fromRGB(35, 35, 50)
Title.BackgroundTransparency = 0.2
Title.Text = "FREE HACK BY ĐẠI TÀY TRƯỞNG - PREMIUM MULTI-TAB V20"
Title.TextColor3 = Color3.fromRGB(255, 215, 0)
Title.Font = Enum.Font.SourceSansBold
Title.TextSize = 13
Title.Parent = MainFrame
local UICornerTitle = Instance.new("UICorner") UICornerTitle.CornerRadius = UDim.new(0, 10) UICornerTitle.Parent = Title

-- THANH CHUYỂN TAB (NAVIGATION TAB BAR)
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

-- TẠO CÁC KHUNG CHỨA TÍNH NĂNG (SCROLLING FRAMES CHO TỪNG TAB)
local function createTabContainer()
    local container = Instance.new("ScrollingFrame")
    container.Size = UDim2.new(0.96, 0, 0.72, -15)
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

-- Chia các Tab thành 2 cột bên trong để phân bổ giao diện hợp lý
local function createSubColumns(parent)
    local left = Instance.new("Frame") left.Size = UDim2.new(0.48, 0, 1, 0) left.Position = UDim2.new(0, 0, 0, 0) left.BackgroundTransparency = 1 left.Parent = parent
    local right = Instance.new("Frame") right.Size = UDim2.new(0.48, 0, 1, 0) right.Position = UDim2.new(0.52, 0, 0, 0) right.BackgroundTransparency = 1 right.Parent = parent
    return left, right
end

local HomeLeft, HomeRight = createSubColumns(HomeTabFrame)
local AimLeft, AimRight = createSubColumns(AimTabFrame)
local EspLeft, EspRight = createSubColumns(EspTabFrame)
-- PART 3: BUTTONS AND TEXTBOX PRESETS POPULATING HOME, AIM AND ESP TABS
local function createTabButton(text, parent, posY, color)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 30)
    btn.Position = UDim2.new(0, 0, 0, posY)
    btn.BackgroundColor3 = color
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Font = Enum.Font.SourceSansBold
    btn.TextSize = 12
    btn.Parent = parent
    local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0, 5) corner.Parent = btn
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
    box.TextSize = 12
    box.Parent = parent
    local corner = Instance.new("UICorner") corner.CornerRadius = UDim.new(0, 5) corner.Parent = box
    return box
end

-- === CÀI ĐẶT THÀNH PHẦN CHO TAB 1: HOME ===
-- Cột trái (Home Left): Các chức năng di chuyển căn bản
local SpeedBtn = createTabButton("Chạy Nhanh: TẮT", HomeLeft, 0, Color3.fromRGB(200, 50, 50))
local SpeedBox = createTabTextBox("Chỉnh Tốc Độ (1-999)", HomeLeft, 35)
local JumpBtn = createTabButton("Nhảy Cao: TẮT", HomeLeft, 70, Color3.fromRGB(200, 50, 50))
local JumpBox = createTabTextBox("Chỉnh Sức Nhảy (1-999)", HomeLeft, 105)
local FlyBtn = createTabButton("Bay Joystick: TẮT", HomeLeft, 140, Color3.fromRGB(200, 50, 50))
local FlyBox = createTabTextBox("Chỉnh Tốc Độ Bay", HomeLeft, 175)
local InfJumpBtn = createTabButton("Nhảy Vô Hạn: TẮT", HomeLeft, 210, Color3.fromRGB(200, 50, 50))
local NoclipBtn = createTabButton("Xuyên Tường: TẮT", HomeLeft, 245, Color3.fromRGB(200, 50, 50))
local FlingBtn = createTabButton("Fling Đẩy Người: TẮT", HomeLeft, 280, Color3.fromRGB(200, 50, 50))

-- Cột phải (Home Right): Waypoint, Teleport, Server Hop, Custom GUI
local AddWpBtn = createTabButton("➕ Thêm Điểm Hiện Tại", HomeRight, 0, Color3.fromRGB(0, 150, 0))
local RunWpBtn = createTabButton("▶️ Chạy Lộ Trình Lặp", HomeRight, 35, Color3.fromRGB(0, 100, 200))
local ClearWpBtn = createTabButton("❌ Xoá Hết Điểm Lộ Trình", HomeRight, 70, Color3.fromRGB(150, 50, 50))
local TpBox = createTabTextBox("Nhập chính xác/viết tắt tên...", HomeRight, 105)
local TpBtn = createTabButton("Dịch Chuyển Đến Người Chơi", HomeRight, 140, Color3.fromRGB(0, 120, 200))

local HopRandomBtn = createTabButton("🌐 Đổi Server Ngẫu Nhiên", HomeRight, 175, Color3.fromRGB(60, 60, 75))
local HopLowBtn = createTabButton("📉 Server Ít Người (Farm Coin)", HomeRight, 210, Color3.fromRGB(60, 60, 75))
local HopHighBtn = createTabButton("📈 Server Nhiều Người (PvP)", HomeRight, 245, Color3.fromRGB(60, 60, 75))

local ResizeBox = createTabTextBox("Chỉnh cỡ GUI (Ví dụ: 560,340)", HomeRight, 280)
local TextureBox = createTabTextBox("Dán ID ảnh nền Roblox...", HomeRight, 315)
local SaveCustomGuiBtn = createTabButton("💾 Áp Dụng Cỡ & Nền Mới", HomeRight, 350, Color3.fromRGB(140, 20, 180))

-- === CÀI ĐẶT THÀNH PHẦN CHO TAB 2: AIM ===
-- Cột trái (Aim Left): Chế độ ngắm và vòng tròn
local AimModeBtn = createTabButton("Chế Độ Aim: VÒNG FOV", AimLeft, 0, Color3.fromRGB(0, 120, 200))
local FovBox = createTabTextBox("Chỉnh Bán Kính Vòng Aim", AimLeft, 35)
local ToggleSLBtn = createTabButton("Hiện Nút Shift Lock Nổi: TẮT", AimLeft, 70, Color3.fromRGB(200, 50, 50))

-- Cột phải (Aim Right): Chế độ xem người chơi (Spectate)
local SpecBox = createTabTextBox("Tên người muốn xem...", AimRight, 0)
local SpecBtn = createTabButton("👁️ Bật Chế Độ Xem (Spectate)", AimRight, 35, Color3.fromRGB(0, 150, 150))

-- === CÀI ĐẶT THÀNH PHẦN CHO TAB 3: ESP ===
local EspToggleBtn = createTabButton("ESP Nhìn Xuyên Tường: TẮT", EspLeft, 0, Color3.fromRGB(200, 50, 50))

-- NÚT SHIFTLOCK NỔI TRÊN MÀN HÌNH CẢM ỨNG (Ghim cố định lệch trên nút nhảy)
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
-- PART 4: ADVANCED SERVER HOP SYSTEM (LOW/HIGH PLAYERS LOBBY) AND WAYPOINT LOOP
local function serverHop(mode)
    local xRemote = game:GetService("HttpService")
    local placeId = game.PlaceId
    local serversUrl = "https://roblox.com" .. placeId .. "/servers/Public?sortOrder=Asc&limit=100"
    
    local function getServers()
        local s = nil
        pcall(function()
            s = xRemote:JSONDecode(game:HttpGet(serversUrl))
        end)
        return s
    end
    
    local serverData = getServers()
    if serverData and serverData.data then
        local targetServer = nil
        local bestCount = (mode == "Low") and math.huge or -math.huge
        
        -- Sắp xếp và tìm kiếm server tối ưu theo nhu cầu của người dùng
        for _, server in pairs(serverData.data) do
            if server.id ~= game.JobId and server.playing < server.maxPlayers then
                if mode == "Random" then
                    targetServer = server.id
                    break
                elseif mode == "Low" and server.playing < bestCount and server.playing > 0 then
                    bestCount = server.playing
                    targetServer = server.id
                elseif mode == "High" and server.playing > bestCount then
                    bestCount = server.playing
                    targetServer = server.id
                end
            end
        end
        
        if targetServer then
            TeleportService:TeleportToPlaceInstance(placeId, targetServer, Player)
        else
            print("Không tìm thấy Server thích hợp!")
        end
    end
end

HopRandomBtn.MouseButton1Click:Connect(function() serverHop("Random") end)
HopLowBtn.MouseButton1Click:Connect(function() serverHop("Low") end)
HopHighBtn.MouseButton1Click:Connect(function() serverHop("High") end)

-- LOGIC DI CHUYỂN TUẦN TRA THEO LỘ TRÌNH ĐẶT ĐIỂM (WAYPOINT FARM)
task.spawn(function()
    while task.wait(0.5) do
        if waypointLooping and #waypointsList > 0 and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then
            local root = Player.Character.HumanoidRootPart
            local targetPos = waypointsList[currentWaypointIndex]
            
            if targetPos then
                local distance = (targetPos - root.Position).Magnitude
                if distance > 5 then
                    -- Bay xuyên tường tiếp cận tọa độ mục tiêu mượt mà
                    root.CFrame = CFrame.new(root.Position, targetPos) * CFrame.new(0, 0, -math.min(distance, 15))
                else
                    currentWaypointIndex = currentWaypointIndex + 1
                    if currentWaypointIndex > #waypointsList then
                        currentWaypointIndex = 1 -- Quay lại điểm ban đầu tạo vòng lặp vĩnh cửu
                    end
                end
            end
        end
    end
end)
-- PART 5: MULTI-AIMBOT TARGETING, SPECTATE ENGINE & ALWAYS-LIVE ESP DETECTOR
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

-- Vòng lặp liên tục xử lý Camera cho Aimbot và Spectate
RunService.RenderStepped:Connect(function()
    FovCircle.Size = UDim2.new(0, config.fovRadius * 2, 0, config.fovRadius * 2)
    FovCircle.Visible = (config.aimMode == "FOV")
    
    -- Xử lý Aimbot
    local aimTarget = nil
    if config.aimMode == "FOV" then aimTarget = getEnemyInFov()
    elseif config.aimMode == "Closest" then aimTarget = getClosestEnemy()
    elseif config.aimMode == "LowestHealth" then aimTarget = getLowestHealthPlayer() end
    
    if aimTarget and aimTarget.Character and aimTarget.Character:FindFirstChild("Head") then
        Camera.CFrame = CFrame.new(Camera.CFrame.Position, aimTarget.Character.Head.Position)
    end
    
    -- Xử lý Chế độ xem người chơi (Spectate)
    if spectatingPlayer and spectatingPlayer.Character and spectatingPlayer.Character:FindFirstChild("HumanoidRootPart") then
        Camera.CameraSubject = spectatingPlayer.Character:FindFirstChildOfClass("Humanoid")
    else
        if Camera.CameraSubject ~= Player.Character:FindFirstChildOfClass("Humanoid") and Player.Character then
            Camera.CameraSubject = Player.Character:FindFirstChildOfClass("Humanoid")
        end
    end
end)

-- CƠ CHẾ ESP TỰ ĐỘNG CHẠY LIÊN TỤC CHO CẢ NGƯỜI CHƠI MỚI VÀO SERVER
local function updateESP(p)
    if p ~= Player then
        p.CharacterAdded:Connect(function(char)
            task.wait(0.5)
            if config.espEnabled then
                local hl = char:FindFirstChild("V20Highlight") or Instance.new("Highlight", char)
                hl.Name = "V20Highlight" hl.FillColor = Color3.fromRGB(0, 255, 255) hl.FillTransparency = 0.5
            end
        end)
    end
end

-- Ghép nối với danh sách người chơi hiện tại và người chơi mới tham gia phòng
for _, p in pairs(Players:GetPlayers()) do updateESP(p) end
Players.PlayerAdded:Connect(updateESP)

-- Quét ghim dọn dẹp viền Highlight theo chu kỳ giây của game
RunService.Heartbeat:Connect(function()
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= Player and p.Character then
            if config.espEnabled and p.Character:FindFirstChildOfClass("Humanoid") and p.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
                local hl = p.Character:FindFirstChild("V20Highlight") or Instance.new("Highlight", p.Character)
                hl.Name = "V20Highlight" hl.FillColor = Color3.fromRGB(0, 255, 255) hl.FillTransparency = 0.5
            else
                local hl = p.Character:FindFirstChild("V20Highlight") if hl then hl:Destroy() end
            end
        end
    end
end)
-- PART 6: TABS SWITCHING, GUI RESIZING LOGIC & VALUE TEXTBOX FOCUS HANDLERS
local function switchTab(activeFrame)
    HomeTabFrame.Visible = false
    AimTabFrame.Visible = false
    EspTabFrame.Visible = false
    activeFrame.Visible = true
end

TabHomeBtn.MouseButton1Click:Connect(function() switchTab(HomeTabFrame) end)
TabAimBtn.MouseButton1Click:Connect(function() switchTab(AimTabFrame) end)
TabEspBtn.MouseButton1Click:Connect(function() switchTab(EspTabFrame) end)
switchTab(HomeTabFrame) -- Mặc định mở Tab Home trước

-- LOGIC SỬA ĐỔI KÍCH THƯỚC MENU VÀ ẢNH NỀN QUA ID ROBLOX
SaveCustomGuiBtn.MouseButton1Click:Connect(function()
    local text = ResizeBox.Text
    if text ~= "" then
        local w, h = string.match(text, "([^,]+),([^,]+)")
        if tonumber(w) and tonumber(h) then
            config.menuWidth = math.clamp(tonumber(w), 300, 1000)
            config.menuHeight = math.clamp(tonumber(h), 200, 800)
            MainFrame.Size = UDim2.new(0, config.menuWidth, 0, config.menuHeight)
            MainFrame.Position = UDim2.new(0.5, -config.menuWidth/2, 0.4, -config.menuHeight/2)
            saveConfig()
        end
    end
    local id = tonumber(TextureBox.Text)
    if id then
        MainFrame.Image = "rbxassetid://" .. id
        config.menuTextureId = "rbxassetid://" .. id
        saveConfig()
    end
end)

-- LOGIC CHẾ ĐỘ XEM NGƯỜI CHƠI (SPECTATE)
SpecBtn.MouseButton1Click:Connect(function()
    if spectatingPlayer then
        spectatingPlayer = nil
        SpecBtn.Text = "👁️ Bật Chế Độ Xem (Spectate)"
        SpecBtn.BackgroundColor3 = Color3.fromRGB(0, 150, 150)
    else
        local txt = string.lower(SpecBox.Text)
        if txt ~= "" then
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= Player and (string.sub(string.lower(p.Name), 1, #txt) == txt or string.sub(string.lower(p.DisplayName), 1, #txt) == txt) then
                    spectatingPlayer = p
                    SpecBtn.Text = "👁️ Đang Xem: " .. p.DisplayName
                    SpecBtn.BackgroundColor3 = Color3.fromRGB(50, 180, 50)
                    break
                end
            end
        end
    end
end)

-- LOGIC CLICK CỦA CÁC NÚT TÍNH NĂNG KHÁC VÀ ĐỒNG BỘ MÀU SẮC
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
    MobileShiftLockBtn.Visible = config.shiftLockUIVisible
    
    if config.aimMode == "FOV" then AimModeBtn.Text = "Chế Độ Aim: VÒNG FOV"
    elseif config.aimMode == "Closest" then AimModeBtn.Text = "Chế Độ Aim: GẦN NHẤT"
    elseif config.aimMode == "LowestHealth" then AimModeBtn.Text = "Chế Độ Aim: ÍT MÁU NHẤT" end
end

SpeedBtn.MouseButton1Click:Connect(function() config.speedEnabled = not config.speedEnabled saveConfig() refreshVisuals() end)
JumpBtn.MouseButton1Click:Connect(function() config.jumpEnabled = not config.jumpEnabled saveConfig() refreshVisuals() end)
FlyBtn.MouseButton1Click:Connect(function() config.flyEnabled = not config.flyEnabled saveConfig() refreshVisuals() end)
InfJumpBtn.MouseButton1Click:Connect(function() config.infJumpEnabled = not config.infJumpEnabled saveConfig() refreshVisuals() end)
NoclipBtn.MouseButton1Click:Connect(function() config.noclipEnabled = not config.noclipEnabled saveConfig() refreshVisuals() if not config.noclipEnabled and Player.Character then for _, part in pairs(Player.Character:GetDescendants()) do if part:IsA("BasePart") then part.CanCollide = true end end end end)
FlingBtn.MouseButton1Click:Connect(function() config.flingEnabled = not config.flingEnabled saveConfig() refreshVisuals() if not config.flingEnabled and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then Player.Character.HumanoidRootPart.AssemblyAngularVelocity = Vector3.new(0, 0, 0) end end)
EspToggleBtn.MouseButton1Click:Connect(function() config.espEnabled = not config.espEnabled saveConfig() refreshVisuals() end)
ToggleSLBtn.MouseButton1Click:Connect(function() config.shiftLockUIVisible = not config.shiftLockUIVisible saveConfig() refreshVisuals() end)
AimModeBtn.MouseButton1Click:Connect(function()
    if config.aimMode == "FOV" then config.aimMode = "Closest"
    elseif config.aimMode == "Closest" then config.aimMode = "LowestHealth"
    else config.aimMode = "FOV" end saveConfig() refreshVisuals()
end)

AddWpBtn.MouseButton1Click:Connect(function() if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then table.insert(waypointsList, Player.Character.HumanoidRootPart.Position) end end)
RunWpBtn.MouseButton1Click:Connect(function() waypointLooping = not waypointLooping refreshVisuals() end)
ClearWpBtn.MouseButton1Click:Connect(function() waypointsList = {} currentWaypointIndex = 1 waypointLooping = false end)
TpBtn.MouseButton1Click:Connect(function() local txt = string.lower(TpBox.Text) if txt == "" then return end for _, p in pairs(Players:GetPlayers()) do if p ~= Player and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then if string.sub(string.lower(p.Name), 1, #txt) == txt or string.sub(string.lower(p.DisplayName), 1, #txt) == txt then Player.Character.HumanoidRootPart.CFrame = p.Character.HumanoidRootPart.CFrame + Vector3.new(0,3,0) break end end end end)

MobileShiftLockBtn.MouseButton1Click:Connect(function()
    config.shiftLockEnabled = not config.shiftLockEnabled
    MobileShiftLockBtn.BackgroundColor3 = config.shiftLockEnabled and Color3.fromRGB(0, 180, 0) or Color3.fromRGB(50, 50, 50)
    MobileShiftLockBtn.Text = config.shiftLockEnabled and "🔓" or "🔒"
end)

-- LINK FOCUS ĐỂ NHẬN SỐ TỪ Ô NHẬP LIỆU TEXTBOX
SpeedBox.FocusLost:Connect(function() local n = tonumber(SpeedBox.Text) if n then config.speedValue = math.clamp(n, 1, 999) saveConfig() end end)
JumpBox.FocusLost:Connect(function() local n = tonumber(JumpBox.Text) if n then config.jumpHeightValue = math.clamp(n, 1, 999) saveConfig() end end)
FlyBox.FocusLost:Connect(function() local n = tonumber(FlyBox.Text) if n then config.flySpeedValue = n saveConfig() end end)
FovBox.FocusLost:Connect(function() local n = tonumber(FovBox.Text) if n then config.fovRadius = n saveConfig() end end)

-- CHỨC NĂNG ĐÓNG MỞ VÀ KÉO THẢ MENU GIAO DIỆN
ToggleMenuButton.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)
local dragging, dragInput, dragStart, startPos
MainFrame.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then dragging = true dragStart = input.Position startPos = MainFrame.Position input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end) end end)
MainFrame.InputChanged:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end end)
UserInputService.InputChanged:Connect(function(input) if input == dragInput and dragging then local delta = input.Position - dragStart MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y) end end)

-- NẠP TRẠNG THÁI KHỞI CHẠY ĐỒNG BỘ
RunService.Stepped:Connect(function()
    if config.noclipEnabled and Player.Character then for _, p in pairs(Player.Character:GetDescendants()) do if p:IsA("BasePart") then p.CanCollide = false end end end
    if config.flingEnabled and Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then Player.Character.HumanoidRootPart.AssemblyAngularVelocity = Vector3.new(0, 99999, 0) end
end)
UserInputService.JumpRequest:Connect(function() if Player.Character and Player.Character:FindFirstChild("HumanoidRootPart") then if config.jumpEnabled then Player.Character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(Player.Character.HumanoidRootPart.AssemblyLinearVelocity.X, config.jumpHeightValue, Player.Character.HumanoidRootPart.AssemblyLinearVelocity.Z) end if config.infJumpEnabled then Player.Character.HumanoidRootPart.AssemblyLinearVelocity = Vector3.new(Player.Character.HumanoidRootPart.AssemblyLinearVelocity.X, 60, Player.Character.HumanoidRootPart.AssemblyLinearVelocity.Z) end end end)

refreshVisuals()
print("Menu V20 Multi-Tab Premium Completely Loaded!")
