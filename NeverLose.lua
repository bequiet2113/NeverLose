local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local TextChatService = game:GetService("TextChatService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local SoundService = game:GetService("SoundService")

local SCRIPT_TAG = "NeverlosePurple_V5"
pcall(function()
    for _, gui in ipairs(LocalPlayer.PlayerGui:GetChildren()) do
        if gui.Name:find("Neverlose") or gui.Name == SCRIPT_TAG then gui:Destroy() end
    end
    for _, p in ipairs(Players:GetPlayers()) do
        if p.Character then
            local hb = p.Character:FindFirstChild("ExpandedHitbox")
            if hb then hb:Destroy() end
            local ch = p.Character:FindFirstChild("NL_Chams")
            if ch then ch:Destroy() end
        end
    end
    if _G.NL_Drawings then for _, d in pairs(_G.NL_Drawings) do pcall(function() d:Remove() end) end end
    if _G.NL_Connections then for _, c in pairs(_G.NL_Connections) do pcall(function() c:Disconnect() end) end end
end)
_G.NL_Drawings, _G.NL_Connections = {}, {}

local TeleportBind = Enum.KeyCode.T
local ChatBind = Enum.KeyCode.B
local ChatMessage = "Get Better Get Neverlose!"
local PrevPlayerBind = Enum.KeyCode.Q
local NextPlayerBind = Enum.KeyCode.E

local UIRefs = {}
local Options
local healthCache = {}
local deathPlayed = {}
local lastGlobalKillSound = 0
local KillSoundId, KillSoundReady = nil, false

local Theme = {
    Main = Color3.fromRGB(80, 180, 255),
    Soft = Color3.fromRGB(140, 210, 255),
    Dark = Color3.fromRGB(12, 20, 32),
    Darker = Color3.fromRGB(8, 12, 22),
    Accent = Color3.fromRGB(100, 220, 255),
    Text = Color3.fromRGB(220, 240, 255),
    Gray = Color3.fromRGB(130, 150, 170)
}

Options = {
    Aimbot = true, AimAlwaysOn = false, AimPart = "Head",
    AimbotFOV = 400, AimbotSmooth = 3, VisibleFOV = true,
    WallCheck = true, StickyAim = false, Prediction = false, PredictionAmount = 12,
    FOVColorR = 80, FOVColorG = 200, FOVColorB = 255,
    AimBind = "LeftAlt",
    Triggerbot = false, TriggerDelayMs = 30, TriggerAngle = 6, TriggerRange = 250,
    RapidFire = false,

    RageAimbot = false, RageFOV = 800, RageSmooth = 1, RageAlwaysOn = true,
    RageWallCheck = false, RageAutoFire = false, RageAutoFireDelay = 50,
    RageSilentOnShoot = true, RageTargetPriority = 1, RageBodyAim = false,
    RagePrediction = true, RagePredictionAmt = 18, RageFOVCircle = true,
    RageBhop = false, RageNoFall = true,
    Spinbot = false, SpinbotSpeed = 40,
    AntiAim = false, AntiAimMode = 1, AntiAimSpeed = 30,
    AntiAimPitch = false, AntiAimRandomYaw = false,
    HitboxExpander = false, HitboxSize = 12, HitboxChams = true,
    KillAura = false, KillAuraRange = 80, KillAuraAngle = 10,
    Freecam = false, FreecamSpeed = 40,

    ESP = true, TeamCheck = false, HeadDot = true,
    BoxColorR = 80, BoxColorG = 200, BoxColorB = 255,
    NameESP = true, TextColorR = 200, TextColorG = 230, TextColorB = 255,
    Tracers = true, TracerColorR = 80, TracerColorG = 200, TracerColorB = 255,
    Chams = true, ChamsFillR = 40, ChamsFillG = 160, ChamsFillB = 220,
    ChamsOutlineR = 120, ChamsOutlineG = 220, ChamsOutlineB = 255,

    CustomWorld = true,
    WorldAmbientR = 20, WorldAmbientG = 40, WorldAmbientB = 55,
    WorldTintR = 80, WorldTintG = 220, WorldTintB = 255,
    WorldFogR = 15, WorldFogG = 35, WorldFogB = 50,
    WorldBrightness = 2, WorldSaturation = 25, XRay = false,

    CameraFOV = 120,
    InfiniteJump = true, InfiniteJumpHeight = 35, InfiniteJumpDelay = 20,
    Noclip = false, Godmode = false, AntiFreeze = false,
    JumpBoost = false, JumpBoostSpeed = 28,
    Fly = false, FlySpeed = 50,
    KillSound = true, KillSoundVolume = 5, KillSoundOnlyMine = true,
    AutoExecute = false
}

-------------------------------------------------
-- INTELIGENTNY KILL SOUND
-------------------------------------------------
local function FindKillSoundAsset()
    if not getcustomasset then
        warn("[KillSound] getcustomasset niedostepne")
        return nil
    end
    local names = {
        "sound.mp3", "Sound.mp3", "SOUND.mp3",
        "kill.mp3", "Kill.mp3", "killsound.mp3",
        "workspace/sound.mp3", "Workspace/sound.mp3",
        "sounds/sound.mp3", "Sounds/sound.mp3",
    }
    for _, path in ipairs(names) do
        local ok, id = pcall(function()
            if isfile and not isfile(path) then return nil end
            return getcustomasset(path)
        end)
        if ok and id and id ~= "" then
            print("[KillSound] zaladowano:", path)
            return id
        end
    end
    if listfiles then
        for _, folder in ipairs({"", "workspace", "Workspace", "sounds", "Sounds"}) do
            local ok, files = pcall(function()
                return folder == "" and listfiles() or listfiles(folder)
            end)
            if ok and type(files) == "table" then
                for _, f in ipairs(files) do
                    local lower = string.lower(tostring(f))
                    if lower:find("sound%.mp3") or lower:find("kill%.mp3") then
                        local ok2, id = pcall(getcustomasset, f)
                        if ok2 and id and id ~= "" then
                            print("[KillSound] znaleziono:", f)
                            return id
                        end
                    end
                end
            end
        end
    end
    warn("[KillSound] NIE ZNALEZIONO sound.mp3 – wrzuc do workspace executora")
    return nil
end

local function ReloadKillSound()
    KillSoundId = FindKillSoundAsset()
    KillSoundReady = KillSoundId ~= nil
    return KillSoundReady
end

local function PlayKillSound()
    if not Options or not Options.KillSound then return end
    if tick() - lastGlobalKillSound < 0.08 then return end
    lastGlobalKillSound = tick()
    if not KillSoundReady then
        ReloadKillSound()
        if not KillSoundReady then return end
    end
    local vol = math.clamp(tonumber(Options.KillSoundVolume) or 5, 0.1, 10)
    local s = Instance.new("Sound")
    s.Name = "NL_KillSound"
    s.SoundId = KillSoundId
    s.Volume = vol
    s.Parent = SoundService
    pcall(function()
        if not s.IsLoaded then s.Loaded:Wait() end
        s:Play()
    end)
    s.Ended:Connect(function() s:Destroy() end)
    task.delay(8, function() if s and s.Parent then s:Destroy() end end)
end

local function IsMyKill(humanoid)
    if not Options.KillSoundOnlyMine then return true end
    if not humanoid then return false end
    local creator = humanoid:FindFirstChild("creator")
    if creator and creator:IsA("ObjectValue") and creator.Value then
        local val = creator.Value
        if val:IsA("Player") and val == LocalPlayer then return true end
        if val:IsA("Model") and Players:GetPlayerFromCharacter(val) == LocalPlayer then return true end
    end
    for _, name in ipairs({"Creator", "KillCredit", "lastHit", "LastHit", "attacker"}) do
        local tag = humanoid:FindFirstChild(name)
        if tag and tag:IsA("ObjectValue") and tag.Value == LocalPlayer then return true end
    end
    return false
end

local function MarkDeathAndPlay(player, humanoid)
    if player == LocalPlayer then return end
    if Options.TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then return end
    local now = tick()
    if deathPlayed[player] and now - deathPlayed[player] < 1.5 then return end
    if not IsMyKill(humanoid) then return end
    deathPlayed[player] = now
    PlayKillSound()
end

local function TrackPlayerHealth(player)
    if player == LocalPlayer then return end
    local function hook(char)
        task.spawn(function()
            local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 10)
            if not hum then return end
            local lastHp = hum.Health
            healthCache[player] = lastHp
            table.insert(_G.NL_Connections, hum.HealthChanged:Connect(function(hp)
                local old = lastHp
                lastHp = hp
                healthCache[player] = hp
                if old > 0 and hp <= 0 then MarkDeathAndPlay(player, hum) end
            end))
            table.insert(_G.NL_Connections, hum.Died:Connect(function()
                MarkDeathAndPlay(player, hum)
            end))
        end)
    end
    if player.Character then hook(player.Character) end
    player.CharacterAdded:Connect(function(char)
        deathPlayed[player] = nil
        hook(char)
    end)
