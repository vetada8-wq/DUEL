-- WENDIGO HUB v2 — ESP + Aimbot sigiloso (Delta movil)
-- Todo apagado al iniciar. ESP en pantalla con Drawing (no crea nada en Workspace).

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

local ESPOn, AimOn = false, false
local AimFOV = 110
local AimSpeed = 7.5
local RequireLineOfSight = true
local AimParts = {"Head", "UpperTorso", "Torso", "HumanoidRootPart"}

local function isAlly(p)
    return LocalPlayer.Team ~= nil and p.Team == LocalPlayer.Team
end

-- GUI: intenta gethui, luego CoreGui, y si no puede cae a PlayerGui
local function tryParent(g, parent)
    if not parent then return false end
    local ok = pcall(function() g.Parent = parent end)
    return ok and g.Parent == parent
end

local function newScreen(order)
    local g = Instance.new("ScreenGui")
    g.Name = tostring(math.random(1000000, 9999999))
    g.ResetOnSpawn = false
    g.IgnoreGuiInset = true
    g.DisplayOrder = order

    local parents = {}
    pcall(function()
        if gethui then
            local h = gethui()
            if h then table.insert(parents, h) end
        end
    end)
    pcall(function()
        local cg = game:GetService("CoreGui")
        if cg then table.insert(parents, cg) end
    end)
    table.insert(parents, LocalPlayer:WaitForChild("PlayerGui"))

    for _, p in ipairs(parents) do
        if tryParent(g, p) then break end
    end

    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(g)
        elseif protect_gui then protect_gui(g) end
    end)
    return g
end

local espGui = newScreen(1)
local uiGui = newScreen(2)

-- ============================================================
-- ESP 100% Drawing (externo a Roblox, invisible para el juego)
-- ============================================================
local hasDrawing = pcall(function()
    return type(Drawing.new) == "function"
end)
local espObjs = {}

local function clearEsp(p)
    local d = espObjs[p]
    if not d then return end
    for _, o in pairs(d) do
        pcall(function() o:Destroy() end)
    end
    espObjs[p] = nil
end

local function clearAllEsp()
    for p in pairs(espObjs) do clearEsp(p) end
end

local function makeObj(class, props)
    local ok, o = pcall(function() return Drawing.new(class) end)
    if not ok or not o then return nil end
    for k, v in pairs(props) do pcall(function() o[k] = v end) end
    return o
end

local function rootPart(c)
    return c and (c:FindFirstChild("HumanoidRootPart")
        or c:FindFirstChild("UpperTorso")
        or c:FindFirstChild("Torso"))
end

local function alive(p)
    local c = p.Character
    local h = c and c:FindFirstChildOfClass("Humanoid")
    local r = rootPart(c)
    return c ~= nil and h ~= nil and h.Health > 0 and r ~= nil
end

local function buildEsp(p)
    local c = p.Character
    local r = rootPart(c)
    if not r then return end

    local box = makeObj("Square", {
        Thickness = 1.5,
        Color = Color3.fromRGB(255, 70, 70),
        Filled = false,
        Visible = false,
    })
    local name = makeObj("Text", {
        Size = 14,
        Center = true,
        Outline = true,
        OutlineColor = Color3.fromRGB(0, 0, 0),
        Color = Color3.fromRGB(255, 255, 255),
        Text = p.Name,
        Visible = false,
    })
    local line = makeObj("Line", {
        Thickness = 1,
        Color = Color3.fromRGB(255, 70, 70),
        Visible = false,
    })
    if not box then return end
    espObjs[p] = {box = box, name = name, line = line}
end

