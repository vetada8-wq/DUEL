-- Asesinos VS Oficiales de Policía — WENDIGO HUB (ESP + Aimbot)
local P = game:GetService("Players")
local RS = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local WS = game:GetService("Workspace")
local LP = P.LocalPlayer

local ESPOn, AimOn = false, false
local ESP = {}
local AimRadius, AimSmooth = 120, 0.22
local AimParts = {"Head", "UpperTorso", "Torso", "HumanoidRootPart"}

local function ally(p) return LP.Team ~= nil and p.Team == LP.Team end

local function root(c)
    return c and (c:FindFirstChild("HumanoidRootPart")
        or c:FindFirstChild("UpperTorso")
        or c:FindFirstChild("Torso"))
end

local function alive(p)
    local c = p.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    return c ~= nil and h ~= nil and h.Health > 0
end

local function clearESP(p)
    local d = ESP[p]
    if not d then return end
    if d.h then d.h:Destroy() end
    if d.g then d.g:Destroy() end
    ESP[p] = nil
end

local function buildESP(p)
    clearESP(p)
    if not ESPOn or p == LP or not alive(p) or ally(p) then return end

    local c = p.Character
    local col = Color3.fromRGB(255, 70, 70)

    local h = Instance.new("Highlight")
    h.FillColor = col
    h.OutlineColor = Color3.new(1, 1, 1)
    h.FillTransparency = 0.72
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Adornee = c
    h.Parent = c

    local r = root(c)
    if not r then ESP[p] = {h=h, c=c}; return end

    local g = Instance.new("BillboardGui")
    g.Size = UDim2.new(8, 0, 1.6, 0)
    g.StudsOffset = Vector3.new(0, 2.5, 0)
    g.AlwaysOnTop = true
    g.Adornee = r
    g.Parent = r

    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, 0, 1, 0)
    t.BackgroundTransparency = 1
    t.TextColor3 = col
    t.Font = Enum.Font.GothamBold
    t.TextScaled = true
    t.Text = p.Name
    t.Parent = g

    ESP[p] = {h=h, g=g, c=c}
end

local function refreshESP()
    for p, d in pairs(ESP) do
        if p.Parent == nil or not ESPOn or not alive(p) or ally(p) or p.Character ~= d.c then
            clearESP(p)
        end
    end
    if not ESPOn then return end
    for _, p in ipairs(P:GetPlayers()) do
        if not ESP[p] and p ~= LP and alive(p) and not ally(p) then
            buildESP(p)
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.35)
        refreshESP()
    end
end)

-- GUI
local pg
local ok, res = pcall(function()
    return (gethui and gethui()) or game:GetService("CoreGui")
end)
if ok and res then pg = res else pg = LP:WaitForChild("PlayerGui") end

local sg = Instance.new("ScreenGui")
sg.Name = tostring(math.random(100000, 999999))
sg.ResetOnSpawn = false
sg.IgnoreGuiInset = true
sg.DisplayOrder = 1
sg.Parent = pg
if syn and syn.protect_gui then pcall(syn.protect_gui, sg) end

local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = o
    return c
end

local function stroke(o, col, th)
    local s = Instance.new("UIStroke")
    s.Color = col
    s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = o
    return s
end

local function txtLabel(parent, text, pos, size, textSize, color, align, font)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Position = pos
    t.Size = size
    t.Font = font or Enum.Font.GothamBold
    t.TextSize = textSize
    t.TextColor3 = color or Color3.fromRGB(245, 245, 250)
    t.TextXAlignment = align or Enum.TextXAlignment.Left
    t.Text = text
    t.Parent = parent
    return t
end

local function topBtn(parent, text, w, pos, size)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 0, 32)
    b.Position = pos
    b.BackgroundColor3 = Color3.fromRGB(13, 13, 18)
    b.BorderSizePixel = 0
    b.Text = text
    b.Font = Enum.Font.GothamBold
    b.TextSize = size
    b.TextColor3 = Color3.fromRGB(235, 235, 242)
    b.Parent = parent
    corner(b, 8)
    stroke(b, Color3.fromRGB(38, 38, 52), 1)
    return b
end

-- Panel WENDIGO
local hub = Instance.new("Frame")
hub.Visible = false
hub.Size = UDim2.new(0, 216, 0, 98)
hub.Position = UDim2.new(1, -230, 0, 84)
hub.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
hub.BorderSizePixel = 0
hub.Parent = sg
corner(hub, 14)
stroke(hub, Color3.fromRGB(38, 38, 52), 1)