end

ReloadKillSound()
for _, p in ipairs(Players:GetPlayers()) do TrackPlayerHealth(p) end
Players.PlayerAdded:Connect(TrackPlayerHealth)
Players.PlayerRemoving:Connect(function(p)
    deathPlayed[p] = nil
    healthCache[p] = nil
end)

local function GetAimKey()
    local b = Options.AimBind
    if typeof(b) == "EnumItem" then return b end
    if type(b) == "string" and Enum.KeyCode[b] then return Enum.KeyCode[b] end
    return Enum.KeyCode.LeftAlt
end

local function RefreshAllUI()
    for key, ref in pairs(UIRefs) do
        if Options[key] == nil then continue end
        if ref.kind == "toggle" then
            local on = Options[key] and true or false
            ref.btn.BackgroundColor3 = on and Theme.Main or Color3.fromRGB(30, 40, 55)
            ref.circle.Position = on and UDim2.new(1, -15, 0, 3) or UDim2.new(0, 3, 0, 3)
        elseif ref.kind == "slider" then
            local val = Options[key]
            if type(val) ~= "number" then continue end
            val = math.clamp(val, ref.min, ref.max)
            Options[key] = val
            local pos = (val - ref.min) / (ref.max - ref.min)
            ref.fill.Size = UDim2.new(pos, 0, 1, 0)
            ref.label.Text = ref.text .. ": " .. tostring(val)
        end
    end
end

local OriginalLighting = {
    Ambient = Lighting.Ambient, OutdoorAmbient = Lighting.OutdoorAmbient,
    ColorShift_Top = Lighting.ColorShift_Top, ColorShift_Bottom = Lighting.ColorShift_Bottom,
    FogColor = Lighting.FogColor, Brightness = Lighting.Brightness
}
local function ApplyWorldColors()
    if not Options.CustomWorld then
        Lighting.Ambient = OriginalLighting.Ambient
        Lighting.OutdoorAmbient = OriginalLighting.OutdoorAmbient
        Lighting.ColorShift_Top = OriginalLighting.ColorShift_Top
        Lighting.ColorShift_Bottom = OriginalLighting.ColorShift_Bottom
        Lighting.FogColor = OriginalLighting.FogColor
        Lighting.Brightness = OriginalLighting.Brightness
        local cc = Lighting:FindFirstChild("NL_WorldTint")
        if cc then cc.Enabled = false end
        return
    end
    local amb = Color3.fromRGB(Options.WorldAmbientR, Options.WorldAmbientG, Options.WorldAmbientB)
    local fog = Color3.fromRGB(Options.WorldFogR, Options.WorldFogG, Options.WorldFogB)
    local tint = Color3.fromRGB(Options.WorldTintR, Options.WorldTintG, Options.WorldTintB)
    Lighting.Ambient, Lighting.OutdoorAmbient = amb, amb
    Lighting.ColorShift_Top, Lighting.ColorShift_Bottom = tint, amb
    Lighting.FogColor = fog
    Lighting.Brightness = Options.WorldBrightness or 2
    local cc = Lighting:FindFirstChild("NL_WorldTint")
    if not cc then
        cc = Instance.new("ColorCorrectionEffect")
        cc.Name = "NL_WorldTint"
        cc.Parent = Lighting
    end
    cc.TintColor = tint
    cc.Saturation = (Options.WorldSaturation or 20) / 100
    cc.Contrast = 0.05
    cc.Enabled = true
end
ApplyWorldColors()
local function WorldHash()
    return table.concat({
        tostring(Options.CustomWorld),
        Options.WorldAmbientR, Options.WorldAmbientG, Options.WorldAmbientB,
        Options.WorldTintR, Options.WorldTintG, Options.WorldTintB,
        Options.WorldFogR, Options.WorldFogG, Options.WorldFogB,
        Options.WorldBrightness, Options.WorldSaturation
    }, ",")
end
local lastWorldHash = WorldHash()

local CONFIG_FOLDER = "Neverlose"
local SelectedConfigName, ConfigStatusLabel, ConfigListFrame, refreshConfigUI = nil, nil, nil, nil
local function EnsureConfigFolder()
    if isfolder and makefolder then
        if not isfolder(CONFIG_FOLDER) then makefolder(CONFIG_FOLDER) end
        return true
    end
    return false
end
local function GetConfigPath(name)
    if not name:lower():match("%.nl$") then name = name .. ".NL" end
    return CONFIG_FOLDER .. "/" .. name
end
local function ListConfigFiles()
    if not EnsureConfigFolder() or not listfiles then return {} end
    local result = {}
    local ok, files = pcall(listfiles, CONFIG_FOLDER)
    if not ok or not files then return result end
    for _, path in ipairs(files) do
        if path:lower():match("%.nl$") then
            table.insert(result, path:match("([^/\\]+)$") or path)
        end
    end
    table.sort(result)
    return result
end
local function SerializeOptions()
    local copy = {}
    for k, v in pairs(Options) do
        if typeof(v) == "EnumItem" then copy[k] = v.Name else copy[k] = v end
    end
    return copy
end
local function SaveConfig(name)
    name = name or SelectedConfigName or "default.NL"
    if not EnsureConfigFolder() then return false end
    local ok, encoded = pcall(function() return HttpService:JSONEncode(SerializeOptions()) end)
    if not ok then return false end
    local wok = pcall(function() writefile(GetConfigPath(name), encoded) end)
    if wok then
        SelectedConfigName = GetConfigPath(name):match("([^/\\]+)$")
        if ConfigStatusLabel then ConfigStatusLabel.Text = "Saved: " .. SelectedConfigName end
        return true
    end
    return false
