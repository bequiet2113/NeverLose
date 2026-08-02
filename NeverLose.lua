local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
 
local TeleportBind = Enum.KeyCode.T
local ChatBind = Enum.KeyCode.B
local ChatMessage = "siema"
local PrevPlayerBind = Enum.KeyCode.Q
local NextPlayerBind = Enum.KeyCode.E
 
local Purple = {
    Main = Color3.fromRGB(140, 70, 255),
    Soft = Color3.fromRGB(170, 110, 255),
    Dark = Color3.fromRGB(25, 12, 40),
    Darker = Color3.fromRGB(15, 8, 28),
    Accent = Color3.fromRGB(190, 130, 255),
    Text = Color3.fromRGB(220, 200, 255),
    Gray = Color3.fromRGB(150, 140, 170)
}
 
local Options = {
    ESP = true,
    TeamCheck = false,
    HeadDot = true,
    BoxColorR = 140, BoxColorG = 70, BoxColorB = 255,
    NameESP = true,
    TextColorR = 200, TextColorG = 170, TextColorB = 255,
    Tracers = true,
    TracerColorR = 160, TracerColorG = 90, TracerColorB = 255,
    Chams = true,
    ChamsFillR = 130, ChamsFillG = 60, ChamsFillB = 255,
    ChamsOutlineR = 200, ChamsOutlineG = 150, ChamsOutlineB = 255,
    Aimbot = true,
    AimPart = "Head",
    AimbotFOV = 500,
    AimbotSmooth = 1,
    VisibleFOV = true,
    DynamicFOV = false,
    TargetDelay = false,
    FOVColorR = 150, FOVColorG = 80, FOVColorB = 255,
    AimBind = Enum.KeyCode.LeftAlt,
    Triggerbot = false,
    TriggerDelayMs = 0,
    Thirdperson = false,
    ThirdpersonBind = Enum.KeyCode.V,
    ThirdpersonDistance = 3,
    AntiAim = false,
    AntiAimSpin = true,
    AntiAimJitter = false,
    AntiAimDown = false,
    AntiAimSpeed = 25,
    CameraFOV = 120,
    InfiniteJump = true,
    Noclip = true,
    KillAura = false,
    KillAuraRange = 20,
    Godmode = false,
    AntiFreeze = false,
    JumpBoost = true,
    JumpBoostSpeed = 28,
    PurpleWorld = true,
    XRay = false,
    Fly = false,
    FlySpeed = 50,
    HitboxExpander = false,
    HitboxSize = 10
}
 
local OriginalLighting = {
    Ambient = Lighting.Ambient,
    OutdoorAmbient = Lighting.OutdoorAmbient,
    ColorShift_Top = Lighting.ColorShift_Top,
    ColorShift_Bottom = Lighting.ColorShift_Bottom,
    FogColor = Lighting.FogColor,
    Brightness = Lighting.Brightness
}
 
local function ApplyPurpleWorld(state)
    if state then
        Lighting.Ambient = Color3.fromRGB(60, 30, 90)
        Lighting.OutdoorAmbient = Color3.fromRGB(80, 40, 120)
        Lighting.ColorShift_Top = Color3.fromRGB(140, 70, 200)
        Lighting.ColorShift_Bottom = Color3.fromRGB(40, 15, 70)
        Lighting.FogColor = Color3.fromRGB(50, 25, 80)
        Lighting.Brightness = 2
        local cc = Lighting:FindFirstChild("PurpleTint")
        if not cc then
            cc = Instance.new("ColorCorrectionEffect")
            cc.Name = "PurpleTint"
            cc.Parent = Lighting
        end
        cc.TintColor = Color3.fromRGB(180, 120, 255)
        cc.Saturation = 0.15
        cc.Contrast = 0.05
        cc.Enabled = true
    else
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        Lighting.ColorShift_Top = OriginalLighting.ColorShift_Top
        Lighting.ColorShift_Bottom = OriginalLighting.ColorShift_Bottom
        Lighting.FogColor = OriginalLighting.FogColor
        Lighting.Brightness = OriginalLighting.Brightness
        local cc = Lighting:FindFirstChild("PurpleTint")
        if cc then cc.Enabled = false end
    end
end
ApplyPurpleWorld(Options.PurpleWorld)
 
local xrayParts = {}
local lastXRayState = false
local function SetXRay(state)
    if state then
        for _, obj in ipairs(workspace:GetDescendants()) do
            if obj:IsA("BasePart") and not obj:IsDescendantOf(LocalPlayer.Character or workspace) then
                local model = obj:FindFirstAncestorOfClass("Model")
                if model and Players:GetPlayerFromCharacter(model) then continue end
                if not xrayParts[obj] then xrayParts[obj] = obj.LocalTransparencyModifier end
                obj.LocalTransparencyModifier = 0.85
            end
        end
    else
        for part, old in pairs(xrayParts) do
            if part and part.Parent then part.LocalTransparencyModifier = old or 0 end
        end
        xrayParts = {}
    end