txtLabel(hub, "WENDIGO", UDim2.new(0, 12, 0, 10), UDim2.new(1, -48, 0, 22), 16, Color3.fromRGB(220, 70, 70))

local hclose = Instance.new("TextButton")
hclose.Size = UDim2.new(0, 24, 0, 22)
hclose.Position = UDim2.new(1, -32, 0, 8)
hclose.BackgroundColor3 = Color3.fromRGB(18, 18, 26)
hclose.BorderSizePixel = 0
hclose.Text = "×"
hclose.Font = Enum.Font.GothamBold
hclose.TextSize = 16
hclose.TextColor3 = Color3.fromRGB(200, 200, 210)
hclose.Parent = hub
corner(hclose, 7)
stroke(hclose, Color3.fromRGB(40, 40, 54), 1)

local espBtn = Instance.new("TextButton")
espBtn.Size = UDim2.new(0.5, -18, 0, 40)
espBtn.Position = UDim2.new(0, 12, 0, 44)
espBtn.BorderSizePixel = 0
espBtn.Font = Enum.Font.GothamBold
espBtn.TextSize = 14
espBtn.TextColor3 = Color3.fromRGB(235, 235, 245)
espBtn.Text = "ESP OFF"
espBtn.Parent = hub
corner(espBtn, 10)
local espSt = stroke(espBtn, Color3.fromRGB(42, 42, 56), 1)

local aimBtn = Instance.new("TextButton")
aimBtn.Size = UDim2.new(0.5, -18, 0, 40)
aimBtn.Position = UDim2.new(0.5, 6, 0, 44)
aimBtn.BorderSizePixel = 0
aimBtn.Font = Enum.Font.GothamBold
aimBtn.TextSize = 14
aimBtn.TextColor3 = Color3.fromRGB(235, 235, 245)
aimBtn.Text = "AIM OFF"
aimBtn.Parent = hub
corner(aimBtn, 10)
local aimSt = stroke(aimBtn, Color3.fromRGB(42, 42, 56), 1)

local function paint()
    espBtn.Text = ESPOn and "ESP ON" or "ESP OFF"
    espBtn.BackgroundColor3 = ESPOn and Color3.fromRGB(54, 38, 108) or Color3.fromRGB(20, 20, 28)
    espSt.Color = ESPOn and Color3.fromRGB(112, 90, 214) or Color3.fromRGB(42, 42, 56)

    aimBtn.Text = AimOn and "AIM ON" or "AIM OFF"
    aimBtn.BackgroundColor3 = AimOn and Color3.fromRGB(54, 38, 108) or Color3.fromRGB(20, 20, 28)
    aimSt.Color = AimOn and Color3.fromRGB(112, 90, 214) or Color3.fromRGB(42, 42, 56)
end
paint()

-- Botón flotante
local handle = Instance.new("TextButton")
handle.Visible = false
handle.Size = UDim2.new(0, 32, 0, 32)
handle.Position = UDim2.new(1, -46, 0, 84)
handle.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
handle.BackgroundTransparency = 0.1
handle.BorderSizePixel = 0
handle.Text = "•••"
handle.Font = Enum.Font.GothamBold
handle.TextSize = 14
handle.TextColor3 = Color3.fromRGB(200, 200, 212)
handle.Parent = sg
corner(handle, 10)
stroke(handle, Color3.fromRGB(44, 44, 58), 1)

-- Launcher
local launcher = Instance.new("Frame")
launcher.Size = UDim2.new(0, 360, 0, 214)
launcher.Position = UDim2.new(0.5, 0, 0.5, 0)
launcher.AnchorPoint = Vector2.new(0.5, 0.5)
launcher.BackgroundColor3 = Color3.fromRGB(10, 10, 14)
launcher.BorderSizePixel = 0
launcher.Parent = sg
corner(launcher, 16)
stroke(launcher, Color3.fromRGB(38, 38, 52), 1)

txtLabel(launcher, "WENDIGO HUB", UDim2.new(0, 18, 0, 14), UDim2.new(1, -80, 0, 28), 22)

local lclose = topBtn(launcher, "×", 34, UDim2.new(1, -48, 0, 14), 20)