end
local function LoadConfig(name)
    name = name or SelectedConfigName
    if not name then
        if ConfigStatusLabel then ConfigStatusLabel.Text = "Wybierz config!" end
        return false
    end
    local ok, data = pcall(function() return readfile(GetConfigPath(name)) end)
    if not ok or not data then
        if ConfigStatusLabel then ConfigStatusLabel.Text = "Blad odczytu" end
        return false
    end
    local ok2, decoded = pcall(function() return HttpService:JSONDecode(data) end)
    if not ok2 or type(decoded) ~= "table" then
        if ConfigStatusLabel then ConfigStatusLabel.Text = "Zly plik" end
        return false
    end
    for k, v in pairs(decoded) do
        if Options[k] ~= nil then
            if type(Options[k]) == "boolean" then Options[k] = (v == true or v == "true")
            elseif type(Options[k]) == "number" then Options[k] = tonumber(v) or Options[k]
            else Options[k] = v end
        end
    end
    if not Options.AimBind or Options.AimBind == "" then Options.AimBind = "LeftAlt" end
    SelectedConfigName = name
    ApplyWorldColors()
    lastWorldHash = WorldHash()
    RefreshAllUI()
    if ConfigStatusLabel then ConfigStatusLabel.Text = "Loaded: " .. name end
    return true
end
local function CreateConfig(name)
    if not name or name == "" then name = "Config_" .. math.random(100, 999) end
    if not name:lower():match("%.nl$") then name = name .. ".NL" end
    SelectedConfigName = name
    local ok = SaveConfig(name)
    if ok and refreshConfigUI then refreshConfigUI() end
    return ok
end

local xrayParts, lastXRayState = {}, false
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

local Hitboxes = {}
local function RemoveHitbox(player)
    if Hitboxes[player] then pcall(function() Hitboxes[player]:Destroy() end) Hitboxes[player] = nil end
end
local function CreateHitbox(player)
    if player == LocalPlayer then return end
    if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then return end
    RemoveHitbox(player)
    local size = Options.HitboxSize
    local part = Instance.new("Part")
    part.Name = "ExpandedHitbox"
    part.Size = Vector3.new(size, size, size)
    part.Anchored = true
    part.CanCollide = false
    part.CanQuery = true
    part.Massless = true
    part.Transparency = Options.HitboxChams and 0.5 or 0.85
    part.Color = Color3.fromRGB(0, 0, 0)
    part.Material = Enum.Material.Neon
    part.CFrame = player.Character.HumanoidRootPart.CFrame
    part.Parent = player.Character
    if Options.HitboxChams then
        local hl = Instance.new("Highlight")
        hl.Name = "HitboxChams"
        hl.FillColor = Color3.fromRGB(0, 0, 0)
        hl.OutlineColor = Color3.fromRGB(40, 40, 40)
        hl.FillTransparency = 0.35
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = part
    end
    Hitboxes[player] = part
end
local function UpdateAllHitboxes()
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if Options.TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then
            RemoveHitbox(player) continue
        end
        if Options.HitboxExpander then
            if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
                local hum = player.Character:FindFirstChildOfClass("Humanoid")
                if hum and hum.Health > 0 then
                    if not Hitboxes[player] or not Hitboxes[player].Parent then CreateHitbox(player)
                    else
                        Hitboxes[player].CFrame = player.Character.HumanoidRootPart.CFrame
                        local s = Options.HitboxSize
                        if Hitboxes[player].Size.X ~= s then Hitboxes[player].Size = Vector3.new(s, s, s) end
                    end
                else RemoveHitbox(player) end
            else RemoveHitbox(player) end
        else RemoveHitbox(player) end
    end
end

local function IsVisible(character, part)
    if not character or not part then return false end
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character, character}
    local result = workspace:Raycast(Camera.CFrame.Position, part.Position - Camera.CFrame.Position, params)
    if not result then return true end
    return result.Instance:IsDescendantOf(character)
end

local function FireWeapon()
    local char = LocalPlayer.Character
    if not char then return false end
    local tool = char:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function() tool:Activate() end)
        pcall(function()
            for _, child in ipairs(tool:GetDescendants()) do
                if child:IsA("RemoteEvent") then
                    local n = child.Name:lower()
                    if n:find("shoot") or n:find("fire") or n:find("gun") then child:FireServer() end
                end
            end
        end)
        return true
    end
    pcall(function()
        for _, name in ipairs({"Shoot", "Fire", "RemoteShoot", "WeaponShoot", "GunFire"}) do
            local r = ReplicatedStorage:FindFirstChild(name, true)
            if r and r:IsA("RemoteEvent") then r:FireServer() return end
        end
    end)
    return false
end

local function GetAimPart(char)
    if Options.RageBodyAim then
        return char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("UpperTorso") or char:FindFirstChild("Head")
    end
    return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function GetTriggerTarget()
    local maxAngle = Options.TriggerAngle or 6
    local maxDist = Options.TriggerRange or 250
    local origin = Camera.CFrame.Position
    local look = Camera.CFrame.LookVector
    local best, bestAng = nil, maxAngle
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if Options.TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then continue end
        local char = player.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local part = char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
        if not hum or hum.Health <= 0 or not part then continue end
        if Options.WallCheck and not IsVisible(char, part) then continue end
        local dist = (part.Position - origin).Magnitude
        if dist > maxDist then continue end
        local dir = (part.Position - origin)
        if dir.Magnitude < 0.05 then continue end
        local ang = math.deg(math.acos(math.clamp(look:Dot(dir.Unit), -1, 1)))
        if ang < bestAng then bestAng = ang best = part end
    end
    return best
end

local function GetAimedEnemyThroughWalls()
    local maxDist = Options.KillAuraRange or 80
    local maxAngle = Options.KillAuraAngle or 10
    local origin = Camera.CFrame.Position
    local look = Camera.CFrame.LookVector
    local best, bestAng = nil, maxAngle
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if Options.TeamCheck and player.Team and LocalPlayer.Team and player.Team == LocalPlayer.Team then continue end
        local char = player.Character
        if not char then continue end
        local hum = char:FindFirstChildOfClass("Humanoid")
        local part = GetAimPart(char)
        if not hum or hum.Health <= 0 or not part then continue end
        local dist = (part.Position - origin).Magnitude
        if dist > maxDist then continue end
        local dir = (part.Position - origin)
        if dir.Magnitude < 0.1 then continue end
        local ang = math.deg(math.acos(math.clamp(look:Dot(dir.Unit), -1, 1)))
        if ang < bestAng then bestAng = ang best = part end
    end
    return best
end

local wallbangShooting = false
table.insert(_G.NL_Connections, UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.UserInputType == Enum.UserInputType.MouseButton1 and Options.KillAura then
        local target = GetAimedEnemyThroughWalls()
        if target then
            wallbangShooting = true
            task.spawn(function()
                local oldCF = Camera.CFrame
                Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, target.Position)
                FireWeapon()
                if Options.RapidFire then
                    for _ = 1, 3 do
                        task.wait(0.025)
                        if target and target.Parent then
                            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, target.Position)
                            FireWeapon()
                        end
                    end
                end
                task.wait(0.02)
                Camera.CFrame = oldCF
                wallbangShooting = false
            end)
        end
    end