local function updateEsp()
    if not hasDrawing then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end

    -- limpiar jugadores invalidos
    for p in pairs(espObjs) do
        if p.Parent == nil or not alive(p) or isAlly(p) or p == LocalPlayer then
            clearEsp(p)
        end
    end
    if not ESPOn then return end

    local v = cam.ViewportSize
    local localCf = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    local localPos = localCf and localCf.Position or cam.CFrame.Position
    local origin = cam.CFrame.Position

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and alive(p) and not isAlly(p) then
            local d = espObjs[p]
            if not d then buildEsp(p); d = espObjs[p] end
            if d and d.box then
                local c = p.Character
                local head = c:FindFirstChild("Head")
                local r = rootPart(c)
                if head and r then
                    local hpos, hvis = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.9, 0))
                    local fpos, fvis = cam:WorldToViewportPoint(r.Position - Vector3.new(0, 2.8, 0))
                    local dist = (r.Position - localPos).Magnitude
                    if hvis and fvis and hpos.Z > 0 and fpos.Z > 0 then
                        local h = math.max(math.abs(fpos.Y - hpos.Y), 24)
                        local w = h * 0.55
                        local cx = hpos.X
                        local cy = (hpos.Y + fpos.Y) * 0.5
                        d.box.Size = Vector2.new(w, h)
                        d.box.Position = Vector2.new(cx - w * 0.5, cy - h * 0.5)
                        d.box.Visible = true

                        if d.name then
                            d.name.Text = string.format("%s [%dm]", p.Name, math.floor(dist))
                            d.name.Position = Vector2.new(cx, cy - h * 0.5 - 12)
                            d.name.Visible = true
                        end
                        if d.line then
                            d.line.From = Vector2.new(v.X * 0.5, v.Y)
                            d.line.To = Vector2.new(cx, cy + h * 0.5)
                            d.line.Visible = true
                        end
                    else
                        d.box.Visible = false
                        if d.name then d.name.Visible = false end
                        if d.line then d.line.Visible = false end
                    end
                end
            end
        end
    end
end

-- fallback BillboardGui si el ejecutor no trae Drawing
local fallbackEsp = {}
local function updateFallbackEsp()
    for p in pairs(fallbackEsp) do
        if p.Parent == nil or not ESPOn or not alive(p) or isAlly(p) or p == LocalPlayer then
            local g = fallbackEsp[p]
            if g then g:Destroy() end
            fallbackEsp[p] = nil
        end
    end
    if not ESPOn then return end
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and alive(p) and not isAlly(p) and not fallbackEsp[p] then
            local c = p.Character
            local r = rootPart(c)
            if r then
                local h = Instance.new("Highlight")
                h.FillColor = Color3.fromRGB(255, 70, 70)
                h.OutlineColor = Color3.new(1, 1, 1)
                h.FillTransparency = 0.75
                h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
                h.Adornee = c
                h.Parent = c
                local g = Instance.new("BillboardGui")
                g.Size = UDim2.new(8, 0, 1.6, 0)
                g.StudsOffset = Vector3.new(0, 2.5, 0)
                g.AlwaysOnTop = true
                g.Adornee = r
                g.Parent = r
                local t = Instance.new("TextLabel")
                t.Size = UDim2.new(1, 0, 1, 0)
                t.BackgroundTransparency = 1
                t.TextColor3 = Color3.fromRGB(255, 255, 255)
                t.Font = Enum.Font.GothamBold
                t.TextScaled = true
                t.Text = p.Name
                t.Parent = g
                fallbackEsp[p] = g
            end
        end
    end
end

task.spawn(function()
    while true do
        task.wait(0.12)
        if hasDrawing then updateEsp() else updateFallbackEsp() end
    end
end)

-- ============================================================
-- Aimbot con visibilidad y suavizado
-- ============================================================
local function aimPart(c)
    if not c then return nil end
    for _, n in ipairs(AimParts) do
        local b = c:FindFirstChild(n)
        if b and b:IsA("BasePart") then return b end
    end
    return nil
end

local function hasLOS(cam, targetPos)
    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {LocalPlayer.Character}
    local result = Workspace:Raycast(cam.CFrame.Position, targetPos - cam.CFrame.Position, params)
    return result == nil
end