local card = Instance.new("Frame")
card.Position = UDim2.new(0, 16, 0, 62)
card.Size = UDim2.new(1, -32, 0, 134)
card.BackgroundColor3 = Color3.fromRGB(17, 17, 23)
card.BorderSizePixel = 0
card.Parent = launcher
corner(card, 12)
stroke(card, Color3.fromRGB(38, 38, 52), 1)

local icon = Instance.new("Frame")
icon.Position = UDim2.new(0, 14, 0, 38)
icon.Size = UDim2.new(0, 58, 0, 58)
icon.BackgroundColor3 = Color3.new(1, 1, 1)
icon.BorderSizePixel = 0
icon.Parent = card
corner(icon, 12)
stroke(icon, Color3.fromRGB(55, 55, 78), 1)

local grad = Instance.new("UIGradient")
grad.Rotation = 45
grad.Color = ColorSequence.new(Color3.fromRGB(80, 46, 150), Color3.fromRGB(30, 56, 140))
grad.Parent = icon

local iw = txtLabel(icon, "W", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 30, Color3.new(1, 1, 1), Enum.TextXAlignment.Center)
iw.TextYAlignment = Enum.TextYAlignment.Center

txtLabel(card, "Wendigo", UDim2.new(0, 88, 0, 38), UDim2.new(1, -212, 0, 26), 19)
txtLabel(card, "ESP + Aimbot", UDim2.new(0, 88, 0, 64), UDim2.new(1, -212, 0, 20), 13, Color3.fromRGB(140, 140, 158), nil, Enum.Font.Gotham)

local launch = Instance.new("TextButton")
launch.Size = UDim2.new(0, 98, 0, 40)
launch.Position = UDim2.new(1, -112, 0, 47)
launch.BackgroundColor3 = Color3.fromRGB(38, 26, 74)
launch.BorderSizePixel = 0
launch.Text = "Launch"
launch.Font = Enum.Font.GothamBold
launch.TextSize = 15
launch.TextColor3 = Color3.fromRGB(245, 245, 250)
launch.Parent = card
corner(launch, 10)
stroke(launch, Color3.fromRGB(86, 66, 168), 1)

-- Selector de hubs
local selector = Instance.new("Frame")
selector.Visible = false
selector.Size = UDim2.new(0, 420, 0, 300)
selector.Position = UDim2.new(0.5, 0, 0.5, 0)
selector.AnchorPoint = Vector2.new(0.5, 0.5)
selector.BackgroundColor3 = Color3.fromRGB(8, 8, 12)
selector.BorderSizePixel = 0
selector.Parent = sg
corner(selector, 16)
stroke(selector, Color3.fromRGB(36, 36, 50), 1)

txtLabel(selector, "SELECT A HUB", UDim2.new(0, 20, 0, 16), UDim2.new(1, -210, 0, 30), 22)

local back = topBtn(selector, "‹ BACK", 88, UDim2.new(1, -146, 0, 14), 12)
local xclose = topBtn(selector, "×", 36, UDim2.new(1, -52, 0, 14), 20)

local function hubCard(name, games, letter, c1, c2, x, y)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, 188, 0, 100)
    c.Position = UDim2.new(0, x, 0, y)
    c.BackgroundColor3 = Color3.fromRGB(16, 16, 21)
    c.BorderSizePixel = 0
    c.Parent = selector
    corner(c, 12)
    stroke(c, Color3.fromRGB(33, 33, 46), 1)

    local ic = Instance.new("Frame")
    ic.Size = UDim2.new(0, 46, 0, 46)
    ic.Position = UDim2.new(0, 12, 0, 14)
    ic.BackgroundColor3 = Color3.new(1, 1, 1)
    ic.BorderSizePixel = 0
    ic.Parent = c
    corner(ic, 10)
    stroke(ic, Color3.fromRGB(50, 50, 68), 1)

    local gr = Instance.new("UIGradient")
    gr.Rotation = 45
    gr.Color = ColorSequence.new(c1, c2)
    gr.Parent = ic

    local lt = txtLabel(ic, letter, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 18, Color3.new(1, 1, 1), Enum.TextXAlignment.Center)
    lt.TextYAlignment = Enum.TextYAlignment.Center

    txtLabel(c, name, UDim2.new(0, 68, 0, 16), UDim2.new(1, -80, 0, 22), 15)
    txtLabel(c, games, UDim2.new(0, 68, 0, 38), UDim2.new(1, -80, 0, 18), 12, Color3.fromRGB(140, 140, 158), nil, Enum.Font.Gotham)

    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 90, 0, 28)
    b.Position = UDim2.new(1, -102, 0, 62)
    b.BackgroundColor3 = Color3.fromRGB(30, 24, 56)
    b.BorderSizePixel = 0
    b.Text = "Open Hub"
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(245, 245, 250)
    b.Parent = c
    corner(b, 8)
    stroke(b, Color3.fromRGB(66, 54, 118), 1)
    return b