end))

local SelectedPlayer, PlayerList, SelectedIndex = nil, {}, 1
local selectedLabel, isTeleporting, jumpBoostUntil = nil, false, 0
local stickyTarget = nil

local tpStatusText = Drawing.new("Text")
tpStatusText.Size = 18
tpStatusText.Center = true
tpStatusText.Outline = true
tpStatusText.Color = Theme.Soft
tpStatusText.Visible = true
table.insert(_G.NL_Drawings, tpStatusText)

local function UpdateTPStatus()
    if isTeleporting then return end
    tpStatusText.Text = "TP: " .. (SelectedPlayer and SelectedPlayer.Name or "None")
    tpStatusText.Position = Vector2.new(Camera.ViewportSize.X / 2, 30)
end
local function RefreshPlayerList()
    PlayerList = {}
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then table.insert(PlayerList, player) end
    end
    if #PlayerList == 0 then SelectedPlayer, SelectedIndex = nil, 1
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
Players.PlayerAdded:Connect(function() RefreshPlayerList() UpdateSelectedLabel() end)
Players.PlayerRemoving:Connect(function(p)
    RemoveHitbox(p)
    task.wait(0.1)
    RefreshPlayerList()
    UpdateSelectedLabel()
end)

local function TeleportToSelected()
    if isTeleporting or not SelectedPlayer or not SelectedPlayer.Character then return end
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    local originalCFrame = LocalPlayer.Character.HumanoidRootPart.CFrame
    isTeleporting = true
    task.delay(1.5, function()
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
            and SelectedPlayer and SelectedPlayer.Character and SelectedPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = SelectedPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 3)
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
        if channel then channel:SendAsync(msg) end
    end)
    pcall(function()
        local ev = ReplicatedStorage:FindFirstChild("DefaultChatSystemChatEvents")
        if ev and ev:FindFirstChild("SayMessageRequest") then
            ev.SayMessageRequest:FireServer(msg, "All")
        end
    end)
end

local freecamConn, freecamPos = nil, nil
local function StartFreecam()
    if freecamConn then return end
    freecamPos = Camera.CFrame.Position
    Camera.CameraType = Enum.CameraType.Scriptable
    freecamConn = RunService.RenderStepped:Connect(function(dt)
        if not Options.Freecam then return end
        local spd = Options.FreecamSpeed * dt * 3
        local move = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.E) then move += Vector3.new(0, 1, 0) end
        if UserInputService:IsKeyDown(Enum.KeyCode.Q) then move -= Vector3.new(0, 1, 0) end
        if move.Magnitude > 0 then freecamPos = freecamPos + move.Unit * spd end
        local mdelta = UserInputService:GetMouseDelta()
        local cf = Camera.CFrame
        Camera.CFrame = CFrame.new(freecamPos) * (cf - cf.Position)
            * CFrame.Angles(0, -mdelta.X * 0.004, 0) * CFrame.Angles(-mdelta.Y * 0.004, 0, 0)
        freecamPos = Camera.CFrame.Position
    end)
    table.insert(_G.NL_Connections, freecamConn)
end
local function StopFreecam()
    if freecamConn then freecamConn:Disconnect() freecamConn = nil end
    if Camera.CameraType == Enum.CameraType.Scriptable and not Options.Freecam then
        Camera.CameraType = Enum.CameraType.Custom
    end
end

local ESPMod, espCache = {}, {}
function ESPMod.Create(player)
    if player == LocalPlayer then return end
    local box = Drawing.new("Square")
    box.Thickness = 1 box.Filled = false box.Transparency = 1
    local nameText = Drawing.new("Text")
    nameText.Size = 13 nameText.Center = true nameText.Outline = true nameText.Transparency = 1
    local tracer = Drawing.new("Line")
    tracer.Thickness = 1 tracer.Transparency = 1
    local headDot = Drawing.new("Circle")
    headDot.Thickness = 1 headDot.NumSides = 12 headDot.Filled = true headDot.Transparency = 1
    espCache[player] = {Box = box, Name = nameText, Tracer = tracer, HeadDot = headDot}
    for _, d in pairs(espCache[player]) do table.insert(_G.NL_Drawings, d) end
end
function ESPMod.Remove(player)
    if espCache[player] then
        pcall(function()
            espCache[player].Box:Remove()
            espCache[player].Name:Remove()
            espCache[player].Tracer:Remove()
            espCache[player].HeadDot:Remove()
        end)
        espCache[player] = nil
    end
end
function ESPMod.Update()
    for player, drawings in pairs(espCache) do
        if player.Character and player.Character:FindFirstChildOfClass("Humanoid")
            and player.Character:FindFirstChildOfClass("Humanoid").Health > 0
            and player.Character:FindFirstChild("HumanoidRootPart") then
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
                highlight.Enabled = true
            else
                if highlight then highlight.Enabled = false end
            end
            if isTeammate then
                drawings.Box.Visible = false drawings.Name.Visible = false
                drawings.Tracer.Visible = false drawings.HeadDot.Visible = false
                continue
            end
            local hrp = player.Character.HumanoidRootPart
            local head = player.Character:FindFirstChild("Head")
            local screenPos, onScreen = Camera:WorldToViewportPoint(hrp.Position)
            if onScreen and head then
                local headPos = Camera:WorldToViewportPoint(head.Position)
                local height = math.clamp(1000 / screenPos.Z, 10, 300)
                if Options.ESP then
                    drawings.Box.Size = Vector2.new(height * 0.6, height)
                    drawings.Box.Position = Vector2.new(screenPos.X - height * 0.3, screenPos.Y - height / 2)
                    drawings.Box.Color = Color3.fromRGB(Options.BoxColorR, Options.BoxColorG, Options.BoxColorB)
                    drawings.Box.Visible = true
                else drawings.Box.Visible = false end
                if Options.NameESP then
                    drawings.Name.Text = player.Name
                    drawings.Name.Position = Vector2.new(screenPos.X, screenPos.Y - height / 2 - 16)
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
                drawings.Box.Visible = false drawings.Name.Visible = false
                drawings.Tracer.Visible = false drawings.HeadDot.Visible = false
            end
        else
            drawings.Box.Visible = false drawings.Name.Visible = false
            drawings.Tracer.Visible = false drawings.HeadDot.Visible = false
        end
    end
end

local AimbotMod = {}
local triggerbotClicking, lastAutoFire = false, 0
local fovCircle = Drawing.new("Circle")
fovCircle.Thickness = 1 fovCircle.NumSides = 64 fovCircle.Filled = false fovCircle.Transparency = 0.45
table.insert(_G.NL_Drawings, fovCircle)
local rageFovCircle = Drawing.new("Circle")
rageFovCircle.Thickness = 1 rageFovCircle.NumSides = 64 rageFovCircle.Filled = false
rageFovCircle.Transparency = 0.35 rageFovCircle.Color = Color3.fromRGB(255, 80, 80)
table.insert(_G.NL_Drawings, rageFovCircle)