RunService.RenderStepped:Connect(function(dt)
    if not AimOn then return end
    local cam = Workspace.CurrentCamera
    if not cam then return end
    local v = cam.ViewportSize
    local ctr = Vector2.new(v.X * 0.5, v.Y * 0.5)
    local best, bd = nil, AimFOV

    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and alive(p) and not isAlly(p) then
            local b = aimPart(p.Character)
            if b then
                local sp, on = cam:WorldToViewportPoint(b.Position)
                if on and sp.Z > 0 then
                    local d = (Vector2.new(sp.X, sp.Y) - ctr).Magnitude
                    if d < bd then
                        if not RequireLineOfSight or hasLOS(cam, b.Position) then
                            bd = d
                            best = b
                        end
                    end
                end
            end
        end
    end

    if best then
        local goal = CFrame.lookAt(cam.CFrame.Position, best.Position)
        local alpha = math.clamp(dt * AimSpeed, 0, 1)
        cam.CFrame = cam.CFrame:Lerp(goal, alpha)
    end
end)

-- ============================================================
-- UI exotica WENDIGO
-- ============================================================
local sg = uiGui
local function corner(o, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r)
    c.Parent = o
    return c
end

local function stroke(o, col, th, grad)
    local s = Instance.new("UIStroke")
    s.Color = col
    s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    if grad then
        s.Color = Color3.new(1, 1, 1)
        local g = Instance.new("UIGradient")
        if typeof(grad) == "ColorSequence" then
            g.Color = grad
        elseif type(grad) == "table" and grad[1] then
            g.Color = ColorSequence.new(grad)
        end
        g.Rotation = 45
        g.Parent = s
    end
    s.Parent = o
    return s
end

local function label(parent, text, pos, size, ts, col, align, font)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Position = pos
    t.Size = size
    t.Font = font or Enum.Font.GothamBold
    t.TextSize = ts
    t.TextColor3 = col or Color3.fromRGB(245, 245, 250)
    t.TextXAlignment = align or Enum.TextXAlignment.Left
    t.Text = text
    t.Parent = parent
    return t
end

local NEON1 = Color3.fromRGB(180, 60, 255)
local NEON2 = Color3.fromRGB(0, 220, 255)
local NEON3 = Color3.fromRGB(255, 60, 140)

-- Panel exotico principal
local hub = Instance.new("Frame")
hub.Visible = false
hub.Size = UDim2.new(0, 250, 0, 150)
hub.Position = UDim2.new(1, -266, 0, 90)
hub.BackgroundColor3 = Color3.fromRGB(8, 8, 16)
hub.BorderSizePixel = 0
hub.Parent = sg
corner(hub, 18)
stroke(hub, NEON1, 1.5, ColorSequence.new({NEON1, NEON2, NEON3}))

local glow = Instance.new("ImageLabel")
glow.Size = UDim2.new(1, 40, 1, 40)
glow.Position = UDim2.new(0, -20, 0, -20)
glow.BackgroundTransparency = 1
glow.Image = "rbxassetid://5028857084"
glow.ImageColor3 = NEON1
glow.ImageTransparency = 0.72
glow.ZIndex = 0
glow.Parent = hub

local title = label(hub, "WENDIGO", UDim2.new(0, 16, 0, 12), UDim2.new(1, -60, 0, 24), 18, Color3.fromRGB(255, 255, 255))
local tg = Instance.new("UIGradient")
tg.Color = ColorSequence.new({NEON2, NEON1, NEON3})
tg.Parent = title

local sub = label(hub, "PHANTOM EDITION", UDim2.new(0, 16, 0, 36), UDim2.new(1, -60, 0, 16), 10, Color3.fromRGB(150, 150, 175), nil, Enum.Font.Gotham)
sub.TextTransparency = 0.1

local hclose = Instance.new("TextButton")
hclose.Size = UDim2.new(0, 26, 0, 26)
hclose.Position = UDim2.new(1, -36, 0, 12)
hclose.BackgroundColor3 = Color3.fromRGB(18, 12, 30)
hclose.BorderSizePixel = 0
hclose.Text = "×"
hclose.Font = Enum.Font.GothamBold
hclose.TextSize = 16
hclose.TextColor3 = Color3.fromRGB(230, 220, 255)
hclose.Parent = hub
corner(hclose, 9)
stroke(hclose, NEON1, 1)

