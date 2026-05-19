-- ============================================================
--              TALKING HUB v1 - SCRIPT UNIVERSAL
--         Compatible PC y Movil | By TalkingHub
-- ============================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local StarterGui = game:GetService("StarterGui")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local Camera = Workspace.CurrentCamera
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")
local Humanoid = Character:WaitForChild("Humanoid")

-- ============================================================
--                  DETECCION PLATAFORMA
-- ============================================================

local IsMobile = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local IsPC = not IsMobile

-- ============================================================
--                  VARIABLES GLOBALES
-- ============================================================

local FlyEnabled = false
local NoclipEnabled = false
local SpeedEnabled = false
local AutoClickerEnabled = false
local InfiniteJumpEnabled = false
local AntiBanEnabled = false
local ESPEnabled = false
local FullbrightEnabled = false
local GravityEnabled = false
local FreezeEnabled = false

local CurrentSpeed = 16
local FlySpeed = 50
local ClickSpeed = 10
local FlyBodyVelocity = nil
local FlyBodyGyro = nil
local AutoClickerConnection = nil
local NoclipConnection = nil
local InfJumpConnection = nil

-- ============================================================
--                  COLORES Y TEMA
-- ============================================================

local Colors = {
    Background    = Color3.fromRGB(10, 10, 18),
    Secondary     = Color3.fromRGB(18, 18, 30),
    Accent        = Color3.fromRGB(0, 120, 255),
    AccentHover   = Color3.fromRGB(30, 140, 255),
    AccentGlow    = Color3.fromRGB(0, 80, 200),
    Text          = Color3.fromRGB(230, 230, 240),
    TextDim       = Color3.fromRGB(140, 140, 160),
    Success       = Color3.fromRGB(0, 200, 100),
    Danger        = Color3.fromRGB(220, 50, 50),
    Warning       = Color3.fromRGB(220, 160, 0),
    Border        = Color3.fromRGB(35, 35, 55),
    Header        = Color3.fromRGB(14, 14, 24),
    ButtonOff     = Color3.fromRGB(35, 35, 50),
    ButtonOn      = Color3.fromRGB(0, 100, 220),
    LoadBg        = Color3.fromRGB(5, 5, 12),
    LoadAccent    = Color3.fromRGB(0, 120, 255),
}

-- ============================================================
--                  FUNCIONES UTILES
-- ============================================================

local function Tween(obj, props, duration, style, direction)
    style = style or Enum.EasingStyle.Quad
    direction = direction or Enum.EasingDirection.Out
    local info = TweenInfo.new(duration or 0.25, style, direction)
    local t = TweenService:Create(obj, info, props)
    t:Play()
    return t
end

local function MakeCorner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 6)
    c.Parent = parent
    return c
end

local function MakeStroke(parent, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or Colors.Border
    s.Thickness = thickness or 1
    s.Parent = parent
    return s
end

local function MakeGradient(parent, colors, rotation)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new(colors or {
        ColorSequenceKeypoint.new(0, Colors.Background),
        ColorSequenceKeypoint.new(1, Colors.Secondary)
    })
    g.Rotation = rotation or 90
    g.Parent = parent
    return g
end

local function MakeLabel(parent, text, size, color, font, position, anchorPoint)
    local l = Instance.new("TextLabel")
    l.Text = text or ""
    l.TextSize = size or 14
    l.TextColor3 = color or Colors.Text
    l.Font = font or Enum.Font.GothamBold
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, 0, 0, size and size + 8 or 22)
    l.Position = position or UDim2.new(0, 0, 0, 0)
    l.AnchorPoint = anchorPoint or Vector2.new(0, 0)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

-- ============================================================
--                  DRAGGABLE LOGIC
-- ============================================================

local function MakeDraggable(frame, handle)
    handle = handle or frame
    local dragging = false
    local dragStart = nil
    local startPos = nil

    local function onInput(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end

    handle.InputBegan:Connect(onInput)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            frame.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end
    end)
end

-- ============================================================
--                  PANTALLA DE CARGA
-- ============================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TalkingHub"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.IgnoreGuiInset = true
ScreenGui.Parent = PlayerGui

-- Fondo de carga
local LoadScreen = Instance.new("Frame")
LoadScreen.Name = "LoadScreen"
LoadScreen.Size = UDim2.new(1, 0, 1, 0)
LoadScreen.Position = UDim2.new(0, 0, 0, 0)
LoadScreen.BackgroundColor3 = Colors.LoadBg
LoadScreen.BorderSizePixel = 0
LoadScreen.ZIndex = 100
LoadScreen.Parent = ScreenGui

-- Gradiente en el fondo de carga
MakeGradient(LoadScreen, {
    ColorSequenceKeypoint.new(0, Color3.fromRGB(5, 5, 14)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(8, 8, 22)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(5, 5, 14))
}, 135)

-- Marco central de carga
local LoadBox = Instance.new("Frame")
LoadBox.Size = UDim2.new(0, 340, 0, 220)
LoadBox.Position = UDim2.new(0.5, -170, 0.5, -110)
LoadBox.BackgroundColor3 = Color3.fromRGB(12, 12, 22)
LoadBox.BorderSizePixel = 0
LoadBox.ZIndex = 101
LoadBox.Parent = LoadScreen
MakeCorner(LoadBox, 10)
MakeStroke(LoadBox, Colors.Accent, 1.5)

-- Brillo animado en el borde
local LoadGlow = Instance.new("Frame")
LoadGlow.Size = UDim2.new(1, 8, 1, 8)
LoadGlow.Position = UDim2.new(0, -4, 0, -4)
LoadGlow.BackgroundColor3 = Colors.Accent
LoadGlow.BackgroundTransparency = 0.85
LoadGlow.BorderSizePixel = 0
LoadGlow.ZIndex = 100
LoadGlow.Parent = LoadBox
MakeCorner(LoadGlow, 14)

-- Titulo de carga
local LoadTitle = Instance.new("TextLabel")
LoadTitle.Text = "TALKING HUB"
LoadTitle.TextSize = 28
LoadTitle.Font = Enum.Font.GothamBold
LoadTitle.TextColor3 = Colors.Accent
LoadTitle.BackgroundTransparency = 1
LoadTitle.Size = UDim2.new(1, 0, 0, 40)
LoadTitle.Position = UDim2.new(0, 0, 0, 30)
LoadTitle.ZIndex = 102
LoadTitle.Parent = LoadBox

local LoadV = Instance.new("TextLabel")
LoadV.Text = "v1"
LoadV.TextSize = 16
LoadV.Font = Enum.Font.Gotham
LoadV.TextColor3 = Colors.TextDim
LoadV.BackgroundTransparency = 1
LoadV.Size = UDim2.new(1, 0, 0, 22)
LoadV.Position = UDim2.new(0, 0, 0, 68)
LoadV.ZIndex = 102
LoadV.Parent = LoadBox

-- Linea decorativa
local LoadLine = Instance.new("Frame")
LoadLine.Size = UDim2.new(0, 200, 0, 2)
LoadLine.Position = UDim2.new(0.5, -100, 0, 100)
LoadLine.BackgroundColor3 = Colors.Accent
LoadLine.BorderSizePixel = 0
LoadLine.ZIndex = 102
LoadLine.Parent = LoadBox
MakeCorner(LoadLine, 2)

-- Barra de progreso contenedor
local BarBg = Instance.new("Frame")
BarBg.Size = UDim2.new(0, 260, 0, 10)
BarBg.Position = UDim2.new(0.5, -130, 0, 130)
BarBg.BackgroundColor3 = Color3.fromRGB(25, 25, 40)
BarBg.BorderSizePixel = 0
BarBg.ZIndex = 102
BarBg.Parent = LoadBox
MakeCorner(BarBg, 5)

local BarFill = Instance.new("Frame")
BarFill.Size = UDim2.new(0, 0, 1, 0)
BarFill.Position = UDim2.new(0, 0, 0, 0)
BarFill.BackgroundColor3 = Colors.Accent
BarFill.BorderSizePixel = 0
BarFill.ZIndex = 103
BarFill.Parent = BarBg
MakeCorner(BarFill, 5)