function AimbotMod.CollectTargets(useWallCheck, fov)
    local list = {}
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    for _, player in ipairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if Options.TeamCheck and player.Team == LocalPlayer.Team then continue end
        local char = player.Character
        if not char then continue end
        local humanoid = char:FindFirstChildOfClass("Humanoid")
        local part = GetAimPart(char) or char:FindFirstChild(Options.AimPart or "Head")
        if not humanoid or humanoid.Health <= 0 or not part then continue end
        if useWallCheck and not IsVisible(char, part) then continue end
        local screenPos, onScreen = Camera:WorldToViewportPoint(part.Position)
        if not onScreen then continue end
        local dist2d = (Vector2.new(screenPos.X, screenPos.Y) - center).Magnitude
        if dist2d > fov then continue end
        table.insert(list, {
            part = part, player = player, dist2d = dist2d, hp = humanoid.Health,
            worldDist = (part.Position - Camera.CFrame.Position).Magnitude
        })
    end
    return list
end
function AimbotMod.PickTarget(list, priority)
    if #list == 0 then return nil end
    if priority == 2 then table.sort(list, function(a, b) return a.hp < b.hp end)
    elseif priority == 3 then table.sort(list, function(a, b) return a.dist2d < b.dist2d end)
    else table.sort(list, function(a, b) return a.worldDist < b.worldDist end) end
    return list[1].part
end
function AimbotMod.GetClosest(legit)
    if legit and Options.StickyAim and stickyTarget and stickyTarget.Parent then
        local hum = stickyTarget.Parent:FindFirstChildOfClass("Humanoid")
        if hum and hum.Health > 0 then
            local sp, on = Camera:WorldToViewportPoint(stickyTarget.Position)
            if on then
                local dist = (Vector2.new(sp.X, sp.Y) - Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)).Magnitude
                if dist < Options.AimbotFOV * 1.4 then return stickyTarget end
            end
        end
        stickyTarget = nil
    end
    local fov = legit and Options.AimbotFOV or Options.RageFOV
    local wall = legit and Options.WallCheck or Options.RageWallCheck
    local list = AimbotMod.CollectTargets(wall, fov)
    local part = AimbotMod.PickTarget(list, legit and 3 or Options.RageTargetPriority)
    if part and legit and Options.StickyAim then stickyTarget = part end
    return part
end
function AimbotMod.GetAimPosition(part, useRagePred)
    local pos = part.Position
    local pred = useRagePred and Options.RagePrediction or Options.Prediction
    local amt = (useRagePred and Options.RagePredictionAmt or Options.PredictionAmount) / 100
    if pred and part.Parent then
        local hrp = part.Parent:FindFirstChild("HumanoidRootPart")
        if hrp then pos = pos + hrp.AssemblyLinearVelocity * amt end
    end
    return pos
end
function AimbotMod.UpdateTriggerbot()
    if not Options.Triggerbot or triggerbotClicking then return end
    local target = GetTriggerTarget()
    if not target then return end
    triggerbotClicking = true
    task.spawn(function()
        local delay = Options.RapidFire and 0.02 or ((Options.TriggerDelayMs or 30) / 1000)
        if delay > 0 then task.wait(delay) end
        FireWeapon()
        if Options.RapidFire then for _ = 1, 2 do task.wait(0.03) FireWeapon() end end
        triggerbotClicking = false
    end)
end
function AimbotMod.Update(isKeyDown)
    if wallbangShooting then return end
    local center = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    fovCircle.Position = center
    fovCircle.Radius = Options.AimbotFOV
    fovCircle.Visible = Options.VisibleFOV and not Options.RageAimbot
    fovCircle.Color = Color3.fromRGB(Options.FOVColorR, Options.FOVColorG, Options.FOVColorB)
    rageFovCircle.Position = center
    rageFovCircle.Radius = Options.RageFOV
    rageFovCircle.Visible = Options.RageAimbot and Options.RageFOVCircle

    if Options.RageAimbot and (Options.RageAlwaysOn or isKeyDown) then
        local target = AimbotMod.GetClosest(false)
        if target then
            local aimPos = AimbotMod.GetAimPosition(target, true)
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, aimPos), 1 / math.max(Options.RageSmooth, 1))
            if Options.RageAutoFire then
                local now = tick()
                if now - lastAutoFire >= (Options.RageAutoFireDelay or 50) / 1000 then
                    FireWeapon()
                    lastAutoFire = now
                end
            end
        end
    elseif Options.Aimbot and (isKeyDown or Options.AimAlwaysOn) then
        local target = AimbotMod.GetClosest(true)
        if target then
            local aimPos = AimbotMod.GetAimPosition(target, false)
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.lookAt(Camera.CFrame.Position, aimPos), 1 / math.max(Options.AimbotSmooth, 1))
        end
    end
    if Options.RageAimbot and Options.RageSilentOnShoot and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
        local target = AimbotMod.GetClosest(false)
        if target then
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, AimbotMod.GetAimPosition(target, true))
        end
    end
    AimbotMod.UpdateTriggerbot()
end

local MiscMod = {}
local spinAngle = 0
local infJumpConnection, noclipConnection = nil, nil
local lastXRay, lastInfJump = false, false
local lastInfJumpTick = 0

local function SetupInfiniteJump(state)
    if infJumpConnection then infJumpConnection:Disconnect() infJumpConnection = nil end
    if not state then return end
    infJumpConnection = UserInputService.JumpRequest:Connect(function()
        local char = LocalPlayer.Character
        if not char then return end
        local hrp = char:FindFirstChild("HumanoidRootPart")
        if not hrp then return end
        local delay = (Options.InfiniteJumpDelay or 20) / 100
        if tick() - lastInfJumpTick < delay then return end
        lastInfJumpTick = tick()
        local height = Options.InfiniteJumpHeight or 35
        local vel = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(vel.X, height, vel.Z)
    end)
    table.insert(_G.NL_Connections, infJumpConnection)
end

table.insert(_G.NL_Connections, UserInputService.JumpRequest:Connect(function()
    if not Options.JumpBoost then return end
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    if hum then
        jumpBoostUntil = tick() + 0.5
        hum.WalkSpeed = Options.JumpBoostSpeed or 28
    end
end))