local function makeToggle(parent, text, x, w)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w, 0, 46)
    b.Position = UDim2.new(0, x, 0, 72)
    b.BackgroundColor3 = Color3.fromRGB(16, 14, 30)
    b.BorderSizePixel = 0
    b.Text = text .. "\nOFF"
    b.Font = Enum.Font.GothamBold
    b.TextSize = 13
    b.TextColor3 = Color3.fromRGB(235, 235, 250)
    b.Parent = parent
    corner(b, 12)
    local st = stroke(b, Color3.fromRGB(50, 40, 90), 1)
    return b, st
end

local espBtn, espSt = makeToggle(hub, "ESP", 16, 104)
local aimBtn, aimSt = makeToggle(hub, "AIM", 130, 104)

local function paint()
    espBtn.Text = "ESP\n" .. (ESPOn and "ON" or "OFF")
    espBtn.BackgroundColor3 = ESPOn and Color3.fromRGB(60, 24, 120) or Color3.fromRGB(16, 14, 30)
    espSt.Color = ESPOn and NEON2 or Color3.fromRGB(50, 40, 90)
    aimBtn.Text = "AIM\n" .. (AimOn and "ON" or "OFF")
    aimBtn.BackgroundColor3 = AimOn and Color3.fromRGB(60, 24, 120) or Color3.fromRGB(16, 14, 30)
    aimSt.Color = AimOn and NEON3 or Color3.fromRGB(50, 40, 90)
end
paint()

-- Handle flotante
local handle = Instance.new("TextButton")
handle.Visible = false
handle.Size = UDim2.new(0, 36, 0, 36)
handle.Position = UDim2.new(1, -52, 0, 90)
handle.BackgroundColor3 = Color3.fromRGB(10, 8, 20)
handle.BackgroundTransparency = 0.05
handle.BorderSizePixel = 0
handle.Text = "◈"
handle.Font = Enum.Font.GothamBold
handle.TextSize = 18
handle.TextColor3 = NEON2
handle.Parent = sg
corner(handle, 18)
stroke(handle, NEON1, 1.5, ColorSequence.new({NEON1, NEON2}))

-- Launcher
local launcher = Instance.new("Frame")
launcher.Size = UDim2.new(0, 360, 0, 230)
launcher.Position = UDim2.new(0.5, 0, 0.5, 0)
launcher.AnchorPoint = Vector2.new(0.5, 0.5)
launcher.BackgroundColor3 = Color3.fromRGB(8, 8, 16)
launcher.BorderSizePixel = 0
launcher.Parent = sg
corner(launcher, 18)
stroke(launcher, NEON1, 1.5, ColorSequence.new({NEON1, NEON2, NEON3}))

local lglow = Instance.new("ImageLabel")
lglow.Size = UDim2.new(1, 50, 1, 50)
lglow.Position = UDim2.new(0, -25, 0, -25)
lglow.BackgroundTransparency = 1
lglow.Image = "rbxassetid://5028857084"
lglow.ImageColor3 = NEON1
lglow.ImageTransparency = 0.75
lglow.ZIndex = 0
lglow.Parent = launcher

local ltitle = label(launcher, "WENDIGO HUB", UDim2.new(0, 18, 0, 14), UDim2.new(1, -80, 0, 28), 22, Color3.fromRGB(255, 255, 255))
local ltg = Instance.new("UIGradient")
ltg.Color = ColorSequence.new({NEON2, NEON1, NEON3})
ltg.Parent = ltitle