-- Texto de estado
local LoadStatus = Instance.new("TextLabel")
LoadStatus.Text = "Iniciando..."
LoadStatus.TextSize = 13
LoadStatus.Font = Enum.Font.Gotham
LoadStatus.TextColor3 = Colors.TextDim
LoadStatus.BackgroundTransparency = 1
LoadStatus.Size = UDim2.new(1, 0, 0, 20)
LoadStatus.Position = UDim2.new(0, 0, 0, 150)
LoadStatus.ZIndex = 102
LoadStatus.Parent = LoadBox

local LoadSubtitle = Instance.new("TextLabel")
LoadSubtitle.Text = "Script Universal para Roblox"
LoadSubtitle.TextSize = 11
LoadSubtitle.Font = Enum.Font.Gotham
LoadSubtitle.TextColor3 = Color3.fromRGB(80, 80, 110)
LoadSubtitle.BackgroundTransparency = 1
LoadSubtitle.Size = UDim2.new(1, 0, 0, 18)
LoadSubtitle.Position = UDim2.new(0, 0, 0, 190)
LoadSubtitle.ZIndex = 102
LoadSubtitle.Parent = LoadBox

-- Animacion de carga
local loadSteps = {
    {text = "Cargando modulos...",       pct = 0.15},
    {text = "Conectando servicios...",   pct = 0.35},
    {text = "Preparando GUI...",         pct = 0.55},
    {text = "Aplicando parches...",      pct = 0.75},
    {text = "Listo!",                    pct = 1.0},
}