function MiscMod.Update()
    Camera.FieldOfView = Options.CameraFOV
    if not isTeleporting then UpdateTPStatus() end
    local wh = WorldHash()
    if wh ~= lastWorldHash then ApplyWorldColors() lastWorldHash = wh end
    if Options.XRay ~= lastXRay then SetXRay(Options.XRay) lastXRay = Options.XRay end
    UpdateAllHitboxes()
    if Options.InfiniteJump ~= lastInfJump then
        SetupInfiniteJump(Options.InfiniteJump)
        lastInfJump = Options.InfiniteJump
    end
    if Options.Freecam then StartFreecam() else StopFreecam() end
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
    else StopFly() end
    if Options.JumpBoost and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            if tick() < jumpBoostUntil then hum.WalkSpeed = Options.JumpBoostSpeed or 28
            elseif hum.WalkSpeed == (Options.JumpBoostSpeed or 28) then hum.WalkSpeed = 16 end
        end
    end
    if Options.RageBhop and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum and UserInputService:IsKeyDown(Enum.KeyCode.Space) then hum.Jump = true end
    end
    if Options.RageNoFall and LocalPlayer.Character then
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then
            hum:SetStateEnabled(Enum.HumanoidStateType.FallingDown, false)
            hum:SetStateEnabled(Enum.HumanoidStateType.Ragdoll, false)
        end
    end
    if (Options.Spinbot or Options.AntiAim) and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = LocalPlayer.Character.HumanoidRootPart
        local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if hum then hum.AutoRotate = false end
        local yaw, pitch = 0, 0
        if Options.Spinbot then
            spinAngle = (spinAngle + (Options.SpinbotSpeed or 40)) % 360
            yaw = math.rad(spinAngle)
        elseif Options.AntiAim then
            local mode, spd = Options.AntiAimMode or 1, Options.AntiAimSpeed or 30
            if mode == 1 then spinAngle = (spinAngle + spd) % 360 yaw = math.rad(spinAngle)
            elseif mode == 2 then yaw = math.rad((tick() * 18) % 2 >= 1 and 90 or -90)
            elseif mode == 3 then yaw = math.rad(math.random(0, 360))
            else
                spinAngle = (spinAngle + spd) % 360
                yaw = math.rad(spinAngle + (((tick() * 22) % 2 >= 1) and 40 or -40))
            end
            if Options.AntiAimRandomYaw then yaw = yaw + math.rad(math.random(-25, 25)) end
        end
        if Options.AntiAimPitch then pitch = math.rad(85) end
        hrp.CFrame = CFrame.new(hrp.Position) * CFrame.Angles(pitch, yaw, 0)
    else
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid") then
            LocalPlayer.Character:FindFirstChildOfClass("Humanoid").AutoRotate = true
        end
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
            table.insert(_G.NL_Connections, noclipConnection)
        end
    else
        if noclipConnection then noclipConnection:Disconnect() noclipConnection = nil end
    end
    if Options.Godmode and LocalPlayer.Character then
        local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then humanoid.MaxHealth = math.huge humanoid.Health = math.huge end
    end
    if Options.AntiFreeze and LocalPlayer.Character then
        local char = LocalPlayer.Character
        local hrp = char:FindFirstChild("HumanoidRootPart")
        local hum = char:FindFirstChildOfClass("Humanoid")
        if hrp then
            hrp.Anchored = false
            for _, v in ipairs(hrp:GetChildren()) do
                if v:IsA("BodyVelocity") or v:IsA("BodyPosition") or v:IsA("BodyGyro")
                    or v:IsA("BodyAngularVelocity") or v:IsA("LinearVelocity")
                    or v:IsA("AngularVelocity") or v:IsA("AlignPosition")
                    or v:IsA("AlignOrientation") or v:IsA("VectorForce") then
                    if v ~= FlyBody then pcall(function() v:Destroy() end) end
                end
            end
        end
        if hum then
            if hum.PlatformStand then hum.PlatformStand = false end
            if hum.Sit then hum.Sit = false end
            if hum.WalkSpeed < 1 and tick() >= (jumpBoostUntil or 0) then hum.WalkSpeed = 16 end
        end
    end
end

table.insert(_G.NL_Connections, UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == TeleportBind then RefreshPlayerList() TeleportToSelected() end
    if input.KeyCode == ChatBind then SendChatMessage(ChatMessage) end
    if input.KeyCode == PrevPlayerBind and not Options.Freecam then SelectPreviousPlayer() end
    if input.KeyCode == NextPlayerBind and not Options.Freecam then SelectNextPlayer() end
end))