end
 
local FlyBody = nil
local function StartFly()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    if FlyBody then FlyBody:Destroy() end
    FlyBody = Instance.new("BodyVelocity")
    FlyBody.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    FlyBody.Velocity = Vector3.zero
    FlyBody.Parent = LocalPlayer.Character.HumanoidRootPart
end
local function StopFly()
    if FlyBody then FlyBody:Destroy() FlyBody = nil end
end
 
-- ==================== HITBOX EXPANDER ====================
local Hitboxes = {} -- [player] = {Part, Weld, Highlight}
 
local function RemoveHitbox(player)
    if Hitboxes[player] then
        if Hitboxes[player].Part then Hitboxes[player].Part:Destroy() end
        if Hitboxes[player].Highlight then Hitboxes[player].Highlight:Destroy() end
        Hitboxes[player] = nil
    end
end
 
local function CreateHitbox(player)
    if player == LocalPlayer then return end
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    RemoveHitbox(player)
 
    local hrp = player.Character.HumanoidRootPart
    local size = Options.HitboxSize
 
    local part = Instance.new("Part")
    part.Name = "ExpandedHitbox"
    part.Size = Vector3.new(size, size, size) -- duży kwadrat
    part.Anchored = false
    part.CanCollide = false
    part.Massless = true
    part.Transparency = 0.55
    part.Color = Color3.fromRGB(0, 0, 0) -- czarny
    part.Material = Enum.Material.Neon
    part.CastShadow = false
    part.CFrame = hrp.CFrame
    part.Parent = player.Character -- ważne: w Character, żeby strzały trafiały
 
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = hrp
    weld.Part1 = part
    weld.Parent = part
 
    local highlight = Instance.new("Highlight")
    highlight.Name = "HitboxGlow"
    highlight.FillColor = Color3.fromRGB(0, 0, 0)
    highlight.OutlineColor = Color3.fromRGB(20, 20, 20)
    highlight.FillTransparency = 0.4
    highlight.OutlineTransparency = 0.2
    highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    highlight.Parent = part
 
    Hitboxes[player] = {Part = part, Weld = weld, Highlight = highlight}
end
 
local function UpdateAllHitboxes()
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if Options.TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
            RemoveHitbox(player)
            continue
        end
        if Options.HitboxExpander then
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    if not Hitboxes[player] or not Hitboxes[player].Part or not Hitboxes[player].Part.Parent then
                        CreateHitbox(player)
                    else
                        -- aktualizuj rozmiar
                        local p = Hitboxes[player].Part
                        if p.Size.X ~= Options.HitboxSize then
                            p.Size = Vector3.new(Options.HitboxSize, Options.HitboxSize, Options.HitboxSize)
                        end
                    end
                else
                    RemoveHitbox(player)
                end
            else
                RemoveHitbox(player)
            end
        else
            RemoveHitbox(player)
        end
    end
end
 
local SelectedPlayer, PlayerList, SelectedIndex = nil, {}, 1
local selectedLabel, isTeleporting = nil, false
local jumpBoostUntil = 0
 
local tpStatusText = Drawing.new("Text")
tpStatusText.Size = 18
tpStatusText.Center = true
tpStatusText.Outline = true
tpStatusText.Color = Purple.Soft
tpStatusText.Transparency = 1
tpStatusText.Visible = true
 
local function UpdateTPStatus()
    if isTeleporting then return end
    tpStatusText.Text = "TP Target: " .. (SelectedPlayer and SelectedPlayer.Name or "None")
    tpStatusText.Position = Vector2.new(Camera.ViewportSize.X / 2, 30)
    tpStatusText.Color = Purple.Soft
end
 
local function RefreshPlayerList()
    PlayerList = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then table.insert(PlayerList, player) end
    end
    if #PlayerList == 0 then
        SelectedPlayer = nil
        SelectedIndex = 1
    else
        if SelectedIndex > #PlayerList then SelectedIndex = 1 end
        SelectedPlayer = PlayerList[SelectedIndex]
    end
    UpdateTPStatus()
end
 
local function UpdateSelectedLabel()
    if selectedLabel then
        selectedLabel.Text = SelectedPlayer and ("Selected: " .. SelectedPlayer.Name) or "Selected: None"
    end
    UpdateTPStatus()
end
 
local function SelectPreviousPlayer()
    RefreshPlayerList()
    if #PlayerList == 0 then return end
    SelectedIndex = SelectedIndex - 1
    if SelectedIndex < 1 then SelectedIndex = #PlayerList end
    SelectedPlayer = PlayerList[SelectedIndex]
    UpdateSelectedLabel()
end
 
local function SelectNextPlayer()
    RefreshPlayerList()
    if #PlayerList == 0 then return end
    SelectedIndex = SelectedIndex + 1
    if SelectedIndex > #PlayerList then SelectedIndex = 1 end
    SelectedPlayer = PlayerList[SelectedIndex]
    UpdateSelectedLabel()
end
 