end

local bSilent = hubCard("Silent Hub", "3 games", "S", Color3.fromRGB(32, 48, 96), Color3.fromRGB(10, 14, 30), 16, 64)
local bSynergy = hubCard("Synergy Hub", "11 games", "SY", Color3.fromRGB(84, 48, 140), Color3.fromRGB(26, 20, 60), 216, 64)
local bSnow = hubCard("Snow Hub", "6 games", "SN", Color3.fromRGB(52, 110, 150), Color3.fromRGB(18, 36, 54), 16, 174)
local bYisus = hubCard("Yisus Hub", "1 game", "Y", Color3.fromRGB(90, 76, 62), Color3.fromRGB(26, 24, 22), 216, 174)

-- Eventos
local function openHub()
    selector.Visible = false
    launcher.Visible = false
    handle.Visible = true
    hub.Visible = true
end

launch.MouseButton1Click:Connect(function()
    launcher.Visible = false
    selector.Visible = true
    handle.Visible = false
    hub.Visible = false
end)

back.MouseButton1Click:Connect(function()
    selector.Visible = false
    launcher.Visible = true
end)

lclose.MouseButton1Click:Connect(function()
    launcher.Visible = false
    handle.Visible = true
end)

xclose.MouseButton1Click:Connect(function()
    selector.Visible = false
    handle.Visible = true
end)

bSilent.MouseButton1Click:Connect(openHub)
bSynergy.MouseButton1Click:Connect(openHub)
bSnow.MouseButton1Click:Connect(openHub)
bYisus.MouseButton1Click:Connect(openHub)

hclose.MouseButton1Click:Connect(function()
    hub.Visible = false
end)

espBtn.MouseButton1Click:Connect(function()
    ESPOn = not ESPOn
    if ESPOn then
        refreshESP()
    else
        for p in pairs(ESP) do clearESP(p) end
    end
    paint()
end)

aimBtn.MouseButton1Click:Connect(function()
    AimOn = not AimOn
    paint()
end)

-- Drag del botón flotante
local drag, moved = false, false
local dStart = Vector2.new()
local hStart, bStart = UDim2.new(), UDim2.new()

handle.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
        drag = true
        moved = false
        dStart = i.Position
        hStart = handle.Position
        bStart = hub.Position
    end
end)

UIS.InputChanged:Connect(function(i)
    if not drag then return end
    if i.UserInputType == Enum.UserInputType.MouseMovement
        or i.UserInputType == Enum.UserInputType.Touch then
        local d = i.Position - dStart
        if d.Magnitude > 6 then moved = true end
        if moved then
            handle.Position = UDim2.new(
                hStart.X.Scale, hStart.X.Offset + d.X,
                hStart.Y.Scale, hStart.Y.Offset + d.Y
            )
            hub.Position = UDim2.new(
                bStart.X.Scale, bStart.X.Offset + d.X,
                bStart.Y.Scale, bStart.Y.Offset + d.Y
            )
        end
    end
end)

UIS.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
        drag = false
    end
end)

handle.MouseButton1Click:Connect(function()
    if not moved then hub.Visible = not hub.Visible end
end)

-- Aimbot
local function aimPart(c)
    if not c then return nil end
    for _, n in ipairs(AimParts) do
        local b = c:FindFirstChild(n)
        if b and b:IsA("BasePart") then return b end
    end
    return nil
end

RS.RenderStepped:Connect(function()
    if not AimOn then return end

    local cam = WS.CurrentCamera
    if not cam then return end

    local v = cam.ViewportSize
    local ctr = Vector2.new(v.X * 0.5, v.Y * 0.5)
    local best, bd = nil, AimRadius

    for _, p in ipairs(P:GetPlayers()) do
        if p ~= LP and alive(p) and not ally(p) then
            local b = aimPart(p.Character)
            if b then
                local sp, on = cam:WorldToViewportPoint(b.Position)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - ctr).Magnitude
                    if d < bd then bd = d; best = b end
                end
            end
        end
    end

    if best then
        local o = cam.CFrame.Position
        cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(o, best.Position), AimSmooth)
    end
end)