local MenuUI = {}
function MenuUI.Create()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = SCRIPT_TAG
    screenGui.ResetOnSpawn = false
    screenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame", screenGui)
    frame.Size = UDim2.new(0, 600, 0, 460)
    frame.Position = UDim2.new(0.5, -300, 0.22, 0)
    frame.BackgroundColor3 = Theme.Darker
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", frame).Color = Theme.Main

    local sidebar = Instance.new("Frame", frame)
    sidebar.Size = UDim2.new(0, 150, 1, 0)
    sidebar.BackgroundColor3 = Theme.Dark
    sidebar.BorderSizePixel = 0
    Instance.new("UICorner", sidebar).CornerRadius = UDim.new(0, 8)

    local logo = Instance.new("TextLabel", sidebar)
    logo.Size = UDim2.new(1, 0, 0, 50)
    logo.BackgroundTransparency = 1
    logo.Text = "NEVERLOSE"
    logo.TextColor3 = Theme.Soft
    logo.TextSize = 18
    logo.Font = Enum.Font.GothamBlack

    local container = Instance.new("Frame", frame)
    container.Size = UDim2.new(1, -165, 1, -20)
    container.Position = UDim2.new(0, 160, 0, 10)
    container.BackgroundTransparency = 1

    local tabButtons, tabContainers = {}, {}
    local tabsConfig = {
        {Name = "LEGITBOT", Y = 60}, {Name = "RAGEBOT", Y = 100},
        {Name = "VISUALS", Y = 140}, {Name = "WORLD", Y = 180},
        {Name = "MISC", Y = 220}, {Name = "CONFIGS", Y = 260}
    }
    local function switchTab(name)
        for tName, btn in pairs(tabButtons) do
            if tName == name then
                btn.BackgroundColor3 = Color3.fromRGB(25, 45, 70)
                btn.TextColor3 = Theme.Accent
                tabContainers[tName].Visible = true
            else
                btn.BackgroundTransparency = 1
                btn.TextColor3 = Theme.Gray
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
        btn.TextColor3 = Theme.Gray
        btn.TextSize = 11
        btn.Font = Enum.Font.GothamBold
        btn.TextXAlignment = Enum.TextXAlignment.Left
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        local tabContent = Instance.new("ScrollingFrame", container)
        tabContent.Size = UDim2.new(1, 0, 1, 0)
        tabContent.BackgroundTransparency = 1
        tabContent.CanvasSize = UDim2.new(0, 0, 0, 2600)
        tabContent.ScrollBarThickness = 4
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
        l.TextColor3 = Theme.Text
        l.TextSize = 12
        l.Font = Enum.Font.GothamSemibold
        l.TextXAlignment = Enum.TextXAlignment.Left
        local btn = Instance.new("TextButton", f)
        btn.Size = UDim2.new(0, 34, 0, 18)
        btn.Position = UDim2.new(0.95, -34, 0.5, -9)
        btn.BackgroundColor3 = Options[optKey] and Theme.Main or Color3.fromRGB(30, 40, 55)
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
            btn.BackgroundColor3 = Options[optKey] and Theme.Main or Color3.fromRGB(30, 40, 55)
            c.Position = Options[optKey] and UDim2.new(1, -15, 0, 3) or UDim2.new(0, 3, 0, 3)
        end)
        UIRefs[optKey] = { kind = "toggle", btn = btn, circle = c }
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
        l.TextColor3 = Theme.Gray
        l.TextSize = 11
        l.Font = Enum.Font.GothamSemibold
        l.TextXAlignment = Enum.TextXAlignment.Left
        local bg = Instance.new("TextButton", f)
        bg.Size = UDim2.new(1, 0, 0, 6)
        bg.Position = UDim2.new(0, 0, 0, 22)
        bg.BackgroundColor3 = Color3.fromRGB(35, 45, 60)
        bg.Text = ""
        Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 3)
        local fill = Instance.new("Frame", bg)
        local startPos = (Options[optKey] - min) / (max - min)
        fill.Size = UDim2.new(math.clamp(startPos, 0, 1), 0, 1, 0)
        fill.BackgroundColor3 = Theme.Main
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
        bg.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then sliding = true update(input) end
        end)
        bg.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end
        end)
        UserInputService.InputChanged:Connect(function(input)
            if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end
        end)
        UIRefs[optKey] = { kind = "slider", fill = fill, label = l, text = text, min = min, max = max }
    end
    local function createButton(parent, text, y, callback)
        local btn = Instance.new("TextButton", parent)
        btn.Size = UDim2.new(0.95, 0, 0, 28)
        btn.Position = UDim2.new(0.025, 0, 0, y)
        btn.BackgroundColor3 = Color3.fromRGB(40, 100, 170)
        btn.Text = text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.TextSize = 12
        btn.Font = Enum.Font.GothamBold
        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 4)
        btn.MouseButton1Click:Connect(callback)
        return btn
    end

    local legit = tabContainers["LEGITBOT"]
    createToggle(legit, "Enable Aimbot", 10, "Aimbot")
    createToggle(legit, "Always On", 50, "AimAlwaysOn")
    createToggle(legit, "WallCheck", 90, "WallCheck")
    createToggle(legit, "Sticky Aim", 130, "StickyAim")
    createToggle(legit, "Prediction", 170, "Prediction")
    createSlider(legit, "Prediction Amount", 210, 1, 40, "PredictionAmount")
    createToggle(legit, "FOV Circle", 260, "VisibleFOV")
    createSlider(legit, "Aimbot FOV", 300, 30, 700, "AimbotFOV")
    createSlider(legit, "Smoothness", 350, 1, 20, "AimbotSmooth")
    createToggle(legit, "Triggerbot (bez myszy)", 400, "Triggerbot")
    createSlider(legit, "Trigger Delay ms", 440, 0, 500, "TriggerDelayMs")
    createSlider(legit, "Trigger Angle", 490, 2, 20, "TriggerAngle")
    createSlider(legit, "Trigger Range", 540, 50, 500, "TriggerRange")
    createToggle(legit, "Rapid Fire", 590, "RapidFire")

    local rage = tabContainers["RAGEBOT"]
    createToggle(rage, "Rage Aimbot", 10, "RageAimbot")
    createToggle(rage, "Rage Always On", 50, "RageAlwaysOn")
    createSlider(rage, "Rage FOV", 90, 50, 1200, "RageFOV")
    createSlider(rage, "Rage Smooth (1=snap)", 140, 1, 15, "RageSmooth")
    createToggle(rage, "Rage WallCheck", 190, "RageWallCheck")
    createToggle(rage, "Rage FOV Circle", 230, "RageFOVCircle")
    createToggle(rage, "Rage Auto Fire", 270, "RageAutoFire")
    createSlider(rage, "Auto Fire Delay ms", 310, 10, 300, "RageAutoFireDelay")
    createToggle(rage, "Silent On Shoot", 360, "RageSilentOnShoot")
    createSlider(rage, "Priority 1dist 2hp 3fov", 400, 1, 3, "RageTargetPriority")
    createToggle(rage, "Body Aim", 450, "RageBodyAim")
    createToggle(rage, "Rage Prediction", 490, "RagePrediction")
    createSlider(rage, "Rage Pred Amount", 530, 1, 40, "RagePredictionAmt")
    createToggle(rage, "Hitbox Expander", 580, "HitboxExpander")
    createSlider(rage, "Hitbox Size", 620, 4, 30, "HitboxSize")
    createToggle(rage, "Hitbox Chams", 670, "HitboxChams")
    createToggle(rage, "Wallbang", 710, "KillAura")
    createSlider(rage, "Wallbang Range", 750, 10, 250, "KillAuraRange")
    createSlider(rage, "Wallbang Angle", 800, 2, 30, "KillAuraAngle")
    createToggle(rage, "Spinbot", 850, "Spinbot")
    createSlider(rage, "Spinbot Speed", 890, 5, 120, "SpinbotSpeed")
    createToggle(rage, "Anti-Aim", 940, "AntiAim")
    createSlider(rage, "AA Mode 1-4", 980, 1, 4, "AntiAimMode")
    createSlider(rage, "AA Speed", 1030, 5, 100, "AntiAimSpeed")
    createToggle(rage, "AA Pitch Down", 1080, "AntiAimPitch")
    createToggle(rage, "AA Random Yaw", 1120, "AntiAimRandomYaw")
    createToggle(rage, "Bunny Hop", 1160, "RageBhop")
    createToggle(rage, "No Fall", 1200, "RageNoFall")
    createToggle(rage, "Freecam", 1240, "Freecam")
    createSlider(rage, "Freecam Speed", 1280, 10, 100, "FreecamSpeed")

    local vis = tabContainers["VISUALS"]
    createToggle(vis, "ESP", 10, "ESP")
    createToggle(vis, "Names", 50, "NameESP")
    createToggle(vis, "Tracers", 90, "Tracers")
    createToggle(vis, "Chams", 130, "Chams")
    createToggle(vis, "Team Check", 170, "TeamCheck")
    createToggle(vis, "Head Dot", 210, "HeadDot")

    local world = tabContainers["WORLD"]
    createToggle(world, "Custom World Colors", 10, "CustomWorld")
    createSlider(world, "Ambient R", 50, 0, 255, "WorldAmbientR")
    createSlider(world, "Ambient G", 95, 0, 255, "WorldAmbientG")
    createSlider(world, "Ambient B", 140, 0, 255, "WorldAmbientB")
    createSlider(world, "Tint R", 185, 0, 255, "WorldTintR")
    createSlider(world, "Tint G", 230, 0, 255, "WorldTintG")
    createSlider(world, "Tint B", 275, 0, 255, "WorldTintB")
    createSlider(world, "Fog R", 320, 0, 255, "WorldFogR")
    createSlider(world, "Fog G", 365, 0, 255, "WorldFogG")
    createSlider(world, "Fog B", 410, 0, 255, "WorldFogB")
    createSlider(world, "Brightness", 455, 0, 10, "WorldBrightness")
    createSlider(world, "Saturation", 500, 0, 100, "WorldSaturation")
    createToggle(world, "X-Ray", 550, "XRay")

    -- ===== MISC + KILL SOUND =====
    local misc = tabContainers["MISC"]
    createSlider(misc, "Camera FOV", 10, 70, 120, "CameraFOV")
    createToggle(misc, "Infinite Jump", 60, "InfiniteJump")
    createSlider(misc, "Inf Jump Height (nizej=slabszy)", 100, 15, 60, "InfiniteJumpHeight")
    createSlider(misc, "Inf Jump Delay (x0.01s)", 150, 5, 100, "InfiniteJumpDelay")
    createToggle(misc, "Jump Boost", 200, "JumpBoost")
    createSlider(misc, "Jump Boost Speed", 240, 18, 50, "JumpBoostSpeed")
    createToggle(misc, "Noclip", 290, "Noclip")
    createToggle(misc, "Fly", 330, "Fly")
    createSlider(misc, "Fly Speed", 370, 20, 150, "FlySpeed")
    createToggle(misc, "Godmode", 420, "Godmode")
    createToggle(misc, "Anti-Freeze", 460, "AntiFreeze")

    createToggle(misc, "Kill Sound", 500, "KillSound")
    createToggle(misc, "Kill Sound tylko MOJE kille", 540, "KillSoundOnlyMine")
    createSlider(misc, "Kill Sound Volume", 580, 1, 10, "KillSoundVolume")
    createButton(misc, "RELOAD + TEST sound.mp3", 630, function()
        if ReloadKillSound() then
            PlayKillSound()
            print("[KillSound] OK – powinno byc slychac")
        else
            warn("[KillSound] Brak pliku – wrzuc sound.mp3 do workspace executora")
        end
    end)

    createToggle(misc, "Auto Execute", 670, "AutoExecute")

    selectedLabel = Instance.new("TextLabel", misc)
    selectedLabel.Size = UDim2.new(0.95, 0, 0, 22)
    selectedLabel.Position = UDim2.new(0.025, 0, 0, 710)
    selectedLabel.BackgroundTransparency = 1
    selectedLabel.Text = "Selected: None"
    selectedLabel.TextColor3 = Theme.Soft
    selectedLabel.TextSize = 13
    selectedLabel.Font = Enum.Font.GothamBold
    selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
    createButton(misc, "< Previous (Q)", 740, SelectPreviousPlayer)
    createButton(misc, "Next (E) >", 775, SelectNextPlayer)
    createButton(misc, "TELEPORT (T)", 810, function() RefreshPlayerList() TeleportToSelected() end)

    local cfg = tabContainers["CONFIGS"]
    local info = Instance.new("TextLabel", cfg)
    info.Size = UDim2.new(0.95, 0, 0, 40)
    info.Position = UDim2.new(0.025, 0, 0, 5)
    info.BackgroundTransparency = 1
    info.Text = "Folder: Neverlose/*.NL"
    info.TextColor3 = Theme.Gray
    info.TextSize = 11
    info.Font = Enum.Font.Gotham
    info.TextXAlignment = Enum.TextXAlignment.Left

    ConfigStatusLabel = Instance.new("TextLabel", cfg)
    ConfigStatusLabel.Size = UDim2.new(0.95, 0, 0, 20)
    ConfigStatusLabel.Position = UDim2.new(0.025, 0, 0, 50)
    ConfigStatusLabel.BackgroundTransparency = 1
    ConfigStatusLabel.Text = "Selected: none"
    ConfigStatusLabel.TextColor3 = Theme.Soft
    ConfigStatusLabel.TextSize = 12
    ConfigStatusLabel.Font = Enum.Font.GothamBold
    ConfigStatusLabel.TextXAlignment = Enum.TextXAlignment.Left

    local nameBox = Instance.new("TextBox", cfg)
    nameBox.Size = UDim2.new(0.95, 0, 0, 28)
    nameBox.Position = UDim2.new(0.025, 0, 0, 75)
    nameBox.BackgroundColor3 = Color3.fromRGB(20, 30, 45)
    nameBox.Text = "Rage"
    nameBox.PlaceholderText = "Nazwa configu"
    nameBox.TextColor3 = Color3.fromRGB(255, 255, 255)
    nameBox.TextSize = 12
    nameBox.Font = Enum.Font.Gotham
    nameBox.ClearTextOnFocus = false
    Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 4)

    createButton(cfg, "REFRESH", 110, function() if refreshConfigUI then refreshConfigUI() end end)
    createButton(cfg, "CREATE", 145, function()
        CreateConfig(nameBox.Text ~= "" and nameBox.Text or "Config")
        if refreshConfigUI then refreshConfigUI() end
    end)
    createButton(cfg, "SAVE", 180, function()
        SaveConfig(SelectedConfigName or nameBox.Text)
        if refreshConfigUI then refreshConfigUI() end
    end)
    createButton(cfg, "LOAD", 215, function() LoadConfig(SelectedConfigName) end)

    ConfigListFrame = Instance.new("ScrollingFrame", cfg)
    ConfigListFrame.Size = UDim2.new(0.95, 0, 0, 180)
    ConfigListFrame.Position = UDim2.new(0.025, 0, 0, 255)
    ConfigListFrame.BackgroundColor3 = Color3.fromRGB(15, 22, 35)
    ConfigListFrame.BorderSizePixel = 0
    ConfigListFrame.ScrollBarThickness = 6
    ConfigListFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
    Instance.new("UICorner", ConfigListFrame).CornerRadius = UDim.new(0, 6)

    refreshConfigUI = function()
        for _, child in ipairs(ConfigListFrame:GetChildren()) do
            if child:IsA("TextButton") or child:IsA("TextLabel") then child:Destroy() end
        end
        local files = ListConfigFiles()
        local y = 4
        if #files == 0 then
            local empty = Instance.new("TextLabel", ConfigListFrame)
            empty.Size = UDim2.new(1, -8, 0, 24)
            empty.Position = UDim2.new(0, 4, 0, 4)
            empty.BackgroundTransparency = 1
            empty.Text = "Brak .NL"
            empty.TextColor3 = Theme.Gray
            empty.TextSize = 11
            empty.Font = Enum.Font.Gotham
            ConfigListFrame.CanvasSize = UDim2.new(0, 0, 0, 40)
        else
            for _, fname in ipairs(files) do
                local b = Instance.new("TextButton", ConfigListFrame)
                b.Size = UDim2.new(1, -10, 0, 26)
                b.Position = UDim2.new(0, 5, 0, y)
                b.BackgroundColor3 = (SelectedConfigName == fname) and Color3.fromRGB(40, 100, 170) or Color3.fromRGB(30, 40, 55)
                b.Text = "  " .. fname
                b.TextColor3 = Color3.fromRGB(255, 255, 255)
                b.TextSize = 12
                b.Font = Enum.Font.Gotham
                b.TextXAlignment = Enum.TextXAlignment.Left
                Instance.new("UICorner", b).CornerRadius = UDim.new(0, 4)
                b.MouseButton1Click:Connect(function()
                    SelectedConfigName = fname
                    ConfigStatusLabel.Text = "Selected: " .. fname
                    nameBox.Text = fname:gsub("%.[Nn][Ll]$", "")
                    refreshConfigUI()
                end)
                y = y + 30
            end
            ConfigListFrame.CanvasSize = UDim2.new(0, 0, 0, y + 8)
        end
    end
    EnsureConfigFolder()
    refreshConfigUI()
    UpdateSelectedLabel()

    table.insert(_G.NL_Connections, UserInputService.InputBegan:Connect(function(input, gpe)
        if not gpe and input.KeyCode == Enum.KeyCode.Insert then
            frame.Visible = not frame.Visible
        end
    end))
end

for _, p in ipairs(Players:GetPlayers()) do ESPMod.Create(p) end
Players.PlayerAdded:Connect(ESPMod.Create)
Players.PlayerRemoving:Connect(function(p) ESPMod.Remove(p) RemoveHitbox(p) end)

MenuUI.Create()
SetupInfiniteJump(Options.InfiniteJump)
lastInfJump = Options.InfiniteJump

table.insert(_G.NL_Connections, RunService.RenderStepped:Connect(function()
    AimbotMod.Update(UserInputService:IsKeyDown(GetAimKey()))
    ESPMod.Update()
    MiscMod.Update()
end))

print("Get Better Get Neverlose! | Neverlose | ブロンディ")