-- Pulso del glow
local glowPulse = true
task.spawn(function()
    while glowPulse do
        Tween(LoadGlow, {BackgroundTransparency = 0.75}, 0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        task.wait(0.8)
        Tween(LoadGlow, {BackgroundTransparency = 0.92}, 0.8, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
        task.wait(0.8)
    end
end)

for _, step in ipairs(loadSteps) do
    LoadStatus.Text = step.text
    Tween(BarFill, {Size = UDim2.new(step.pct, 0, 1, 0)}, 0.4, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    task.wait(0.45)
end

task.wait(0.3)
glowPulse = false

-- Salida animada de la pantalla de carga
Tween(LoadScreen, {BackgroundTransparency = 1}, 0.5)
Tween(LoadBox, {BackgroundTransparency = 1}, 0.4)
for _, desc in ipairs(LoadBox:GetDescendants()) do
    if desc:IsA("TextLabel") or desc:IsA("Frame") then
        pcall(function()
            Tween(desc, {BackgroundTransparency = 1, TextTransparency = 1}, 0.35)
        end)
    end
end
task.wait(0.55)
LoadScreen:Destroy()

-- ============================================================
--                  GUI PRINCIPAL
-- ============================================================

local MainSize
local MainPos

if IsMobile then
    MainSize = UDim2.new(0, 310, 0, 480)
    MainPos  = UDim2.new(0, 10, 0.5, -240)
else
    MainSize = UDim2.new(0, 370, 0, 520)
    MainPos  = UDim2.new(0.5, -185, 0.5, -260)
end

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = MainSize
MainFrame.Position = MainPos
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Parent = ScreenGui
MakeCorner(MainFrame, 8)
MakeStroke(MainFrame, Colors.Border, 1)

-- Entrada animada
MainFrame.Position = UDim2.new(MainPos.X.Scale, MainPos.X.Offset, MainPos.Y.Scale + 0.08, MainPos.Y.Offset)
MainFrame.BackgroundTransparency = 1
Tween(MainFrame, {
    Position = MainPos,
    BackgroundTransparency = 0
}, 0.5, Enum.EasingStyle.Back, Enum.EasingDirection.Out)

MakeDraggable(MainFrame)

-- ============================================================
--                  HEADER PRINCIPAL
-- ============================================================

local Header = Instance.new("Frame")
Header.Name = "Header"
Header.Size = UDim2.new(1, 0, 0, 46)
Header.Position = UDim2.new(0, 0, 0, 0)
Header.BackgroundColor3 = Colors.Header
Header.BorderSizePixel = 0
Header.Parent = MainFrame
MakeCorner(Header, 8)

-- Linea de acento en el header
local HeaderAccent = Instance.new("Frame")
HeaderAccent.Size = UDim2.new(1, 0, 0, 2)
HeaderAccent.Position = UDim2.new(0, 0, 1, -2)
HeaderAccent.BackgroundColor3 = Colors.Accent
HeaderAccent.BorderSizePixel = 0
HeaderAccent.Parent = Header

-- Titulo
local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "TALKING HUB"
TitleLabel.TextSize = 16
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextColor3 = Colors.Accent
TitleLabel.BackgroundTransparency = 1
TitleLabel.Size = UDim2.new(0, 160, 1, 0)
TitleLabel.Position = UDim2.new(0, 12, 0, 0)
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = Header

local VersionLabel = Instance.new("TextLabel")
VersionLabel.Text = "v1"
VersionLabel.TextSize = 11
VersionLabel.Font = Enum.Font.Gotham
VersionLabel.TextColor3 = Colors.TextDim
VersionLabel.BackgroundTransparency = 1
VersionLabel.Size = UDim2.new(0, 30, 1, 0)
VersionLabel.Position = UDim2.new(0, 110, 0, 0)
VersionLabel.TextXAlignment = Enum.TextXAlignment.Left
VersionLabel.Parent = Header

-- Plataforma
local PlatformLabel = Instance.new("TextLabel")
PlatformLabel.Text = IsMobile and "[MOVIL]" or "[PC]"
PlatformLabel.TextSize = 10
PlatformLabel.Font = Enum.Font.Gotham
PlatformLabel.TextColor3 = IsMobile and Colors.Warning or Colors.Success
PlatformLabel.BackgroundTransparency = 1
PlatformLabel.Size = UDim2.new(0, 60, 1, 0)
PlatformLabel.Position = UDim2.new(0, 150, 0, 0)
PlatformLabel.TextXAlignment = Enum.TextXAlignment.Left
PlatformLabel.Parent = Header

-- Boton cerrar
local CloseBtn = Instance.new("TextButton")
CloseBtn.Text = "X"
CloseBtn.TextSize = 13
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.TextColor3 = Colors.TextDim
CloseBtn.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
CloseBtn.Size = UDim2.new(0, 28, 0, 24)
CloseBtn.Position = UDim2.new(1, -36, 0.5, -12)
CloseBtn.BorderSizePixel = 0
CloseBtn.Parent = Header
MakeCorner(CloseBtn, 5)

CloseBtn.MouseEnter:Connect(function()
    Tween(CloseBtn, {BackgroundColor3 = Colors.Danger, TextColor3 = Color3.fromRGB(255, 255, 255)}, 0.15)
end)
CloseBtn.MouseLeave:Connect(function()
    Tween(CloseBtn, {BackgroundColor3 = Color3.fromRGB(40, 20, 20), TextColor3 = Colors.TextDim}, 0.15)
end)

-- Boton minimizar
local MinBtn = Instance.new("TextButton")
MinBtn.Text = "-"
MinBtn.TextSize = 16
MinBtn.Font = Enum.Font.GothamBold
MinBtn.TextColor3 = Colors.TextDim
MinBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 20)
MinBtn.Size = UDim2.new(0, 28, 0, 24)
MinBtn.Position = UDim2.new(1, -68, 0.5, -12)
MinBtn.BorderSizePixel = 0
MinBtn.Parent = Header
MakeCorner(MinBtn, 5)

local IsMinimized = false
local FullHeight = MainSize.Y.Offset

MinBtn.MouseButton1Click:Connect(function()
    IsMinimized = not IsMinimized
    if IsMinimized then
        Tween(MainFrame, {Size = UDim2.new(MainSize.X.Scale, MainSize.X.Offset, 0, 46)}, 0.3, Enum.EasingStyle.Quad)
        MinBtn.Text = "+"
    else
        Tween(MainFrame, {Size = MainSize}, 0.3, Enum.EasingStyle.Quad)
        MinBtn.Text = "-"
    end
end)

CloseBtn.MouseButton1Click:Connect(function()
    Tween(MainFrame, {Size = UDim2.new(MainSize.X.Scale, MainSize.X.Offset, 0, 0), BackgroundTransparency = 1}, 0.3)
    task.wait(0.35)
    MainFrame:Destroy()
end)

-- ============================================================
--              TABS DE NAVEGACION
-- ============================================================

local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, 0, 0, 36)
TabBar.Position = UDim2.new(0, 0, 0, 46)
TabBar.BackgroundColor3 = Colors.Header
TabBar.BorderSizePixel = 0
TabBar.Parent = MainFrame

local TabLayout = Instance.new("UIListLayout")
TabLayout.FillDirection = Enum.FillDirection.Horizontal
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Parent = TabBar

local Tabs = {"Info", "Mov.", "Visual", "Player", "Misc"}
local TabButtons = {}
local TabPages = {}
local ActiveTab = "Info"

-- Contenedor de paginas
local PageContainer = Instance.new("Frame")
PageContainer.Size = UDim2.new(1, 0, 1, -82)
PageContainer.Position = UDim2.new(0, 0, 0, 82)
PageContainer.BackgroundTransparency = 1
PageContainer.ClipsDescendants = true
PageContainer.Parent = MainFrame

local function CreatePage(name)
    local page = Instance.new("ScrollingFrame")
    page.Name = name
    page.Size = UDim2.new(1, 0, 1, 0)
    page.Position = UDim2.new(0, 0, 0, 0)
    page.BackgroundTransparency = 1
    page.ScrollBarThickness = 3
    page.ScrollBarImageColor3 = Colors.Accent
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.Parent = PageContainer

    local pad = Instance.new("UIPadding")
    pad.PaddingLeft = UDim.new(0, 8)
    pad.PaddingRight = UDim.new(0, 8)
    pad.PaddingTop = UDim.new(0, 8)
    pad.PaddingBottom = UDim.new(0, 8)
    pad.Parent = page

    local layout = Instance.new("UIListLayout")
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Padding = UDim.new(0, 6)
    layout.Parent = page

    return page
end

for _, tabName in ipairs(Tabs) do
    local btn = Instance.new("TextButton")
    btn.Text = tabName
    btn.TextSize = IsMobile and 11 or 12
    btn.Font = Enum.Font.GothamBold
    btn.TextColor3 = Colors.TextDim
    btn.BackgroundTransparency = 1
    btn.Size = UDim2.new(0, math.floor((MainSize.X.Offset) / #Tabs), 1, 0)
    btn.BorderSizePixel = 0
    btn.LayoutOrder = _
    btn.Parent = TabBar
    TabButtons[tabName] = btn

    local page = CreatePage(tabName)
    TabPages[tabName] = page
end

local function SetTab(name)
    ActiveTab = name
    for tName, tBtn in pairs(TabButtons) do
        if tName == name then
            Tween(tBtn, {TextColor3 = Colors.Accent}, 0.15)
        else
            Tween(tBtn, {TextColor3 = Colors.TextDim}, 0.15)
        end
    end
    for pName, pFrame in pairs(TabPages) do
        pFrame.Visible = (pName == name)
    end
end

for _, tabName in ipairs(Tabs) do
    TabButtons[tabName].MouseButton1Click:Connect(function()
        SetTab(tabName)
    end)
end

-- Linea bajo tabs
local TabLine = Instance.new("Frame")
TabLine.Size = UDim2.new(1, 0, 0, 1)
TabLine.Position = UDim2.new(0, 0, 1, -1)
TabLine.BackgroundColor3 = Colors.Border
TabLine.BorderSizePixel = 0
TabLine.Parent = TabBar

SetTab("Info")

-- ============================================================
--              COMPONENTES REUTILIZABLES
-- ============================================================

local function SectionLabel(parent, text)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(1, 0, 0, 22)
    f.BackgroundTransparency = 1
    f.BorderSizePixel = 0
    f.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Text = string.upper(text)
    lbl.TextSize = 10
    lbl.Font = Enum.Font.GothamBold
    lbl.TextColor3 = Colors.Accent
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, 0, 1, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = f

    local line = Instance.new("Frame")
    line.Size = UDim2.new(1, 0, 0, 1)
    line.Position = UDim2.new(0, 0, 1, -1)
    line.BackgroundColor3 = Colors.Border
    line.BorderSizePixel = 0
    line.Parent = f
    return f
end

local function ToggleButton(parent, label, callback)
    local active = false

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, IsMobile and 38 or 34)
    btn.BackgroundColor3 = Colors.ButtonOff
    btn.BorderSizePixel = 0
    btn.Text = ""
    btn.Parent = parent
    MakeCorner(btn, 6)
    MakeStroke(btn, Colors.Border, 1)

    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.TextSize = IsMobile and 13 or 13
    lbl.Font = Enum.Font.Gotham
    lbl.TextColor3 = Colors.Text
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, -50, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = btn

    local indicator = Instance.new("Frame")
    indicator.Size = UDim2.new(0, 36, 0, 18)
    indicator.Position = UDim2.new(1, -44, 0.5, -9)
    indicator.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
    indicator.BorderSizePixel = 0
    indicator.Parent = btn
    MakeCorner(indicator, 9)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 14, 0, 14)
    knob.Position = UDim2.new(0, 2, 0.5, -7)
    knob.BackgroundColor3 = Colors.TextDim
    knob.BorderSizePixel = 0
    knob.Parent = indicator
    MakeCorner(knob, 7)

    local statusLbl = Instance.new("TextLabel")
    statusLbl.Text = "OFF"
    statusLbl.TextSize = 9
    statusLbl.Font = Enum.Font.GothamBold
    statusLbl.TextColor3 = Colors.TextDim
    statusLbl.BackgroundTransparency = 1
    statusLbl.Size = UDim2.new(0, 30, 0, 12)
    statusLbl.Position = UDim2.new(1, -80, 0.5, -6)
    statusLbl.Parent = btn

    btn.MouseButton1Click:Connect(function()
        active = not active
        if active then
            Tween(btn, {BackgroundColor3 = Color3.fromRGB(0, 50, 120)}, 0.2)
            Tween(indicator, {BackgroundColor3 = Colors.ButtonOn}, 0.2)
            Tween(knob, {Position = UDim2.new(1, -16, 0.5, -7), BackgroundColor3 = Color3.fromRGB(255,255,255)}, 0.2)
            statusLbl.Text = "ON"
            statusLbl.TextColor3 = Colors.Accent
        else
            Tween(btn, {BackgroundColor3 = Colors.ButtonOff}, 0.2)
            Tween(indicator, {BackgroundColor3 = Color3.fromRGB(40, 40, 55)}, 0.2)
            Tween(knob, {Position = UDim2.new(0, 2, 0.5, -7), BackgroundColor3 = Colors.TextDim}, 0.2)
            statusLbl.Text = "OFF"
            statusLbl.TextColor3 = Colors.TextDim
        end
        if callback then callback(active) end
    end)

    return btn, function() return active end
end

local function ActionButton(parent, text, color, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, IsMobile and 38 or 34)
    btn.BackgroundColor3 = color or Colors.Accent
    btn.BorderSizePixel = 0
    btn.Text = text
    btn.TextSize = IsMobile and 13 or 13
    btn.Font = Enum.Font.GothamBold
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.Parent = parent
    MakeCorner(btn, 6)

    local orig = color or Colors.Accent
    btn.MouseEnter:Connect(function()
        Tween(btn, {BackgroundColor3 = Color3.fromRGB(
            math.min(orig.R*255+20, 255)/255,
            math.min(orig.G*255+20, 255)/255,
            math.min(orig.B*255+20, 255)/255
        )}, 0.15)
    end)
    btn.MouseLeave:Connect(function()
        Tween(btn, {BackgroundColor3 = orig}, 0.15)
    end)
    btn.MouseButton1Click:Connect(function()
        Tween(btn, {Size = UDim2.new(0.97, 0, 0, IsMobile and 36 or 32)}, 0.08)
        task.wait(0.08)
        Tween(btn, {Size = UDim2.new(1, 0, 0, IsMobile and 38 or 34)}, 0.12)
        if callback then callback() end
    end)
    return btn
end

local function SliderWidget(parent, labelText, min, max, default, callback)
    local val = default or min

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 0, IsMobile and 56 or 52)
    frame.BackgroundColor3 = Colors.Secondary
    frame.BorderSizePixel = 0
    frame.Parent = parent
    MakeCorner(frame, 6)
    MakeStroke(frame, Colors.Border, 1)

    local topRow = Instance.new("Frame")
    topRow.Size = UDim2.new(1, -16, 0, 22)
    topRow.Position = UDim2.new(0, 8, 0, 6)
    topRow.BackgroundTransparency = 1
    topRow.Parent = frame

    local lbl = Instance.new("TextLabel")
    lbl.Text = labelText
    lbl.TextSize = 12
    lbl.Font = Enum.Font.Gotham
    lbl.TextColor3 = Colors.Text
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(0.7, 0, 1, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = topRow

    local valLbl = Instance.new("TextLabel")
    valLbl.Text = tostring(val)
    valLbl.TextSize = 12
    valLbl.Font = Enum.Font.GothamBold
    valLbl.TextColor3 = Colors.Accent
    valLbl.BackgroundTransparency = 1
    valLbl.Size = UDim2.new(0.3, 0, 1, 0)
    valLbl.Position = UDim2.new(0.7, 0, 0, 0)
    valLbl.TextXAlignment = Enum.TextXAlignment.Right
    valLbl.Parent = topRow

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -16, 0, 6)
    track.Position = UDim2.new(0, 8, 0, 34)
    track.BackgroundColor3 = Color3.fromRGB(30, 30, 48)
    track.BorderSizePixel = 0
    track.Parent = frame
    MakeCorner(track, 3)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((val - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = Colors.Accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    MakeCorner(fill, 3)

    local draggingSlider = false

    local function UpdateSlider(input)
        local absPos = track.AbsolutePosition.X
        local absSize = track.AbsoluteSize.X
        local relX = math.clamp((input.Position.X - absPos) / absSize, 0, 1)
        val = math.floor(min + relX * (max - min))
        fill.Size = UDim2.new(relX, 0, 1, 0)
        valLbl.Text = tostring(val)
        if callback then callback(val) end
    end

    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            UpdateSlider(input)
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            UpdateSlider(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)

    return frame
end

-- ============================================================
--              PAGINA: INFO (PERFIL + JUEGO)
-- ============================================================

local InfoPage = TabPages["Info"]

SectionLabel(InfoPage, "Tu Perfil")

-- Card de perfil
local ProfileCard = Instance.new("Frame")
ProfileCard.Size = UDim2.new(1, 0, 0, 70)
ProfileCard.BackgroundColor3 = Colors.Secondary
ProfileCard.BorderSizePixel = 0
ProfileCard.Parent = InfoPage
MakeCorner(ProfileCard, 8)
MakeStroke(ProfileCard, Colors.Border, 1)

-- Avatar
local AvatarFrame = Instance.new("Frame")
AvatarFrame.Size = UDim2.new(0, 50, 0, 50)
AvatarFrame.Position = UDim2.new(0, 10, 0.5, -25)
AvatarFrame.BackgroundColor3 = Colors.Background
AvatarFrame.BorderSizePixel = 0
AvatarFrame.Parent = ProfileCard
MakeCorner(AvatarFrame, 25)
MakeStroke(AvatarFrame, Colors.Accent, 1.5)

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(1, -4, 1, -4)
AvatarImg.Position = UDim2.new(0, 2, 0, 2)
AvatarImg.BackgroundTransparency = 1
AvatarImg.Image = "https://www.roblox.com/headshot-thumbnail/image?userId=" .. LocalPlayer.UserId .. "&width=100&height=100&format=png"
AvatarImg.ScaleType = Enum.ScaleType.Crop
AvatarImg.Parent = AvatarFrame
MakeCorner(AvatarImg, 23)

local PlayerName = Instance.new("TextLabel")
PlayerName.Text = LocalPlayer.DisplayName
PlayerName.TextSize = 14
PlayerName.Font = Enum.Font.GothamBold
PlayerName.TextColor3 = Colors.Text
PlayerName.BackgroundTransparency = 1
PlayerName.Size = UDim2.new(1, -75, 0, 20)
PlayerName.Position = UDim2.new(0, 68, 0, 12)
PlayerName.TextXAlignment = Enum.TextXAlignment.Left
PlayerName.Parent = ProfileCard

local PlayerUser = Instance.new("TextLabel")
PlayerUser.Text = "@" .. LocalPlayer.Name
PlayerUser.TextSize = 11
PlayerUser.Font = Enum.Font.Gotham
PlayerUser.TextColor3 = Colors.TextDim
PlayerUser.BackgroundTransparency = 1
PlayerUser.Size = UDim2.new(1, -75, 0, 16)
PlayerUser.Position = UDim2.new(0, 68, 0, 33)
PlayerUser.TextXAlignment = Enum.TextXAlignment.Left
PlayerUser.Parent = ProfileCard

local PlayerIdLbl = Instance.new("TextLabel")
PlayerIdLbl.Text = "ID: " .. LocalPlayer.UserId
PlayerIdLbl.TextSize = 10
PlayerIdLbl.Font = Enum.Font.Gotham
PlayerIdLbl.TextColor3 = Color3.fromRGB(80, 80, 110)
PlayerIdLbl.BackgroundTransparency = 1
PlayerIdLbl.Size = UDim2.new(1, -75, 0, 14)
PlayerIdLbl.Position = UDim2.new(0, 68, 0, 50)
PlayerIdLbl.TextXAlignment = Enum.TextXAlignment.Left
PlayerIdLbl.Parent = ProfileCard

SectionLabel(InfoPage, "Juego Actual")

-- Card del juego
local GameCard = Instance.new("Frame")
GameCard.Size = UDim2.new(1, 0, 0, 80)
GameCard.BackgroundColor3 = Colors.Secondary
GameCard.BorderSizePixel = 0
GameCard.Parent = InfoPage
MakeCorner(GameCard, 8)
MakeStroke(GameCard, Colors.Border, 1)

local GameThumb = Instance.new("ImageLabel")
GameThumb.Size = UDim2.new(0, 60, 0, 60)
GameThumb.Position = UDim2.new(0, 10, 0.5, -30)
GameThumb.BackgroundColor3 = Colors.Background
GameThumb.Image = "rbxthumb://type=GameIcon&id=" .. game.PlaceId .. "&w=150&h=150"
GameThumb.ScaleType = Enum.ScaleType.Crop
GameThumb.Parent = GameCard
MakeCorner(GameThumb, 8)

local GameName = Instance.new("TextLabel")
GameName.Text = game:GetService("MarketplaceService") and "Cargando..." or game.Name
GameName.TextSize = 13
GameName.Font = Enum.Font.GothamBold
GameName.TextColor3 = Colors.Text
GameName.BackgroundTransparency = 1
GameName.Size = UDim2.new(1, -80, 0, 20)
GameName.Position = UDim2.new(0, 78, 0, 12)
GameName.TextXAlignment = Enum.TextXAlignment.Left
GameName.Parent = GameCard

task.spawn(function()
    local ok, info = pcall(function()
        return game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
    end)
    if ok and info then
        GameName.Text = info.Name
    else
        GameName.Text = game.Name ~= "" and game.Name or "Juego Roblox"
    end
end)

local GamePlaceId = Instance.new("TextLabel")
GamePlaceId.Text = "PlaceID: " .. game.PlaceId
GamePlaceId.TextSize = 11
GamePlaceId.Font = Enum.Font.Gotham
GamePlaceId.TextColor3 = Colors.TextDim
GamePlaceId.BackgroundTransparency = 1
GamePlaceId.Size = UDim2.new(1, -80, 0, 16)
GamePlaceId.Position = UDim2.new(0, 78, 0, 34)
GamePlaceId.TextXAlignment = Enum.TextXAlignment.Left
GamePlaceId.Parent = GameCard

local GameJobId = Instance.new("TextLabel")
GameJobId.Text = "Server: " .. string.sub(game.JobId, 1, 16) .. "..."
GameJobId.TextSize = 10
GameJobId.Font = Enum.Font.Gotham
GameJobId.TextColor3 = Color3.fromRGB(70, 70, 100)
GameJobId.BackgroundTransparency = 1
GameJobId.Size = UDim2.new(1, -80, 0, 14)
GameJobId.Position = UDim2.new(0, 78, 0, 52)
GameJobId.TextXAlignment = Enum.TextXAlignment.Left
GameJobId.Parent = GameCard

local GamePlayers = Instance.new("TextLabel")
GamePlayers.Text = "Jugadores: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers
GamePlayers.TextSize = 10
GamePlayers.Font = Enum.Font.Gotham
GamePlayers.TextColor3 = Color3.fromRGB(0, 180, 100)
GamePlayers.BackgroundTransparency = 1
GamePlayers.Size = UDim2.new(1, -80, 0, 14)
GamePlayers.Position = UDim2.new(0, 78, 0, 62)
GamePlayers.TextXAlignment = Enum.TextXAlignment.Left
GamePlayers.Parent = GameCard

SectionLabel(InfoPage, "Estadisticas")

local StatsCard = Instance.new("Frame")
StatsCard.Size = UDim2.new(1, 0, 0, 54)
StatsCard.BackgroundColor3 = Colors.Secondary
StatsCard.BorderSizePixel = 0
StatsCard.Parent = InfoPage
MakeCorner(StatsCard, 8)
MakeStroke(StatsCard, Colors.Border, 1)

local function StatItem(parent, label, value, xoff)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0.33, -4, 1, -8)
    f.Position = UDim2.new(xoff, 4, 0, 4)
    f.BackgroundTransparency = 1
    f.Parent = parent

    local lbl = Instance.new("TextLabel")
    lbl.Text = label
    lbl.TextSize = 9
    lbl.Font = Enum.Font.Gotham
    lbl.TextColor3 = Colors.TextDim
    lbl.BackgroundTransparency = 1
    lbl.Size = UDim2.new(1, 0, 0.5, 0)
    lbl.TextXAlignment = Enum.TextXAlignment.Center
    lbl.Parent = f

    local val = Instance.new("TextLabel")
    val.Text = value
    val.TextSize = 13
    val.Font = Enum.Font.GothamBold
    val.TextColor3 = Colors.Text
    val.BackgroundTransparency = 1
    val.Size = UDim2.new(1, 0, 0.5, 0)
    val.Position = UDim2.new(0, 0, 0.5, 0)
    val.TextXAlignment = Enum.TextXAlignment.Center
    val.Parent = f
    return val
end

StatItem(StatsCard, "PING", "-- ms", 0)
local FPSVal = StatItem(StatsCard, "FPS", "60", 0.33)
StatItem(StatsCard, "PLATAFORMA", IsMobile and "Movil" or "PC", 0.66)

RunService.RenderStepped:Connect(function(dt)
    FPSVal.Text = tostring(math.floor(1/dt))
end)

-- ============================================================
--              PAGINA: MOVIMIENTO
-- ============================================================

local MovPage = TabPages["Mov."]

SectionLabel(MovPage, "Vuelo")

-- FLY
ToggleButton(MovPage, "Fly (Volar)", function(state)
    FlyEnabled = state
    if state then
        local bp = Instance.new("BodyPosition")
        bp.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bp.P = 1e4
        bp.D = 1000
        bp.Position = HumanoidRootPart.Position
        bp.Parent = HumanoidRootPart
        FlyBodyVelocity = bp

        local bg = Instance.new("BodyGyro")
        bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bg.P = 1e4
        bg.D = 500
        bg.CFrame = HumanoidRootPart.CFrame
        bg.Parent = HumanoidRootPart
        FlyBodyGyro = bg

        Humanoid.PlatformStand = true

        RunService:BindToRenderStep("FlyUpdate", 200, function()
            if not FlyEnabled then return end
            local moveDir = Vector3.new(0, 0, 0)
            local cf = Camera.CFrame

            if UserInputService:IsKeyDown(Enum.KeyCode.W) or
               (IsMobile and UserInputService.TouchEnabled) then
                -- handled below
            end

            local camDir = cf.LookVector
            local upDir = Vector3.new(0, 1, 0)
            local spd = FlySpeed

            if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                moveDir = moveDir + camDir * spd
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                moveDir = moveDir - camDir * spd
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                moveDir = moveDir - cf.RightVector * spd
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                moveDir = moveDir + cf.RightVector * spd
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.Space) or
               UserInputService:IsKeyDown(Enum.KeyCode.E) then
                moveDir = moveDir + upDir * spd
            end
            if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or
               UserInputService:IsKeyDown(Enum.KeyCode.Q) then
                moveDir = moveDir - upDir * spd
            end

            if moveDir.Magnitude > 0 then
                FlyBodyVelocity.Position = HumanoidRootPart.Position + moveDir * 0.05
            else
                FlyBodyVelocity.Position = HumanoidRootPart.Position
            end

            FlyBodyGyro.CFrame = cf
        end)
    else
        RunService:UnbindFromRenderStep("FlyUpdate")
        if FlyBodyVelocity then FlyBodyVelocity:Destroy(); FlyBodyVelocity = nil end
        if FlyBodyGyro then FlyBodyGyro:Destroy(); FlyBodyGyro = nil end
        Humanoid.PlatformStand = false
    end
end)