local lclose = Instance.new("TextButton")
lclose.Size = UDim2.new(0, 34, 0, 32)
lclose.Position = UDim2.new(1, -48, 0, 14)
lclose.BackgroundColor3 = Color3.fromRGB(18, 12, 30)
lclose.BorderSizePixel = 0
lclose.Text = "×"
lclose.Font = Enum.Font.GothamBold
lclose.TextSize = 20
lclose.TextColor3 = Color3.fromRGB(230, 220, 255)
lclose.Parent = launcher
corner(lclose, 9)
stroke(lclose, NEON1, 1)

local card = Instance.new("Frame")
card.Position = UDim2.new(0, 16, 0, 62)
card.Size = UDim2.new(1, -32, 0, 148)
card.BackgroundColor3 = Color3.fromRGB(15, 13, 28)
card.BorderSizePixel = 0
card.Parent = launcher
corner(card, 14)
stroke(card, Color3.fromRGB(42, 34, 78), 1)

local icon = Instance.new("Frame")
icon.Position = UDim2.new(0, 14, 0, 44)
icon.Size = UDim2.new(0, 62, 0, 62)
icon.BackgroundColor3 = Color3.new(1, 1, 1)
icon.BorderSizePixel = 0
icon.Parent = card
corner(icon, 14)
stroke(icon, NEON2, 1.5)

local ig = Instance.new("UIGradient")
ig.Rotation = 45
ig.Color = ColorSequence.new({NEON1, NEON3, NEON2})
ig.Parent = icon

local iw = label(icon, "W", UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 30, Color3.new(1, 1, 1), Enum.TextXAlignment.Center)
iw.TextYAlignment = Enum.TextYAlignment.Center

label(card, "Wendigo", UDim2.new(0, 90, 0, 42), UDim2.new(1, -210, 0, 26), 20, Color3.fromRGB(255, 255, 255))
label(card, "ESP + Aimbot", UDim2.new(0, 90, 0, 70), UDim2.new(1, -210, 0, 20), 13, Color3.fromRGB(160, 150, 200), nil, Enum.Font.Gotham)

local launch = Instance.new("TextButton")
launch.Size = UDim2.new(0, 100, 0, 42)
launch.Position = UDim2.new(1, -114, 0, 54)
launch.BackgroundColor3 = Color3.fromRGB(50, 24, 100)
launch.BorderSizePixel = 0
launch.Text = "Launch"
launch.Font = Enum.Font.GothamBold
launch.TextSize = 15
launch.TextColor3 = Color3.fromRGB(255, 255, 255)
launch.Parent = card
corner(launch, 12)
stroke(launch, NEON2, 1.5, ColorSequence.new({NEON2, NEON1}))

-- Selector
local selector = Instance.new("Frame")
selector.Visible = false
selector.Size = UDim2.new(0, 420, 0, 320)
selector.Position = UDim2.new(0.5, 0, 0.5, 0)
selector.AnchorPoint = Vector2.new(0.5, 0.5)
selector.BackgroundColor3 = Color3.fromRGB(7, 7, 14)
selector.BorderSizePixel = 0
selector.Parent = sg
corner(selector, 18)
stroke(selector, NEON1, 1.5, ColorSequence.new({NEON1, NEON2, NEON3}))

local stitle = label(selector, "SELECT A HUB", UDim2.new(0, 20, 0, 16), UDim2.new(1, -210, 0, 30), 22, Color3.fromRGB(255, 255, 255))
local stg = Instance.new("UIGradient")
stg.Color = ColorSequence.new({NEON2, NEON1, NEON3})
stg.Parent = stitle

local back = Instance.new("TextButton")
back.Size = UDim2.new(0, 88, 0, 32)
back.Position = UDim2.new(1, -148, 0, 14)
back.BackgroundColor3 = Color3.fromRGB(18, 12, 30)
back.BorderSizePixel = 0
back.Text = "‹ BACK"
back.Font = Enum.Font.GothamBold
back.TextSize = 12
back.TextColor3 = Color3.fromRGB(230, 220, 255)
back.Parent = selector
corner(back, 9)
stroke(back, NEON1, 1)