RefreshPlayerList()
Players.PlayerAdded:Connect(function(p)
    RefreshPlayerList()
    UpdateSelectedLabel()
    p.CharacterAdded:Connect(function()
        task.wait(0.5)
        if Options.HitboxExpander then CreateHitbox(p) end
    end)
end)
Players.PlayerRemoving:Connect(function(p)
    RemoveHitbox(p)
    task.wait(0.1)
    RefreshPlayerList()
    UpdateSelectedLabel()
end)
 
local function TeleportToSelected()
    if isTeleporting then return end
    if not SelectedPlayer or not SelectedPlayer.Character then return end
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    local originalCFrame = LocalPlayer.Character.HumanoidRootPart.CFrame
    local targetName = SelectedPlayer.Name
    isTeleporting = true
    tpStatusText.Text = "Teleporting to " .. targetName .. " in 1.5s..."
    tpStatusText.Color = Color3.fromRGB(255, 180, 80)
    task.delay(1.5, function()
        if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            isTeleporting = false
            UpdateTPStatus()
            return
        end
        if SelectedPlayer and SelectedPlayer.Character and SelectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = SelectedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
            tpStatusText.Text = "At " .. targetName .. " | Returning in 1.5s..."
            tpStatusText.Color = Color3.fromRGB(120, 255, 160)
        end
        task.delay(1.5, function()
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.CFrame = originalCFrame
            end
            isTeleporting = false
            UpdateTPStatus()
        end)
    end)
end
 
local function SendChatMessage(msg)
    if not msg or msg == "" then return end
    pcall(function()
        local channel = TextChatService.TextChannels:FindFirstChild("RBXGeneral")
        if channel then channel:SendAsync(msg) return end
    end)
    pcall(function()
        local chatEvents = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if chatEvents and chatEvents:FindFirstChild("SayMessageRequest") then
            chatEvents.SayMessageRequest:FireServer(msg, "All")
        end
    end)
end
 
local ESPMod, espCache = {}, {}
function ESPMod.Create(player)
    if player == LocalPlayer then return end
    local box = Drawing.new("Square")
    box.Thickness = 1; box.Filled = false; box.Transparency = 1
    local nameText = Drawing.new("Text")
    nameText.Size = 13; nameText.Center = true; nameText.Outline = true; nameText.Transparency = 1
    local tracer = Drawing.new("Line")
    tracer.Thickness = 1; tracer.Transparency = 1
    local headDot = Drawing.new("Circle")
    headDot.Thickness = 1; headDot.NumSides = 12; headDot.Filled = true; headDot.Transparency = 1
    espCache[player] = {Box = box, Name = nameText, Tracer = tracer, HeadDot = headDot}
end
function ESPMod.Remove(player)
    if espCache[player] then
        espCache[player].Box:Remove()
        espCache[player].Name:Remove()
        espCache[player].Tracer:Remove()
        espCache[player].HeadDot:Remove()
        espCache[player] = nil
    end
    if player.Character then
        local h = player.Character:FindFirstChild("NL_Chams")
        if h then h:Destroy() end
    end
end
function ESPMod.Update()
    for player, drawings in pairs(espCache) do
        if player.Character and player.Character:FindFirstChildOfClass("Humanoid") and player.Character:FindFirstChildOfClass("Humanoid").Health > 0 and player.Character:FindFirstChild("HumanoidRootPart") then
            local isTeammate = Options.TeamCheck and player.Team == LocalPlayer.Team
            local highlight = player.Character:FindFirstChild("NL_Chams")
            if Options.Chams and not isTeammate then
                if not highlight then
                    highlight = Instance.new("Highlight")
                    highlight.Name = "NL_Chams"
                    highlight.Parent = player.Character
                end
                highlight.FillColor = Color3.fromRGB(Options.ChamsFillR, Options.ChamsFillG, Options.ChamsFillB)
                highlight.OutlineColor = Color3.fromRGB(Options.ChamsOutlineR, Options.ChamsOutlineG, Options.ChamsOutlineB)
                highlight.FillTransparency = 0.5
                highlight.OutlineTransparency = 0
                highlight.Enabled = true
            else
                if highlight then highlight.Enabled = false end
            end
            if isTeammate then
                drawings.Box.Visible = false; drawings.Name.Visible = false; drawings.Tracer.Visible = false; drawings.HeadDot.Visible = false
                continue
            end
            local hrp = player.Character.HumanoidRootPart
            local head = player.Character:FindFirstChild("Head")
            local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            if onScreen and head then
                local headPos = Camera:WorldToViewportPoint(head.Position)
                if Options.ESP then
                    local height = math.clamp(1000 / screenPos.Z, 10, 300)
                    local width = height * 0.6
                    drawings.Box.Size = Vector2.new(width, height)
                    drawings.Box.Position = Vector2.new(screenPos.X - width / 2, screenPos.Y - height / 2)
                    drawings.Box.Color = Color3.fromRGB(Options.BoxColorR, Options.BoxColorG, Options.BoxColorB)
                    drawings.Box.Visible = true
                else drawings.Box.Visible = false end
                if Options.NameESP then
                    drawings.Name.Text = player.Name
                    drawings.Name.Position = Vector2.new(screenPos.X, screenPos.Y - (1000 / screenPos.Z) / 2 - 16)
                    drawings.Name.Color = Color3.fromRGB(Options.TextColorR, Options.TextColorG, Options.TextColorB)
                    drawings.Name.Visible = true
                else drawings.Name.Visible = false end
                if Options.Tracers then
                    drawings.Tracer.From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    drawings.Tracer.To = Vector2.new(screenPos.X, screenPos.Y)
                    drawings.Tracer.Color = Color3.fromRGB(Options.TracerColorR, Options.TracerColorG, Options.TracerColorB)
                    drawings.Tracer.Visible = true
                else drawings.Tracer.Visible = false end
                if Options.HeadDot then
                    drawings.HeadDot.Position = Vector2.new(headPos.X, headPos.Y)
                    drawings.HeadDot.Radius = math.clamp(120 / screenPos.Z, 2, 8)
                    drawings.HeadDot.Color = Color3.fromRGB(Options.BoxColorR, Options.BoxColorG, Options.BoxColorB)
                    drawings.HeadDot.Visible = true
                else drawings.HeadDot.Visible = false end
            else
                drawings.Box.Visible = false; drawings.Name.Visible = false; drawings.Tracer.Visible = false; drawings.HeadDot.Visible = false
            end
        else
            drawings.Box.Visible = false; drawings.Name.Visible = false; drawings.Tracer.Visible = false; drawings.HeadDot.Visible = false
        end
    end