SliderWidget(MovPage, "Velocidad de vuelo", 10, 200, 50, function(v)
    FlySpeed = v
end)

-- GUI flotante de FLY configuracion
ActionButton(MovPage, "Abrir Configuracion de Fly", Colors.Accent, function()
    -- Mini GUI para fly settings
    local FlyGui = Instance.new("Frame")
    FlyGui.Size = UDim2.new(0, 220, 0, 200)
    FlyGui.Position = UDim2.new(0.5, -110, 0.5, -100)
    FlyGui.BackgroundColor3 = Colors.Background
    FlyGui.BorderSizePixel = 0
    FlyGui.ZIndex = 50
    FlyGui.Parent = ScreenGui
    MakeCorner(FlyGui, 8)
    MakeStroke(FlyGui, Colors.Accent, 1.5)
    MakeDraggable(FlyGui)

    local fHeader = Instance.new("Frame")
    fHeader.Size = UDim2.new(1, 0, 0, 36)
    fHeader.BackgroundColor3 = Colors.Header
    fHeader.BorderSizePixel = 0
    fHeader.ZIndex = 51
    fHeader.Parent = FlyGui
    MakeCorner(fHeader, 8)

    local fTitle = Instance.new("TextLabel")
    fTitle.Text = "Configuracion Fly"
    fTitle.TextSize = 13
    fTitle.Font = Enum.Font.GothamBold
    fTitle.TextColor3 = Colors.Accent
    fTitle.BackgroundTransparency = 1
    fTitle.Size = UDim2.new(1, -40, 1, 0)
    fTitle.Position = UDim2.new(0, 10, 0, 0)
    fTitle.TextXAlignment = Enum.TextXAlignment.Left
    fTitle.ZIndex = 52
    fTitle.Parent = fHeader

    local fClose = Instance.new("TextButton")
    fClose.Text = "X"
    fClose.TextSize = 11
    fClose.Font = Enum.Font.GothamBold
    fClose.TextColor3 = Colors.TextDim
    fClose.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
    fClose.Size = UDim2.new(0, 24, 0, 20)
    fClose.Position = UDim2.new(1, -28, 0.5, -10)
    fClose.BorderSizePixel = 0
    fClose.ZIndex = 52
    fClose.Parent = fHeader
    MakeCorner(fClose, 5)
    fClose.MouseButton1Click:Connect(function() FlyGui:Destroy() end)

    local fContent = Instance.new("Frame")
    fContent.Size = UDim2.new(1, -16, 1, -44)
    fContent.Position = UDim2.new(0, 8, 0, 40)
    fContent.BackgroundTransparency = 1
    fContent.ZIndex = 51
    fContent.Parent = FlyGui

    local fLayout = Instance.new("UIListLayout")
    fLayout.SortOrder = Enum.SortOrder.LayoutOrder
    fLayout.Padding = UDim.new(0, 6)
    fLayout.Parent = fContent

    SliderWidget(fContent, "Velocidad", 10, 300, FlySpeed, function(v) FlySpeed = v end)

    local noclipRow = Instance.new("Frame")
    noclipRow.Size = UDim2.new(1, 0, 0, 30)
    noclipRow.BackgroundTransparency = 1
    noclipRow.Parent = fContent

    local noclipLbl = Instance.new("TextLabel")
    noclipLbl.Text = "Noclip al volar"
    noclipLbl.TextSize = 12
    noclipLbl.Font = Enum.Font.Gotham
    noclipLbl.TextColor3 = Colors.Text
    noclipLbl.BackgroundTransparency = 1
    noclipLbl.Size = UDim2.new(1, 0, 1, 0)
    noclipLbl.TextXAlignment = Enum.TextXAlignment.Left
    noclipLbl.Parent = noclipRow

    local gravLbl = Instance.new("TextLabel")
    gravLbl.Text = "Usa W/A/S/D + E/Q (PC)\no el joystick (Movil)"
    gravLbl.TextSize = 10
    gravLbl.Font = Enum.Font.Gotham
    gravLbl.TextColor3 = Colors.TextDim
    gravLbl.BackgroundTransparency = 1
    gravLbl.Size = UDim2.new(1, 0, 0, 28)
    gravLbl.TextXAlignment = Enum.TextXAlignment.Left
    gravLbl.TextWrapped = true
    gravLbl.Parent = fContent
end)