local xclose = Instance.new("TextButton")
xclose.Size = UDim2.new(0, 36, 0, 32)
xclose.Position = UDim2.new(1, -52, 0, 14)
xclose.BackgroundColor3 = Color3.fromRGB(18, 12, 30)
xclose.BorderSizePixel = 0
xclose.Text = "×"
xclose.Font = Enum.Font.GothamBold
xclose.TextSize = 20
xclose.TextColor3 = Color3.fromRGB(230, 220, 255)
xclose.Parent = selector
corner(xclose, 9)
stroke(xclose, NEON1, 1)

local function hubCard(name, games, letter, c1, c2, x, y)
    local c = Instance.new("Frame")
    c.Size = UDim2.new(0, 188, 0, 104)
    c.Position = UDim2.new(0, x, 0, y)
    c.BackgroundColor3 = Color3.fromRGB(14, 12, 26)
    c.BorderSizePixel = 0
    c.Parent = selector
    corner(c, 14)
    stroke(c, Color3.fromRGB(44, 36, 84), 1)

    local ic = Instance.new("Frame")
    ic.Size = UDim2.new(0, 46, 0, 46)
    ic.Position = UDim2.new(0, 12, 0, 14)
    ic.BackgroundColor3 = Color3.new(1, 1, 1)
    ic.BorderSizePixel = 0
    ic.Parent = c
    corner(ic, 11)
    stroke(ic, Color3.fromRGB(70, 60, 120), 1)

    local gr = Instance.new("UIGradient")
    gr.Rotation = 45
    gr.Color = ColorSequence.new(c1, c2)
    gr.Parent = ic

    local lt = label(ic, letter, UDim2.new(0, 0, 0, 0), UDim2.new(1, 0, 1, 0), 18, Color3.new(1, 1, 1), Enum.TextXAlignment.Center)
    lt.TextYAlignment = Enum.TextYAlignment.Center

    label(c, name, UDim2.new(0, 68, 0, 16), UDim2.new(1, -80, 0, 22), 15, Color3.fromRGB(255, 255, 255))
    label(c, games, UDim2.new(0, 68, 0, 38), UDim2.new(1, -80, 0, 18), 12, Color3.fromRGB(150, 140, 190), nil, Enum.Font.Gotham)

    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 90, 0, 30)
    b.Position = UDim2.new(1, -102, 0, 62)
    b.BackgroundColor3 = Color3.fromRGB(38, 20, 78)
    b.BorderSizePixel = 0
    b.Text = "Open Hub"
    b.Font = Enum.Font.GothamBold
    b.TextSize = 12
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Parent = c
    corner(b, 9)
    stroke(b, NEON2, 1, ColorSequence.new({NEON2, NEON1}))
    return b
end

local bSilent = hubCard("Silent Hub", "3 games", "S", Color3.fromRGB(32, 48, 96), Color3.fromRGB(10, 14, 30), 16, 64)
local bSynergy = hubCard("Synergy Hub", "11 games", "SY", Color3.fromRGB(84, 48, 140), Color3.fromRGB(26, 20, 60), 216, 64)
local bSnow = hubCard("Snow Hub", "6 games", "SN", Color3.fromRGB(52, 110, 150), Color3.fromRGB(18, 36, 54), 16, 180)
local bYisus = hubCard("Yisus Hub", "1 game", "Y", Color3.fromRGB(90, 76, 62), Color3.fromRGB(26, 24, 22), 216, 180)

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
    if not ESPOn then clearAllEsp() end
    paint()
end)

aimBtn.MouseButton1Click:Connect(function()
    AimOn = not AimOn
    paint()
end)

-- Drag del handle flotante
local dragging, moved = false, false
local dStart = Vector2.new()
local hStart, bStart = UDim2.new(), UDim2.new()

handle.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        moved = false
        dStart = i.Position
        hStart = handle.Position
        bStart = hub.Position
    end
end)

UserInputService.InputChanged:Connect(function(i)
    if not dragging then return end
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

UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1
        or i.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

handle.MouseButton1Click:Connect(function()
    if not moved then hub.Visible = not hub.Visible end
end)