end
 
local AimbotMod = {}
local lastTargetTime, lastTarget = 0, nil
local triggerbotClicking = false
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1
fovCircle.NumSides = 60
fovCircle.Filled = false
fovCircle.Transparency = 0.5
 
function AimbotMod.GetClosestPlayer()
    local closest, shortestDistance = nil, Options.AimbotFOV
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            if Options.TeamCheck and player.Team == LocalPlayer.Team then continue end
            local char = player.Character
            local humanoid = char:FindFirstChildOfClass("Humanoid")
            local part = char:FindFirstChild(Options.AimPart or "Head")
            if humanoid and humanoid.Health > 0 and part then
                local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
                if onScreen then
                    local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)).Magnitude
                    local calculatedFOV = Options.AimbotFOV
                    if Options.DynamicFOV then
                        local cameraDist = (Camera.CFrame.Position - part.Position).Magnitude
                        calculatedFOV = math.clamp((Options.AimbotFOV * 10) / cameraDist, 15, Options.AimbotFOV)
                    end
                    if distance < calculatedFOV and distance < shortestDistance then
                        shortestDistance = distance
                        closest = part
                    end
                end
            end
        end
    end
    return closest
end
 
function AimbotMod.UpdateTriggerbot()
    if not Options.Triggerbot or triggerbotClicking then return end
    local targetInstance = Mouse.Target
    if targetInstance and targetInstance.Parent then
        local character = targetInstance.Parent
        if not character:FindFirstChildOfClass("Humanoid") and character.Parent then character = character.Parent end
        local targetPlayer = Players:GetPlayerFromCharacter(character)
        if targetPlayer and targetPlayer ~= LocalPlayer and character:FindFirstChildOfClass("Humanoid") then
            if Options.TeamCheck and targetPlayer.Team == LocalPlayer.Team then return end
            if character:FindFirstChildOfClass("Humanoid").Health <= 0 then return end
            triggerbotClicking = true
            task.spawn(function()
                if Options.TriggerDelayMs and Options.TriggerDelayMs > 0 then task.wait(Options.TriggerDelayMs / 1000) end
                local checkTarget = Mouse.Target
                if checkTarget and checkTarget.Parent then
                    local checkChar = checkTarget.Parent
                    if not checkChar:FindFirstChildOfClass("Humanoid") and checkChar.Parent then checkChar = checkChar.Parent end
                    if Players:GetPlayerFromCharacter(checkChar) == targetPlayer then
                        if mouse1press and mouse1release then
                            mouse1press(); task.wait(0.02); mouse1release()
                        end
                    end
                end
                triggerbotClicking = false
            end)
        end
    end
end
 
function AimbotMod.Update(isKeyDown)
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    local visualFOVRadius = Options.AimbotFOV or 90
    if Options.DynamicFOV and lastTarget and lastTarget.Parent then
        local cameraDist = (Camera.CFrame.Position - lastTarget.Position).Magnitude
        visualFOVRadius = math.clamp((Options.AimbotFOV * 10) / cameraDist, 15, Options.AimbotFOV)
    end
    fovCircle.Position = center
    fovCircle.Radius = visualFOVRadius
    fovCircle.Visible = Options.VisibleFOV
    fovCircle.Color = Color3.fromRGB(Options.FOVColorR, Options.FOVColorG, Options.FOVColorB)
    if Options.Aimbot and isKeyDown then
        local currentTime = tick()
        local target = AimbotMod.GetClosestPlayer()
        if target then
            if Options.TargetDelay and lastTarget and lastTarget ~= target and (currentTime - lastTargetTime) < 0.25 then target = nil end
            if target then
                lastTarget = target
                lastTargetTime = currentTime
                Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, target.Position), 1 / (Options.AimbotSmooth or 5))
            end
        end
    end
    AimbotMod.UpdateTriggerbot()