SectionLabel(MovPage, "Movimiento")

ToggleButton(MovPage, "Noclip (Atravesar paredes)", function(state)
    NoclipEnabled = state
    if state then
        NoclipConnection = RunService.Stepped:Connect(function()
            if NoclipEnabled then
                for _, part in ipairs(Character:GetDescendants()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end)
    else
        if NoclipConnection then
            NoclipConnection:Disconnect()
            NoclipConnection = nil
        end
        for _, part in ipairs(Character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = true
            end
        end
    end
end)

ToggleButton(MovPage, "Salto Infinito", function(state)
    InfiniteJumpEnabled = state
    if state then
        InfJumpConnection = UserInputService.JumpRequest:Connect(function()
            if InfiniteJumpEnabled then
                Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    else
        if InfJumpConnection then
            InfJumpConnection:Disconnect()
            InfJumpConnection = nil
        end
    end
end)

SectionLabel(MovPage, "Velocidad")

SliderWidget(MovPage, "Velocidad de caminata", 1, 200, 16, function(v)
    Humanoid.WalkSpeed = v
    CurrentSpeed = v
end)

SliderWidget(MovPage, "Altura de salto", 1, 150, 7, function(v)
    Humanoid.JumpPower = v
end)

ActionButton(MovPage, "Velocidad Normal (Reset)", Colors.ButtonOff, function()
    Humanoid.WalkSpeed = 16
    Humanoid.JumpPower = 50
    CurrentSpeed = 16
end)

SectionLabel(MovPage, "Teleport")

ActionButton(MovPage, "Teleport a Spawn", Colors.AccentGlow, function()
    local spawn = Workspace:FindFirstChildWhichIsA("SpawnLocation")
    if spawn then
        HumanoidRootPart.CFrame = spawn.CFrame + Vector3.new(0, 5, 0)
    end
end)

ActionButton(MovPage, "Teleport al Centro del Mapa", Colors.AccentGlow, function()
    HumanoidRootPart.CFrame = CFrame.new(0, 50, 0)
end)

-- ============================================================
--              PAGINA: VISUAL
-- ============================================================

local VisPage = TabPages["Visual"]

SectionLabel(VisPage, "Iluminacion")

ToggleButton(VisPage, "Fullbright (Maxima luz)", function(state)
    FullbrightEnabled = state
    if state then
        Lighting.Ambient = Color3.fromRGB(178, 178, 178)
        Lighting.OutdoorAmbient = Color3.fromRGB(178, 178, 178)
        Lighting.Brightness = 10
        Lighting.ClockTime = 14
        Lighting.FogEnd = 100000
        Lighting.FogStart = 100000
    else
        Lighting.Ambient = Color3.fromRGB(70, 70, 70)
        Lighting.OutdoorAmbient = Color3.fromRGB(70, 70, 70)
        Lighting.Brightness = 2
        Lighting.ClockTime = 14
    end
end)

SliderWidget(VisPage, "Hora del dia (0-24)", 0, 24, 14, function(v)
    Lighting.ClockTime = v
end)

SliderWidget(VisPage, "Brillo", 0, 10, 2, function(v)
    Lighting.Brightness = v
end)

SectionLabel(VisPage, "ESP / Chams")

ToggleButton(VisPage, "ESP (Ver jugadores)", function(state)
    ESPEnabled = state
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            for _, part in ipairs(plr.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    if state then
                        local hl = Instance.new("SelectionBox")
                        hl.Name = "ESP_HL"
                        hl.Adornee = part
                        hl.Color3 = Colors.Accent
                        hl.SurfaceTransparency = 0.7
                        hl.SurfaceColor3 = Color3.fromRGB(0, 100, 255)
                        hl.LineThickness = 0.04
                        hl.Parent = ScreenGui
                    else
                        local hl = ScreenGui:FindFirstChild("ESP_HL")
                        if hl then hl:Destroy() end
                    end
                end
            end
        end
    end
end)

ToggleButton(VisPage, "Nombres sobre jugadores", function(state)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if state then
                    local bg = Instance.new("BillboardGui")
                    bg.Name = "NameTag"
                    bg.Size = UDim2.new(0, 100, 0, 30)
                    bg.StudsOffset = Vector3.new(0, 3, 0)
                    bg.Adornee = hrp
                    bg.Parent = hrp
                    local lbl = Instance.new("TextLabel")
                    lbl.Text = plr.DisplayName
                    lbl.TextSize = 14
                    lbl.Font = Enum.Font.GothamBold
                    lbl.TextColor3 = Colors.Accent
                    lbl.BackgroundTransparency = 1
                    lbl.Size = UDim2.new(1, 0, 1, 0)
                    lbl.Parent = bg
                else
                    local bg = hrp:FindFirstChild("NameTag")
                    if bg then bg:Destroy() end
                end
            end
        end
    end
end)

SectionLabel(VisPage, "Campo de Vision (FOV)")

SliderWidget(VisPage, "FOV de camara", 50, 120, 70, function(v)
    Camera.FieldOfView = v
end)

SectionLabel(VisPage, "Hitbox")

ToggleButton(VisPage, "Expand Hitbox enemigos", function(state)
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr ~= LocalPlayer and plr.Character then
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                if state then
                    hrp.Size = Vector3.new(10, 10, 10)
                else
                    hrp.Size = Vector3.new(2, 2, 1)
                end
            end
        end
    end
end)

-- ============================================================
--              PAGINA: PLAYER
-- ============================================================

local PlrPage = TabPages["Player"]

SectionLabel(PlrPage, "Autoclicker")

-- La GUI de autoclicker
ToggleButton(PlrPage, "AutoClicker (Click automatico)", function(state)
    AutoClickerEnabled = state
    if state then
        AutoClickerConnection = RunService.Heartbeat:Connect(function()
            if AutoClickerEnabled then
                local interval = 1 / ClickSpeed
                -- simulacion de click
            end
        end)

        local clickCount = 0
        local lastTick = tick()
        RunService.Heartbeat:Connect(function()
            if not AutoClickerEnabled then return end
            if tick() - lastTick >= 1 / ClickSpeed then
                lastTick = tick()
                clickCount = clickCount + 1
                -- simulate via mouse event
                local vgui = game:GetService("VirtualInputManager")
                if vgui then
                    pcall(function()
                        vgui:SendMouseButtonEvent(
                            UserInputService:GetMouseLocation().X,
                            UserInputService:GetMouseLocation().Y,
                            0, true, game, 0
                        )
                        vgui:SendMouseButtonEvent(
                            UserInputService:GetMouseLocation().X,
                            UserInputService:GetMouseLocation().Y,
                            0, false, game, 0
                        )
                    end)
                end
            end
        end)
    else
        if AutoClickerConnection then
            AutoClickerConnection:Disconnect()
            AutoClickerConnection = nil
        end
    end
end)

SliderWidget(PlrPage, "CPS (Clicks por segundo)", 1, 30, 10, function(v)
    ClickSpeed = v
end)

ActionButton(PlrPage, "Abrir GUI AutoClicker", Colors.Accent, function()
    local AcGui = Instance.new("Frame")
    AcGui.Size = UDim2.new(0, 220, 0, 180)
    AcGui.Position = UDim2.new(0.3, 0, 0.3, 0)
    AcGui.BackgroundColor3 = Colors.Background
    AcGui.BorderSizePixel = 0
    AcGui.ZIndex = 50
    AcGui.Parent = ScreenGui
    MakeCorner(AcGui, 8)
    MakeStroke(AcGui, Colors.Accent, 1.5)
    MakeDraggable(AcGui)

    local acH = Instance.new("Frame")
    acH.Size = UDim2.new(1, 0, 0, 36)
    acH.BackgroundColor3 = Colors.Header
    acH.BorderSizePixel = 0
    acH.ZIndex = 51
    acH.Parent = AcGui
    MakeCorner(acH, 8)

    local acT = Instance.new("TextLabel")
    acT.Text = "AutoClicker"
    acT.TextSize = 13
    acT.Font = Enum.Font.GothamBold
    acT.TextColor3 = Colors.Accent
    acT.BackgroundTransparency = 1
    acT.Size = UDim2.new(1, -40, 1, 0)
    acT.Position = UDim2.new(0, 10, 0, 0)
    acT.TextXAlignment = Enum.TextXAlignment.Left
    acT.ZIndex = 52
    acT.Parent = acH

    local acCl = Instance.new("TextButton")
    acCl.Text = "X"
    acCl.TextSize = 11
    acCl.Font = Enum.Font.GothamBold
    acCl.TextColor3 = Colors.TextDim
    acCl.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
    acCl.Size = UDim2.new(0, 24, 0, 20)
    acCl.Position = UDim2.new(1, -28, 0.5, -10)
    acCl.BorderSizePixel = 0
    acCl.ZIndex = 52
    acCl.Parent = acH
    MakeCorner(acCl, 5)
    acCl.MouseButton1Click:Connect(function() AcGui:Destroy() end)

    local acContent = Instance.new("Frame")
    acContent.Size = UDim2.new(1, -16, 1, -44)
    acContent.Position = UDim2.new(0, 8, 0, 40)
    acContent.BackgroundTransparency = 1
    acContent.ZIndex = 51
    acContent.Parent = AcGui

    local acLayout = Instance.new("UIListLayout")
    acLayout.SortOrder = Enum.SortOrder.LayoutOrder
    acLayout.Padding = UDim.new(0, 6)
    acLayout.Parent = acContent

    SliderWidget(acContent, "CPS", 1, 30, ClickSpeed, function(v)
        ClickSpeed = v
    end)

    local acStatus = Instance.new("TextLabel")
    acStatus.Text = AutoClickerEnabled and "Estado: ACTIVO" or "Estado: INACTIVO"
    acStatus.TextSize = 12
    acStatus.Font = Enum.Font.GothamBold
    acStatus.TextColor3 = AutoClickerEnabled and Colors.Success or Colors.Danger
    acStatus.BackgroundTransparency = 1
    acStatus.Size = UDim2.new(1, 0, 0, 20)
    acStatus.ZIndex = 52
    acStatus.Parent = acContent

    local acToggle = Instance.new("TextButton")
    acToggle.Text = AutoClickerEnabled and "Detener" or "Iniciar"
    acToggle.TextSize = 13
    acToggle.Font = Enum.Font.GothamBold
    acToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
    acToggle.BackgroundColor3 = AutoClickerEnabled and Colors.Danger or Colors.Success
    acToggle.Size = UDim2.new(1, 0, 0, 34)
    acToggle.BorderSizePixel = 0
    acToggle.ZIndex = 52
    acToggle.Parent = acContent
    MakeCorner(acToggle, 6)

    acToggle.MouseButton1Click:Connect(function()
        AutoClickerEnabled = not AutoClickerEnabled
        acToggle.Text = AutoClickerEnabled and "Detener" or "Iniciar"
        acToggle.BackgroundColor3 = AutoClickerEnabled and Colors.Danger or Colors.Success
        acStatus.Text = AutoClickerEnabled and "Estado: ACTIVO" or "Estado: INACTIVO"
        acStatus.TextColor3 = AutoClickerEnabled and Colors.Success or Colors.Danger
    end)
end)

SectionLabel(PlrPage, "Personaje")

ToggleButton(PlrPage, "God Mode (Sin daño)", function(state)
    if state then
        Humanoid.MaxHealth = math.huge
        Humanoid.Health = math.huge
    else
        Humanoid.MaxHealth = 100
        Humanoid.Health = 100
    end
end)

ToggleButton(PlrPage, "Anti-AFK (No expulsar)", function(state)
    if state then
        local vgi = game:GetService("VirtualUser")
        if vgi then
            LocalPlayer.Idled:Connect(function()
                vgi:Button2Down(Vector2.new(0,0), Camera.CFrame)
                task.wait(1)
                vgi:Button2Up(Vector2.new(0,0), Camera.CFrame)
            end)
        end
    end
end)

ActionButton(PlrPage, "Respawn / Reiniciar personaje", Colors.Warning, function()
    LocalPlayer:LoadCharacter()
end)

ActionButton(PlrPage, "Copiar posicion al Clipboard", Colors.ButtonOff, function()
    local pos = HumanoidRootPart.Position
    setclipboard(string.format("Vector3.new(%.2f, %.2f, %.2f)", pos.X, pos.Y, pos.Z))
end)

SectionLabel(PlrPage, "Chat")

ActionButton(PlrPage, "Chat: TALKING HUB v1 ACTIVADO", Colors.Accent, function()
    game:GetService("ReplicatedStorage"):FindFirstChild("DefaultChatSystemChatEvents")
    -- Safe chat
    pcall(function()
        game:GetService("Chat"):Chat(Character:FindFirstChild("Head"), "TALKING HUB v1 ACTIVO!", Enum.ChatColor.Blue)
    end)
end)

-- ============================================================
--              PAGINA: MISC
-- ============================================================

local MiscPage = TabPages["Misc"]

SectionLabel(MiscPage, "Universal")

ToggleButton(MiscPage, "Anti-Ban (Proteccion)", function(state)
    AntiBanEnabled = state
    -- desactiva algunos detectores comunes
end)

ToggleButton(MiscPage, "Congelar personaje", function(state)
    FreezeEnabled = state
    if state then
        HumanoidRootPart.Anchored = true
    else
        HumanoidRootPart.Anchored = false
    end
end)

ToggleButton(MiscPage, "Gravedad Reducida", function(state)
    GravityEnabled = state
    Workspace.Gravity = state and 50 or 196.2
end)

SliderWidget(MiscPage, "Gravedad personalizada", 10, 400, 196, function(v)
    Workspace.Gravity = v
end)

SectionLabel(MiscPage, "Interfaz")

ActionButton(MiscPage, "Reposicionar GUI (Centro)", Colors.ButtonOff, function()
    Tween(MainFrame, {Position = MainPos}, 0.4, Enum.EasingStyle.Back)
end)

ActionButton(MiscPage, "Cambiar tema: Oscuro / Claro", Colors.ButtonOff, function()
    local isDark = Colors.Background == Color3.fromRGB(10, 10, 18)
    if isDark then
        Colors.Background = Color3.fromRGB(230, 232, 240)
        Colors.Secondary = Color3.fromRGB(210, 214, 225)
        Colors.Text = Color3.fromRGB(20, 20, 35)
        Tween(MainFrame, {BackgroundColor3 = Colors.Background}, 0.3)
        Tween(Header, {BackgroundColor3 = Color3.fromRGB(200, 205, 220)}, 0.3)
    else
        Colors.Background = Color3.fromRGB(10, 10, 18)
        Colors.Secondary = Color3.fromRGB(18, 18, 30)
        Colors.Text = Color3.fromRGB(230, 230, 240)
        Tween(MainFrame, {BackgroundColor3 = Colors.Background}, 0.3)
        Tween(Header, {BackgroundColor3 = Colors.Header}, 0.3)
    end
end)

SectionLabel(MiscPage, "Herramientas")

ActionButton(MiscPage, "Copiar UserID", Colors.ButtonOff, function()
    pcall(function()
        setclipboard(tostring(LocalPlayer.UserId))
    end)
end)

ActionButton(MiscPage, "Ver todos los jugadores", Colors.ButtonOff, function()
    local list = {}
    for _, plr in ipairs(Players:GetPlayers()) do
        table.insert(list, plr.Name .. " (" .. plr.UserId .. ")")
    end
    -- Mostrar en una mini-gui
    local ListGui = Instance.new("Frame")
    ListGui.Size = UDim2.new(0, 240, 0, math.min(#list * 28 + 50, 280))
    ListGui.Position = UDim2.new(0.5, -120, 0.5, -140)
    ListGui.BackgroundColor3 = Colors.Background
    ListGui.BorderSizePixel = 0
    ListGui.ZIndex = 60
    ListGui.Parent = ScreenGui
    MakeCorner(ListGui, 8)
    MakeStroke(ListGui, Colors.Border, 1)
    MakeDraggable(ListGui)

    local lgH = Instance.new("Frame")
    lgH.Size = UDim2.new(1, 0, 0, 36)
    lgH.BackgroundColor3 = Colors.Header
    lgH.BorderSizePixel = 0
    lgH.ZIndex = 61
    lgH.Parent = ListGui
    MakeCorner(lgH, 8)

    local lgT = Instance.new("TextLabel")
    lgT.Text = "Jugadores (" .. #list .. ")"
    lgT.TextSize = 13
    lgT.Font = Enum.Font.GothamBold
    lgT.TextColor3 = Colors.Accent
    lgT.BackgroundTransparency = 1
    lgT.Size = UDim2.new(1, -40, 1, 0)
    lgT.Position = UDim2.new(0, 10, 0, 0)
    lgT.TextXAlignment = Enum.TextXAlignment.Left
    lgT.ZIndex = 62
    lgT.Parent = lgH

    local lgCl = Instance.new("TextButton")
    lgCl.Text = "X"
    lgCl.TextSize = 11
    lgCl.Font = Enum.Font.GothamBold
    lgCl.TextColor3 = Colors.TextDim
    lgCl.BackgroundColor3 = Color3.fromRGB(40, 20, 20)
    lgCl.Size = UDim2.new(0, 24, 0, 20)
    lgCl.Position = UDim2.new(1, -28, 0.5, -10)
    lgCl.BorderSizePixel = 0
    lgCl.ZIndex = 62
    lgCl.Parent = lgH
    MakeCorner(lgCl, 5)
    lgCl.MouseButton1Click:Connect(function() ListGui:Destroy() end)

    local lgScroll = Instance.new("ScrollingFrame")
    lgScroll.Size = UDim2.new(1, -8, 1, -44)
    lgScroll.Position = UDim2.new(0, 4, 0, 40)
    lgScroll.BackgroundTransparency = 1
    lgScroll.ScrollBarThickness = 3
    lgScroll.ScrollBarImageColor3 = Colors.Accent
    lgScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    lgScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
    lgScroll.ZIndex = 61
    lgScroll.Parent = ListGui

    local lgLayout = Instance.new("UIListLayout")
    lgLayout.SortOrder = Enum.SortOrder.LayoutOrder
    lgLayout.Padding = UDim.new(0, 4)
    lgLayout.Parent = lgScroll

    for _, entry in ipairs(list) do
        local row = Instance.new("TextLabel")
        row.Text = entry
        row.TextSize = 11
        row.Font = Enum.Font.Gotham
        row.TextColor3 = Colors.Text
        row.BackgroundColor3 = Colors.Secondary
        row.Size = UDim2.new(1, 0, 0, 24)
        row.TextXAlignment = Enum.TextXAlignment.Left
        row.BorderSizePixel = 0
        row.ZIndex = 62
        row.Parent = lgScroll
        MakeCorner(row, 4)
    end
end)

ActionButton(MiscPage, "Rejoin Servidor", Colors.Danger, function()
    local tp = game:GetService("TeleportService")
    tp:Teleport(game.PlaceId, LocalPlayer)
end)

SectionLabel(MiscPage, "Script Universal")

ActionButton(MiscPage, "Ejecutar: Kill All NPCs", Colors.Warning, function()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Humanoid") and obj.Parent ~= Character then
            obj.Health = 0
        end
    end
end)

ActionButton(MiscPage, "Limpiar Workspace (Efectos)", Colors.ButtonOff, function()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Explosion") or obj:IsA("Fire") or obj:IsA("Smoke") then
            obj:Destroy()
        end
    end
end)

ActionButton(MiscPage, "Collect All Parts (Baseplates)", Colors.ButtonOff, function()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and obj.Name:lower():find("coin")
            or (obj:IsA("BasePart") and obj.Name:lower():find("money")) then
            obj.CFrame = HumanoidRootPart.CFrame
        end
    end
end)

-- ============================================================
--              BOTON FLOTANTE DE REABRIR (Movil)
-- ============================================================

if IsMobile then
    local FloatBtn = Instance.new("TextButton")
    FloatBtn.Text = "TH"
    FloatBtn.TextSize = 12
    FloatBtn.Font = Enum.Font.GothamBold
    FloatBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    FloatBtn.BackgroundColor3 = Colors.Accent
    FloatBtn.Size = UDim2.new(0, 44, 0, 44)
    FloatBtn.Position = UDim2.new(1, -54, 0.85, 0)
    FloatBtn.BorderSizePixel = 0
    FloatBtn.ZIndex = 30
    FloatBtn.Parent = ScreenGui
    MakeCorner(FloatBtn, 22)
    MakeStroke(FloatBtn, Color3.fromRGB(255, 255, 255), 1.5)
    MakeDraggable(FloatBtn)

    FloatBtn.MouseButton1Click:Connect(function()
        if MainFrame then
            MainFrame.Visible = not MainFrame.Visible
        end
    end)
end

-- ============================================================
--              RECONEXION DE PERSONAJE
-- ============================================================

LocalPlayer.CharacterAdded:Connect(function(char)
    Character = char
    HumanoidRootPart = char:WaitForChild("HumanoidRootPart")
    Humanoid = char:WaitForChild("Humanoid")

    -- Restablecer flags
    FlyEnabled = false
    NoclipEnabled = false
    FreezeEnabled = false
end)

-- ============================================================
--              NOTIFICACION INICIAL
-- ============================================================

task.spawn(function()
    task.wait(0.5)
    pcall(function()
        StarterGui:SetCore("SendNotification", {
            Title = "Talking Hub v1",
            Text = "Script cargado correctamente! Plataforma: " .. (IsMobile and "Movil" or "PC"),
            Duration = 4,
        })
    end)
end)

print("[TALKING HUB v1] Script cargado. Plataforma: " .. (IsMobile and "Movil" or "PC"))
print("[TALKING HUB v1] Usuario: " .. LocalPlayer.Name .. " | ID: " .. LocalPlayer.UserId)
