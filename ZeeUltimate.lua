-- [[ Zee's Ultimate Edition - Fixed & Optimized ]]
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- --- Settings ---
local Settings = {
    Enabled = false,
    MenuKey = Enum.KeyCode.B,
    AimbotKey = Enum.KeyCode.V,
    FOV = 150,
    WallCheck = true,
    TeamCheck = true,
}

-- --- Rainbow Logic ---
local Hue = 0
local function getRainbow() return Color3.fromHSV(Hue, 1, 1) end
RunService.Heartbeat:Connect(function() Hue = (Hue + 0.002) % 1 end)

-- --- ESP & Visuals Setup ---
local Visuals = {}
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 2
FOVCircle.NumSides = 60

local function createESP(p)
    if p == LocalPlayer then return end
    Visuals[p] = {
        Box = Drawing.new("Square"),
        Line = Drawing.new("Line"),
        Text = Drawing.new("Text")
    }
end

local function removeESP(p)
    if Visuals[p] then
        for _, obj in pairs(Visuals[p]) do obj:Remove() end
        Visuals[p] = nil
    end
end

for _, p in pairs(Players:GetPlayers()) do createESP(p) end
Players.PlayerAdded:Connect(createESP)
Players.PlayerRemoving:Connect(removeESP)

-- --- Main Loop ---
RunService.RenderStepped:Connect(function()
    local rb = getRainbow()
    FOVCircle.Visible = Settings.Enabled
    FOVCircle.Radius = Settings.FOV
    FOVCircle.Position = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y/2)
    FOVCircle.Color = rb

    for p, v in pairs(Visuals) do
        if p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") and p.Character.Humanoid.Health > 0 then
            local char = p.Character
            local head = char.Head
            local hum = char.Humanoid
            local pos, on = Camera:WorldToViewportPoint(head.Position)

            if on then
                local sizeY = 2000 / pos.Z
                v.Box.Visible = true
                v.Box.Color = rb
                v.Box.Size = Vector2.new(sizeY/1.5, sizeY)
                v.Box.Position = Vector2.new(pos.X - (v.Box.Size.X/2), pos.Y - (v.Box.Size.Y/2.5))
                v.Box.Thickness = 1

                v.Line.Visible = true
                v.Line.Color = rb
                v.Line.From = Vector2.new(Camera.ViewportSize.X/2, Camera.ViewportSize.Y)
                v.Line.To = Vector2.new(pos.X, pos.Y)

                v.Text.Visible = true
                v.Text.Color = rb
                v.Text.Position = Vector2.new(pos.X, pos.Y - 45)
                v.Text.Center, v.Text.Outline = true, true
                v.Text.Text = string.format("%s [%d HP]", p.Name, math.floor(hum.Health))
            else
                v.Box.Visible, v.Line.Visible, v.Text.Visible = false, false, false
            end
        else
            v.Box.Visible, v.Line.Visible, v.Text.Visible = false, false, false
        end
    end

    if Settings.Enabled and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Head") then
        local target, dist = nil, math.huge
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= LocalPlayer and p.Character and p.Character:FindFirstChild("Head") and p.Character.Humanoid.Health > 0 then
                if Settings.TeamCheck and p.Team == LocalPlayer.Team then continue end
                
                local h = p.Character.Head
                local pos, on = Camera:WorldToViewportPoint(h.Position)
                if on and (Vector2.new(pos.X, pos.Y) - FOVCircle.Position).Magnitude <= Settings.FOV then
                    local isVisible = true
                    if Settings.WallCheck then
                        local origin = Camera.CFrame.Position
                        local params = RaycastParams.new()
                        params.FilterType = Enum.RaycastFilterType.Exclude
                        params.FilterDescendantsInstances = {LocalPlayer.Character, p.Character}
                        local res = workspace:Raycast(origin, h.Position - origin, params)
                        if res and not res.Instance:IsDescendantOf(p.Character) then isVisible = false end
                    end

                    if isVisible then
                        local m = (h.Position - LocalPlayer.Character.Head.Position).Magnitude
                        if m < dist then target = p dist = m end
                    end
                end
            end
        end
        if target then Camera.CFrame = CFrame.new(Camera.CFrame.Position, target.Character.Head.Position) end
    end
end)

-- --- UI Setup ---
local G = Instance.new("ScreenGui", game:GetService("CoreGui"))
local F = Instance.new("Frame", G)
F.Size, F.Position, F.BackgroundColor3 = UDim2.new(0, 180, 0, 260), UDim2.new(0.05, 0, 0.4, 0), Color3.fromRGB(20, 20, 20)
F.Active, F.Draggable = true, true
Instance.new("UICorner", F)

local T = Instance.new("TextLabel", F)
T.Size, T.Text, T.TextColor3, T.BackgroundTransparency = UDim2.new(1,0,0,40), "Script By Zee (B)", Color3.new(1,1,1), 1
T.Font, T.TextSize = Enum.Font.SourceSansBold, 18

local function btn(txt, pos, func)
    local b = Instance.new("TextButton", F)
    b.Size, b.Position, b.BackgroundColor3, b.Text, b.TextColor3 = UDim2.new(0.85, 0, 0, 30), pos, Color3.fromRGB(45, 45, 45), txt, Color3.new(1,1,1)
    Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(func)
    return b
end

local bA = btn("Aimbot: OFF (V)", UDim2.new(0.075, 0, 0.18, 0), function() Settings.Enabled = not Settings.Enabled end)
local bW = btn("WallCheck: ON", UDim2.new(0.075, 0, 0.33, 0), function() Settings.WallCheck = not Settings.WallCheck end)
local bT = btn("TeamCheck: ON", UDim2.new(0.075, 0, 0.48, 0), function() Settings.TeamCheck = not Settings.TeamCheck end)

local FI = Instance.new("TextBox", F)
FI.Size, FI.Position, FI.BackgroundColor3, FI.TextColor3 = UDim2.new(0.85, 0, 0, 30), UDim2.new(0.075, 0, 0.63, 0), Color3.fromRGB(35, 35, 35), Color3.new(1, 1, 1)
FI.Text = "FOV: 150"
Instance.new("UICorner", FI)
FI.FocusLost:Connect(function() 
    local v = tonumber(FI.Text:match("%d+"))
    if v then Settings.FOV = math.clamp(v, 1, 800) end
    FI.Text = "FOV: "..Settings.FOV
end)

RunService.Heartbeat:Connect(function()
    bA.Text = Settings.Enabled and "Aimbot: ON (V)" or "Aimbot: OFF (V)"
    bW.Text = Settings.WallCheck and "WallCheck: ON" or "WallCheck: OFF"
    bT.Text = Settings.TeamCheck and "TeamCheck: ON" or "TeamCheck: OFF"
end)

UserInputService.InputBegan:Connect(function(i, p)
    if not p then
        if i.KeyCode == Settings.MenuKey then F.Visible = not F.Visible
        elseif i.KeyCode == Settings.AimbotKey then Settings.Enabled = not Settings.Enabled end
    end
end)