end
 
local MiscMod = {}
local tpActive, spinAngle = false, 0
local infJumpConnection, noclipConnection, godmodeConnection = nil, nil, nil
local lastKillAura = 0
local lastPurpleState = Options.PurpleWorld
 
local function DoShoot()
    if mouse1press and mouse1release then
        mouse1press(); task.wait(0.02); mouse1release()
    elseif mouse1click then
        mouse1click()
    end
end
 
UserInputService.JumpRequest:Connect(function()
    if Options.JumpBoost and LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            jumpBoostUntil = tick() + 0.45
            humanoid.WalkSpeed = Options.JumpBoostSpeed
        end
    end
end)
 
function MiscMod.Update()
    Camera.FieldOfView = Options.CameraFOV
    if not isTeleporting then UpdateTPStatus() end
 
    if Options.PurpleWorld ~= lastPurpleState then
        ApplyPurpleWorld(Options.PurpleWorld)
        lastPurpleState = Options.PurpleWorld
    end
 
    if Options.XRay ~= lastXRayState then
        SetXRay(Options.XRay)
        lastXRayState = Options.XRay
    end
 
    UpdateAllHitboxes()
 
    if Options.Fly and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        if not FlyBody then StartFly() end
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then dir += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then dir -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then dir -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then dir += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then dir += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then dir -= Vector3.new(0, 1, 0) end
        FlyBody.Velocity = dir.Magnitude > 0 and dir.Unit * Options.FlySpeed or Vector3.zero
    else
        StopFly()
    end
 
    if Options.JumpBoost and LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            if tick() < jumpBoostUntil then
                humanoid.WalkSpeed = Options.JumpBoostSpeed
            elseif humanoid.WalkSpeed == Options.JumpBoostSpeed then
                humanoid.WalkSpeed = 16
            end
        end
    end
 
    if Options.Thirdperson and tpActive then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local hrp = LocalPlayer.Character.HumanoidRootPart
            local head = LocalPlayer.Character:FindFirstChild("Head")
            local targetSubject = head or hrp
            Camera.CameraType = Enum.CameraType.Scriptable
            local cameraOffset = Vector3.new(0, 2, Options.ThirdpersonDistance)
            local targetCameraPos = (targetSubject.CFrame * CFrame.new(cameraOffset)).Position
            local raycastParams = RaycastParams.new()
            raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
            raycastParams.FilterType = Enum.RaycastFilterType.Exclude
            local raycastResult = workspace:Raycast(targetSubject.Position, targetCameraPos - targetSubject.Position, raycastParams)
            if raycastResult then
                Camera.CFrame = CFrame.lookAt(raycastResult.Position + raycastResult.Normal * 0.5, targetSubject.Position)
            else
                Camera.CFrame = CFrame.lookAt(targetCameraPos, targetSubject.Position)
            end
        end
    else
        if Camera.CameraType == Enum.CameraType.Scriptable then
            Camera.CameraType = Enum.CameraType.Custom
        end
    end
 
    if Options.AntiAim and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("Humanoid") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        local hum = LocalPlayer.Character.Humanoid
        local pitch, yaw = 0, 0
        if Options.AntiAimSpin then
            spinAngle = (spinAngle + Options.AntiAimSpeed) % 360
            yaw = math.rad(spinAngle)
        elseif Options.AntiAimJitter then
            yaw = math.rad((tick() * 20) % 2 >= 1 and 45 or -45)
        end
        if Options.AntiAimDown then pitch = math.rad(90) end
        hum.AutoRotate = false
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(pitch, yaw, 0)
    else
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
            LocalPlayer.Character.Humanoid.AutoRotate = true
        end
    end
 
    if Options.InfiniteJump then
        if not infJumpConnection then
            infJumpConnection = UserInputService.JumpRequest:Connect(function()
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
                    LocalPlayer.Character:FindFirstChildOfClass("Humanoid"):ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end)
        end
    else
        if infJumpConnection then infJumpConnection:Disconnect(); infJumpConnection = nil end
    end
 
    if Options.Noclip then
        if not noclipConnection then
            noclipConnection = RunService.Stepped:Connect(function()
                pcall(function()
                    if LocalPlayer.Character then
                        for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                            if part:IsA("BasePart") then part.CanCollide = false end
                        end
                    end
                end)
            end)
        end
    else
        if noclipConnection then
            noclipConnection:Disconnect(); noclipConnection = nil
        end
    end
 
    if Options.Godmode then
        if LocalPlayer.Character then
            local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if humanoid then
                humanoid.MaxHealth = math.huge
                humanoid.Health = math.huge
                if not godmodeConnection then
                    godmodeConnection = humanoid.HealthChanged:Connect(function()
                        if Options.Godmode then humanoid.Health = math.huge end
                    end)
                end
            end
        end
    else
        if godmodeConnection then godmodeConnection:Disconnect(); godmodeConnection = nil end
    end
 
    if Options.AntiFreeze and LocalPlayer.Character then
        local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hrp then
            hrp.Anchored = false
            for _, v in ipairs(hrp:GetChildren()) do
                if v:IsA("BodyVelocity") or v:IsA("BodyPosition") or v:IsA("BodyGyro")
                    or v:IsA("LinearVelocity") or v:IsA("AlignPosition") or v:IsA("AlignOrientation") then
                    v:Destroy()
                end
            end
        end
        if humanoid then
            humanoid.PlatformStand = false
            humanoid.Sit = false
            if humanoid.WalkSpeed < 16 and tick() >= jumpBoostUntil then humanoid.WalkSpeed = 16 end
            if humanoid.JumpPower < 50 then humanoid.JumpPower = 50 end
        end
    end
 
    if Options.KillAura and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local now = tick()
        if now - lastKillAura >= 0.12 then
            local myPos = LocalPlayer.Character.HumanoidRootPart.Position
            local closestPart, closestDist = nil, Options.KillAuraRange
            for _, player in ipairs(Players:GetPlayers()) do
                if player ~= LocalPlayer and player.Character then
                    if Options.TeamCheck and player.Team == LocalPlayer.Team then continue end
                    local humanoid = player.Character:FindFirstChildOfClass("Humanoid")
                    local part = player.Character:FindFirstChild("Head") or player.Character:FindFirstChild("HumanoidRootPart")
                    if humanoid and humanoid.Health > 0 and part then
                        local dist = (part.Position - myPos).Magnitude
                        if dist <= closestDist then
                            closestDist = dist
                            closestPart = part
                        end
                    end
                end
            end
            if closestPart then
                pcall(function()
                    Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, closestPart.Position)
                    DoShoot()
                end)
                lastKillAura = now
            end
        end
    end
end
 
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Options.ThirdpersonBind then tpActive = not tpActive end
    if input.KeyCode == TeleportBind then RefreshPlayerList(); TeleportToSelected() end
    if input.KeyCode == ChatBind then SendChatMessage(ChatMessage) end
    if input.KeyCode == PrevPlayerBind then SelectPreviousPlayer() end
    if input.KeyCode == NextPlayerBind then SelectNextPlayer() end
end)
 
local MenuUI = {}
function MenuUI.Create()
    local screenGui = Instance.new("ScreenGui", LocalPlayer:WaitForChild("PlayerGui"))
    screenGui.Name = "NeverlosePurple"
    screenGui.ResetOnSpawn = false
 
    local frame = Instance.new("Frame", screenGui)
    frame.Size = UDim2.new(0, 580, 0, 440)
    frame.Position = UDim2.new(0.5, -290, 0.25, 0)
    frame.BackgroundColor3 = Purple.Darker
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    local stroke = Instance.new("UIStroke", frame)
    stroke.Color = Purple.Main
    stroke.Thickness = 1.5
 
    local sidebar = Instance.new("Frame", frame)
    sidebar.Size = UDim2.new(0, 150, 1, 0)
    sidebar.BackgroundColor3 = Purple.Dark
    sidebar.BorderSizePixel = 0
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)
 
    local logo = Instance.new("TextLabel", sidebar)
    logo.Size = UDim2.new(1, 0, 0, 50)
    logo.BackgroundTransparency = 1
    logo.Text = "NEVERLOSE"
    logo.TextColor3 = Purple.Soft
    logo.TextSize = 18
    logo.Font = Enum.Font.GothamBlack
 
    local container = Instance.new("Frame", frame)
    container.Size = UDim2.new(1, -165, 1, -20)
    container.Position = UDim2.new(0, 160, 0, 10)
    container.BackgroundTransparency = 1
 
    local tabButtons, tabContainers = {}, {}
    local tabsConfig = {
        {Name = "LEGITBOT", Y = 70},
        {Name = "RAGEBOT", Y = 110},
        {Name = "VISUALS", Y = 150},
        {Name = "MISC", Y = 190}
    }
 
    local function switchTab(name)
        for tName, btn in pairs(tabButtons) do
            if tName == name then
                btn.BackgroundColor3 = Color3.fromRGB(45, 25, 70)
                btn.TextColor3 = Purple.Accent
                tabContainers[tName].Visible = true
            else
                btn.BackgroundTransparency = 1
                btn.TextColor3 = Purple.Gray
                tabContainers[tName].Visible = false
            end
        end
    end
 
    for _, tab in ipairs(tabsConfig) do
        local btn = Instance.new("TextButton", sidebar)
        btn.Size = UDim2.new(0.9, 0, 0, 32)
        btn.Position = UDim2.new(0.05, 0, 0, tab.Y)
        btn.BackgroundTransparency = 1
        btn.Text = " " .. tab.Name
        btn.TextColor3 = Purple.Gray
        btn.TextSize = 11
        btn.Font = Enum.Font.GothamBold
        btn.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        local tabContent = Instance.new("ScrollingFrame", container)
        tabContent.Size = UDim2.new(1, 0, 1, 0)
        tabContent.BackgroundTransparency = 1
        tabContent.CanvasSize = UDim2.new(0, 0, 0, 1200)
        tabContent.Visible = false
        tabButtons[tab.Name] = btn
        tabContainers[tab.Name] = tabContent
        btn.MouseButton1Click:Connect(function() switchTab(tab.Name) end)
    end
    switchTab("LEGITBOT")
 
    local function createToggle(parent, text, y, optKey)
        local f = Instance.new("Frame", parent)
        f.Size = UDim2.new(0.95, 0, 0, 30)
        f.Position = UDim2.new(0.025, 0, 0, y)
        f.BackgroundTransparency = 1
        local l = Instance.new("TextLabel", f)
        l.Size = UDim2.new(0.7, 0, 1, 0)
        l.BackgroundTransparency = 1
        l.Text = text
        l.TextColor3 = Purple.Text
        l.TextSize = 12
        l.Font = Enum.Font.GothamSemibold
        l.TextXAlignment = Enum.TextXAlignment.Left
        local btn = Instance.new("TextButton", f)
        btn.Size = UDim2.new(0, 34, 0, 18)
        btn.Position = UDim2.new(0.95, -34, 0.5, -9)
        btn.BackgroundColor3 = Options[optKey] and Purple.Main or Color3.fromRGB(35, 25, 50)
        btn.Text = ""
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
        local c = Instance.new("Frame", btn)
        c.Size = UDim2.new(0, 12, 0, 12)
        c.Position = Options[optKey] and UDim2.new(1, -15, 0, 3) or UDim2.new(0, 3, 0, 3)
        c.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        c.BorderSizePixel = 0
        Instance.new("UICorner", c).CornerRadius = UDim.new(0, 6)
        btn.MouseButton1Click:Connect(function()
            Options[optKey] = not Options[optKey]
            btn.BackgroundColor3 = Options[optKey] and Purple.Main or Color3.fromRGB(35, 25, 50)
            c.Position = Options[optKey] and UDim2.new(1, -15, 0, 3) or UDim2.new(0, 3, 0, 3)
        end)
    end
 
    local function createSlider(parent, text, y, min, max, optKey)
        local f = Instance.new("Frame", parent)
        f.Size = UDim2.new(0.95, 0, 0, 40)
        f.Position = UDim2.new(0.025, 0, 0, y)
        f.BackgroundTransparency = 1
        local l = Instance.new("TextLabel", f)
        l.Size = UDim2.new(0.9, 0, 0, 16)
        l.BackgroundTransparency = 1
        l.Text = text .. ": " .. tostring(Options[optKey])
        l.TextColor3 = Purple.Gray
        l.TextSize = 11
        l.Font = Enum.Font.GothamSemibold
        l.TextXAlignment = Enum.TextXAlignment.Left
        local bg = Instance.new("TextButton", f)
        bg.Size = UDim2.new(1, 0, 0, 6)
        bg.Position = UDim2.new(0, 0, 0, 22)
        bg.BackgroundColor3 = Color3.fromRGB(40, 28, 55)
        bg.Text = ""
        Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 3)
        local fill = Instance.new("Frame", bg)
        fill.Size = UDim2.new((Options[optKey] - min) / (max - min), 0, 1, 0)
        fill.BackgroundColor3 = Purple.Main
        fill.BorderSizePixel = 0
        Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 3)
        local function update(input)
            local pos = math.clamp((input.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
            local val = math.floor(min + (max - min) * pos)
            Options[optKey] = val
            l.Text = text .. ": " .. tostring(val)
            fill.Size = UDim2.new(pos, 0, 1, 0)
        end
        local sliding = false
        bg.InputBegan:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true; update(input) end end)
        bg.InputEnded:Connect(function(input) if input.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end end)
        UserInputService.InputChanged:Connect(function(input) if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end end)
    end
 
    local function createButton(parent, text, y, callback)
        local btn = Instance.new("TextButton", parent)
        btn.Size = UDim2.new(0.95, 0, 0, 28)
        btn.Position = UDim2.new(0.025, 0, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(90, 45, 170)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 12
        btn.Font = Enum.Font.GothamBold
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end
 
    local legit = tabContainers["LEGITBOT"]
    createToggle(legit, "Enable Legit Aimbot", 10, "Aimbot")
    createToggle(legit, "Render FOV Circle", 50, "VisibleFOV")
    createToggle(legit, "Dynamic FOV", 90, "DynamicFOV")
    createToggle(legit, "Target Switch Delay", 130, "TargetDelay")
    createSlider(legit, "Aimbot FOV", 170, 30, 700, "AimbotFOV")
    createSlider(legit, "Aimbot Smoothness", 220, 1, 20, "AimbotSmooth")
    createToggle(legit, "Triggerbot", 270, "Triggerbot")
    createSlider(legit, "Trigger Delay (ms)", 310, 0, 500, "TriggerDelayMs")
 
    local rage = tabContainers["RAGEBOT"]
    createToggle(rage, "Thirdperson", 10, "Thirdperson")
    createSlider(rage, "Thirdperson Distance", 50, 5, 30, "ThirdpersonDistance")
    createToggle(rage, "Anti-Aim", 100, "AntiAim")
    createSlider(rage, "Anti-Aim Speed", 140, 5, 100, "AntiAimSpeed")
    createToggle(rage, "Hitbox Expander", 190, "HitboxExpander")
    createSlider(rage, "Hitbox Size", 230, 4, 25, "HitboxSize")
 
    local vis = tabContainers["VISUALS"]
    createToggle(vis, "Player ESP", 10, "ESP")
    createToggle(vis, "Name ESP", 50, "NameESP")
    createToggle(vis, "Tracers", 90, "Tracers")
    createToggle(vis, "Chams", 130, "Chams")
    createToggle(vis, "Team Check", 170, "TeamCheck")
    createToggle(vis, "Head Dot", 210, "HeadDot")
 
    local misc = tabContainers["MISC"]
    createSlider(misc, "Camera FOV", 10, 70, 120, "CameraFOV")
    createToggle(misc, "Infinite Jump", 60, "InfiniteJump")
    createToggle(misc, "Noclip", 100, "Noclip")
    createToggle(misc, "Fly", 140, "Fly")
    createSlider(misc, "Fly Speed", 180, 20, 150, "FlySpeed")
    createToggle(misc, "X-Ray (lekki)", 230, "XRay")
    createToggle(misc, "Kill Aura", 270, "KillAura")
    createSlider(misc, "Kill Aura Range", 310, 5, 100, "KillAuraRange")
    createToggle(misc, "Godmode", 360, "Godmode")
    createToggle(misc, "Anti-Freeze", 400, "AntiFreeze")
    createToggle(misc, "Jump Speed Boost", 440, "JumpBoost")
    createSlider(misc, "Jump Boost Speed", 480, 18, 40, "JumpBoostSpeed")
    createToggle(misc, "Purple World", 530, "PurpleWorld")
 
    selectedLabel = Instance.new("TextLabel", misc)
    selectedLabel.Size = UDim2.new(0.95, 0, 0, 22)
    selectedLabel.Position = UDim2.new(0.025, 0, 0, 570)
    selectedLabel.BackgroundTransparency = 1
    selectedLabel.Text = "Selected: None"
    selectedLabel.TextColor3 = Purple.Soft
    selectedLabel.TextSize = 13
    selectedLabel.Font = Enum.Font.GothamBold
    selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
 
    createButton(misc, "< Previous (Q)", 600, SelectPreviousPlayer)
    createButton(misc, "Next (E) >", 635, SelectNextPlayer)
    createButton(misc, "TELEPORT (T) 1.5s → 1.5s back", 670, function()
        RefreshPlayerList()
        TeleportToSelected()
    end)
 
    local bindInfo = Instance.new("TextLabel", misc)
    bindInfo.Size = UDim2.new(0.95, 0, 0, 80)
    bindInfo.Position = UDim2.new(0.025, 0, 0, 710)
    bindInfo.BackgroundTransparency = 1
    bindInfo.Text = "Q/E = gracz | T = TP | B = Chat\nFly: WASD + Space/Ctrl\nInsert = Menu"
    bindInfo.TextColor3 = Purple.Gray
    bindInfo.TextSize = 12
    bindInfo.Font = Enum.Font.Gotham
    bindInfo.TextXAlignment = Enum.TextXAlignment.Left
    bindInfo.TextYAlignment = Enum.TextYAlignment.Top
 
    UpdateSelectedLabel()
 
    UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == Enum.KeyCode.Insert then
            frame.Visible = not frame.Visible
        end
    end)
end
 
for _, p in ipairs(Players:GetPlayers()) do
    ESPMod.Create(p)
    if p ~= LocalPlayer then
        p.CharacterAdded:Connect(function()
            task.wait(0.5)
            if Options.HitboxExpander then CreateHitbox(p) end
        end)
    end
end
Players.PlayerAdded:Connect(ESPMod.Create)
Players.PlayerRemoving:Connect(function(p)
    ESPMod.Remove(p)
    RemoveHitbox(p)
end)
 
MenuUI.Create()
 
RunService.RenderStepped:Connect(function()
    AimbotMod.Update(UserInputService:IsKeyDown(Options.AimBind))
    ESPMod.Update()
    MiscMod.Update()
end)
 
print("✅ Hitbox Expander (czarny glow) + XRay + Fly")