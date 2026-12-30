--V49


local isfolder = isfolder or function() return false end
local makefolder = makefolder or function() end
local isfile = isfile or function() return false end
local readfile = readfile or function() return "" end
local writefile = writefile or function() end
local delfile = delfile or function() end
local listfiles = listfiles or function() return {} end
local getgenv = getgenv or function() return _G end

local HttpService = game:GetService("HttpService")
local connectionsRegistry = {}


if not isfolder("ZeroImpact") then
    makefolder("ZeroImpact")
end
if not isfolder("ZeroImpact/Config") then
    makefolder("ZeroImpact/Config")
end

local gameName   = tostring(game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId).Name)
gameName         = gameName:gsub("[^%w_ ]", "")
gameName         = gameName:gsub("%s+", "_")

local ConfigFile = "ZeroImpact/Config/ZeroImpact_" .. gameName .. ".json"
local FavoriteFile = "ZeroImpact/Config/ZeroImpact_" .. gameName .. "_Favorites.json"

local FavoritesData = {}
if isfile(FavoriteFile) then
    pcall(function()
        FavoritesData = HttpService:JSONDecode(readfile(FavoriteFile)) or {}
    end)
end

local function SaveFavorites()
    pcall(function()
        writefile(FavoriteFile, HttpService:JSONEncode(FavoritesData))
    end)
end

ConfigData       = {}
Elements         = {}
CURRENT_VERSION  = nil
local SearchableItems = {}
local AllSectionsList = {}
local CurrentTabName = ""
local FavoritedUpdateScroll = nil
local PlaceholderFrame = nil

function SaveConfig()
    if _G.ZeroImpactAutoSave == false then return end
    if writefile then
        ConfigData._version = CURRENT_VERSION
        writefile(ConfigFile, HttpService:JSONEncode(ConfigData))
    end
end

function LoadConfigFromFile()
    if _G.ZeroImpactAutoLoad == false then
        ConfigData = { _version = CURRENT_VERSION }
        return
    end
    if not CURRENT_VERSION then return end
    if isfile and isfile(ConfigFile) then
        local success, result = pcall(function()
            return HttpService:JSONDecode(readfile(ConfigFile))
        end)
        if success and type(result) == "table" then
            if result._version == CURRENT_VERSION then
                ConfigData = result
            else
                ConfigData = { _version = CURRENT_VERSION }
            end
        else
            ConfigData = { _version = CURRENT_VERSION }
        end
    else
        ConfigData = { _version = CURRENT_VERSION }
    end
end

-- [OPTIMIZATION: Asynchronous Config Loading to prevent freezing client]
function LoadConfigElements()
    task.defer(function()
        local count = 0
        for key, element in pairs(Elements) do
            if ConfigData[key] ~= nil and element.Set then
                element:Set(ConfigData[key], true)
                count = count + 1
                -- Yield every 15 elements to avoid blocking main frame rendering
                if count % 15 == 0 then
                    task.wait()
                end
            end
        end
    end)
end

local Icons = {
    player    = "rbxassetid://12120698352",
    web       = "rbxassetid://137601480983962",
    bag       = "rbxassetid://8601111810",
    shop      = "rbxassetid://4985385964",
    cart      = "rbxassetid://128874923961846",
    plug      = "rbxassetid://137601480983962",
    settings  = "rbxassetid://70386228443175",
    loop      = "rbxassetid://122032243989747",
    gps       = "rbxassetid://17824309485",
    compas    = "rbxassetid://125300760963399",
    gamepad   = "rbxassetid://84173963561612",
    boss      = "rbxassetid://13132186360",
    scroll    = "rbxassetid://114127804740858",
    menu      = "rbxassetid://6340513838",
    crosshair = "rbxassetid://12614416478",
    user      = "rbxassetid://108483430622128",
    stat      = "rbxassetid://12094445329",
    eyes      = "rbxassetid://14321059114",
    sword     = "rbxassetid://82472368671405",
    discord   = "rbxassetid://94434236999817",
    star      = "rbxassetid://107005941750079",
    skeleton  = "rbxassetid://17313330026",
    payment   = "rbxassetid://18747025078",
    scan      = "rbxassetid://109869955247116",
    alert     = "rbxassetid://73186275216515",
    question  = "rbxassetid://17510196486",
    idea      = "rbxassetid://16833255748",
    strom     = "rbxassetid://13321880293",
    water     = "rbxassetid://100076212630732",
    dcs       = "rbxassetid://15310731934",
    start     = "rbxassetid://108886429866687",
    next      = "rbxassetid://12662718374",
    rod       = "rbxassetid://103247953194129",
    fish      = "rbxassetid://97167558235554",
    enviicon  = "rbxassetid://101669656973003",
    leaf      = "rbxassetid://10723425539",
    video     = "rbxassetid://10723373884",
    flower    = "rbxassetid://10747830374",

}

local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = game:GetService("Players").LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")
-- [OPTIMIZATION: Viewport Caching & Dynamic Update]
local currentCamera = workspace.CurrentCamera or workspace:WaitForChild("Camera")
local viewport = currentCamera and currentCamera.ViewportSize or Vector2.new(1920, 1080)
if currentCamera then
    table.insert(connectionsRegistry, currentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        viewport = currentCamera.ViewportSize
    end))
end

local function isMobileDevice()
    return UserInputService.TouchEnabled
        and not UserInputService.KeyboardEnabled
        and not UserInputService.MouseEnabled
end

local isMobile = isMobileDevice()

local function generateHash(length)
    local chars = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
    local result = ""
    math.randomseed(tick() * 1000 + math.random(1, 99999))
    for i = 1, length or 12 do
        local randIndex = math.random(1, #chars)
        result = result .. string.sub(chars, randIndex, randIndex)
    end
    return result
end

if getgenv().ZeroImpactWindowHash and RobloxGui:FindFirstChild(getgenv().ZeroImpactWindowHash) then
    RobloxGui[getgenv().ZeroImpactWindowHash]:Destroy()
end
if getgenv().ZeroImpactToggleHash and RobloxGui:FindFirstChild(getgenv().ZeroImpactToggleHash) then
    RobloxGui[getgenv().ZeroImpactToggleHash]:Destroy()
end
if getgenv().ZeroImpactNotifyHash and RobloxGui:FindFirstChild(getgenv().ZeroImpactNotifyHash) then
    RobloxGui[getgenv().ZeroImpactNotifyHash]:Destroy()
end

getgenv().ZeroImpactWindowHash = generateHash(12)
getgenv().ZeroImpactToggleHash = generateHash(12)
getgenv().ZeroImpactNotifyHash = generateHash(12)

local windowName = getgenv().ZeroImpactWindowHash
local toggleName = getgenv().ZeroImpactToggleHash
local notifyName = getgenv().ZeroImpactNotifyHash


local function safeSize(pxWidth, pxHeight)
    local scaleX = pxWidth / viewport.X
    local scaleY = pxHeight / viewport.Y

    if isMobile then
        if scaleX > 0.5 then scaleX = 0.5 end
        if scaleY > 0.3 then scaleY = 0.3 end
    end

    return UDim2.new(scaleX, 0, scaleY, 0)
end

local function MakeDraggable(topbarobject, object, GuiConfig)
    local function CustomPos(topbarobject, object)
        local Dragging, DragInput, DragStart, StartPosition

        local function UpdatePos(input)
            local Delta = input.Position - DragStart
            local pos = UDim2.new(
                StartPosition.X.Scale,
                StartPosition.X.Offset + Delta.X,
                StartPosition.Y.Scale,
                StartPosition.Y.Offset + Delta.Y
            )
            local Tween = TweenService:Create(object, TweenInfo.new(0.2), { Position = pos })
            Tween:Play()
        end

        table.insert(connectionsRegistry, topbarobject.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = true
                DragStart = input.Position
                StartPosition = object.Position
                table.insert(connectionsRegistry, input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        Dragging = false
                    end
                end))
            end
        end))

        table.insert(connectionsRegistry, topbarobject.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                DragInput = input
            end
        end))

        table.insert(connectionsRegistry, UserInputService.InputChanged:Connect(function(input)
            if input == DragInput and Dragging then
                UpdatePos(input)
            end
        end))
    end

    local function CustomSize(object, GuiConfig)
        local Dragging, DragInput, DragStart, StartSize

        local minSizeX, minSizeY = 660, 420
        local defSizeX, defSizeY = 660, 420

        local targetSizeX = defSizeX
        local targetSizeY = defSizeY
        if GuiConfig.Size then
            targetSizeX = GuiConfig.Size.X.Offset
            targetSizeY = GuiConfig.Size.Y.Offset
        end
        targetSizeX = math.max(targetSizeX, minSizeX)
        targetSizeY = math.max(targetSizeY, minSizeY)
        if viewport and viewport.X > 0 and viewport.Y > 0 then
            targetSizeX = math.min(targetSizeX, math.max(viewport.X - 24, 320))
            targetSizeY = math.min(targetSizeY, math.max(viewport.Y - 24, 240))
        end
        object.Size = UDim2.new(0, targetSizeX, 0, targetSizeY)

        local changesizeobject = Instance.new("Frame")
        changesizeobject.AnchorPoint = Vector2.new(1, 1)
        changesizeobject.BackgroundTransparency = 1
        changesizeobject.Size = UDim2.new(0, 40, 0, 40)
        changesizeobject.Position = UDim2.new(1, 20, 1, 20)
        changesizeobject.Name = "changesizeobject"
        changesizeobject.Parent = object

        local function UpdateSize(input)
            local Delta = input.Position - DragStart
            local newWidth = StartSize.X.Offset + Delta.X
            local newHeight = StartSize.Y.Offset + Delta.Y

            newWidth = math.max(newWidth, minSizeX)
            newHeight = math.max(newHeight, minSizeY)

            local Tween = TweenService:Create(object, TweenInfo.new(0.2), { Size = UDim2.new(0, newWidth, 0, newHeight) })
            Tween:Play()
        end

        table.insert(connectionsRegistry, changesizeobject.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = true
                DragStart = input.Position
                StartSize = object.Size
                table.insert(connectionsRegistry, input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        Dragging = false
                    end
                end))
            end
        end))

        table.insert(connectionsRegistry, changesizeobject.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                DragInput = input
            end
        end))

        table.insert(connectionsRegistry, UserInputService.InputChanged:Connect(function(input)
            if input == DragInput and Dragging then
                UpdateSize(input)
            end
        end))
    end

    CustomSize(object, GuiConfig)
    CustomPos(topbarobject, object)
end

function CircleClick(Button, X, Y)
    spawn(function()
        Button.ClipsDescendants = true
        local Circle = Instance.new("ImageLabel")
        Circle.Image = "rbxassetid://266543268"
        Circle.ImageColor3 = Color3.fromRGB(80, 80, 80)
        Circle.ImageTransparency = 0.8999999761581421
        Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Circle.BackgroundTransparency = 1
        Circle.ZIndex = 10
        Circle.Name = "Circle"
        Circle.Parent = Button

        local NewX = X - Circle.AbsolutePosition.X
        local NewY = Y - Circle.AbsolutePosition.Y
        Circle.Position = UDim2.new(0, NewX, 0, NewY)
        local Size = 0
        if Button.AbsoluteSize.X > Button.AbsoluteSize.Y then
            Size = Button.AbsoluteSize.X * 1.5
        elseif Button.AbsoluteSize.X < Button.AbsoluteSize.Y then
            Size = Button.AbsoluteSize.Y * 1.5
        elseif Button.AbsoluteSize.X == Button.AbsoluteSize.Y then
            Size = Button.AbsoluteSize.X * 1.5
        end

        local Time = 0.5
        Circle:TweenSizeAndPosition(UDim2.new(0, Size, 0, Size), UDim2.new(0.5, -Size / 2, 0.5, -Size / 2), "Out", "Quad",
            Time, false, nil)
        for i = 1, 10 do
            Circle.ImageTransparency = Circle.ImageTransparency + 0.01
            wait(Time / 10)
        end
        Circle:Destroy()
    end)
end

local ZeroImpact = {}

function ZeroImpact:SaveConfig()
    local old_state = _G.ZeroImpactAutoSave
    _G.ZeroImpactAutoSave = true
    SaveConfig()
    _G.ZeroImpactAutoSave = old_state
end

function ZeroImpact:LoadConfig(newPath)
    if newPath then
        ConfigFile = newPath
    end
    LoadConfigFromFile()
    LoadConfigElements()
end

function ZeroImpact:MakeNotify(NotifyConfig)
    local NotifyConfig = NotifyConfig or {}
    NotifyConfig.Title = NotifyConfig.Title or "ZeroImpact"
    NotifyConfig.Description = NotifyConfig.Description or "Notification"
    NotifyConfig.Content = NotifyConfig.Content or "Content"
    NotifyConfig.Icon = NotifyConfig.Icon or "96531489912535"
    NotifyConfig.Color = NotifyConfig.Color or Color3.fromRGB(0, 180, 255)
    NotifyConfig.Time = NotifyConfig.Time or 0.5
    NotifyConfig.Delay = NotifyConfig.Delay or 5
    local NotifyFunction = {}
    spawn(function()
        if not RobloxGui:FindFirstChild(notifyName) then
            local NotifyGui = Instance.new("ScreenGui");
            NotifyGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
            NotifyGui.Name = notifyName
            NotifyGui.Parent = RobloxGui
        end
        local ActualNotifyGui = RobloxGui[notifyName]
        if not ActualNotifyGui:FindFirstChild("NotifyLayout") then
            local NotifyLayout = Instance.new("Frame");
            NotifyLayout.AnchorPoint = Vector2.new(1, 1)
            NotifyLayout.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            NotifyLayout.BackgroundTransparency = 0.9990000128746033
            NotifyLayout.BorderColor3 = Color3.fromRGB(0, 0, 0)
            NotifyLayout.BorderSizePixel = 0
            NotifyLayout.Position = UDim2.new(1, -30, 1, -30)
            NotifyLayout.Size = UDim2.new(0, 320, 1, 0)
            NotifyLayout.Name = "NotifyLayout"
            NotifyLayout.Parent = ActualNotifyGui
            local Count = 0
            ActualNotifyGui.NotifyLayout.ChildRemoved:Connect(function()
                Count = 0
                for i, v in ActualNotifyGui.NotifyLayout:GetChildren() do
                    TweenService:Create(
                        v,
                        TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                        { Position = UDim2.new(0, 0, 1, -((v.Size.Y.Offset + 12) * Count)) }
                    ):Play()
                    Count = Count + 1
                end
            end)
        end
        local NotifyPosHeigh = 0
        for i, v in ActualNotifyGui.NotifyLayout:GetChildren() do
            NotifyPosHeigh = -(v.Position.Y.Offset) + v.Size.Y.Offset + 12
        end
        local NotifyFrame = Instance.new("Frame");
        local NotifyFrameReal = Instance.new("Frame");
        local UICorner = Instance.new("UICorner");
        local DropShadowHolder = Instance.new("Frame");
        local DropShadow = Instance.new("ImageLabel");
        local Top = Instance.new("Frame");
        local TextLabel = Instance.new("TextLabel");
        local UICorner1 = Instance.new("UICorner");
        local TextLabel1 = Instance.new("TextLabel");
        local Close = Instance.new("TextButton");
        local ImageLabel = Instance.new("ImageLabel");
        local TextLabel2 = Instance.new("TextLabel");

        NotifyFrame.BackgroundColor3 = Color3.fromRGB(15, 22, 33)
        NotifyFrame.BorderColor3 = Color3.fromRGB(15, 22, 33)
        NotifyFrame.BorderSizePixel = 0
        NotifyFrame.Size = UDim2.new(1, 0, 0, 150)
        NotifyFrame.Name = "NotifyFrame"
        NotifyFrame.BackgroundTransparency = 1
        NotifyFrame.Parent = ActualNotifyGui.NotifyLayout
        NotifyFrame.AnchorPoint = Vector2.new(0, 1)
        NotifyFrame.Position = UDim2.new(0, 0, 1, -(NotifyPosHeigh))

        NotifyFrameReal.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        NotifyFrameReal.BorderColor3 = Color3.fromRGB(0, 0, 0)
        NotifyFrameReal.BorderSizePixel = 0
        NotifyFrameReal.Position = UDim2.new(0, 400, 0, 0)
        NotifyFrameReal.Size = UDim2.new(1, 0, 1, 0)
        NotifyFrameReal.Name = "NotifyFrameReal"
        NotifyFrameReal.Parent = NotifyFrame

        UICorner.Parent = NotifyFrameReal
        UICorner.CornerRadius = UDim.new(0, 8)

        DropShadowHolder.BackgroundTransparency = 1
        DropShadowHolder.BorderSizePixel = 0
        DropShadowHolder.Size = UDim2.new(1, 0, 1, 0)
        DropShadowHolder.ZIndex = 0
        DropShadowHolder.Name = "DropShadowHolder"
        DropShadowHolder.Parent = NotifyFrameReal

        local NotifIcon = Instance.new("ImageLabel")
        local resolvedIcon = Icons[NotifyConfig.Icon] or NotifyConfig.Icon
        if resolvedIcon ~= "" then
            if not tostring(resolvedIcon):find("://") then
                NotifIcon.Image = "rbxassetid://" .. resolvedIcon
            else
                NotifIcon.Image = resolvedIcon
            end
        end
        NotifIcon.BackgroundTransparency = 1
        NotifIcon.ImageTransparency = 0
        NotifIcon.BorderSizePixel = 0
        NotifIcon.Size = UDim2.new(0, 60, 0, 60)
        NotifIcon.Position = UDim2.new(0., 0, 0.05, 0)
        NotifIcon.ScaleType = Enum.ScaleType.Fit
        NotifIcon.Name = "NotifIcon"
        NotifIcon.ZIndex = 0
        NotifIcon.Parent = NotifyFrameReal

        Top.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        Top.BackgroundTransparency = 0.9990000128746033
        Top.BorderColor3 = Color3.fromRGB(0, 0, 0)
        Top.BorderSizePixel = 0
        Top.Position = UDim2.new(0, 55, 0, 0)
        Top.Size = UDim2.new(1, -55, 0, 36)
        Top.Name = "Top"
        Top.Parent = NotifyFrameReal

        TextLabel.Font = Enum.Font.GothamBold
        TextLabel.Text = NotifyConfig.Title
        TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
        TextLabel.TextSize = 14
        TextLabel.TextXAlignment = Enum.TextXAlignment.Left
        TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        TextLabel.BackgroundTransparency = 0.9990000128746033
        TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
        TextLabel.BorderSizePixel = 0
        TextLabel.Size = UDim2.new(1, 0, 1, 0)
        TextLabel.Parent = Top
        TextLabel.Position = UDim2.new(0, 10, 0, 0)

        UICorner1.Parent = Top
        UICorner1.CornerRadius = UDim.new(0, 5)

        TextLabel1.Font = Enum.Font.GothamBold
        TextLabel1.Text = NotifyConfig.Description
        TextLabel1.TextColor3 = NotifyConfig.Color
        TextLabel1.TextSize = 14
        TextLabel1.TextXAlignment = Enum.TextXAlignment.Left
        TextLabel1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        TextLabel1.BackgroundTransparency = 0.9990000128746033
        TextLabel1.BorderColor3 = Color3.fromRGB(0, 0, 0)
        TextLabel1.BorderSizePixel = 0
        TextLabel1.Size = UDim2.new(1, 0, 1, 0)
        TextLabel1.Position = UDim2.new(0, TextLabel.TextBounds.X + 15, 0, 0)
        TextLabel1.Parent = Top

        Close.Font = Enum.Font.SourceSans
        Close.Text = ""
        Close.TextColor3 = Color3.fromRGB(0, 0, 0)
        Close.TextSize = 14
        Close.AnchorPoint = Vector2.new(1, 0.5)
        Close.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Close.BackgroundTransparency = 0.9990000128746033
        Close.BorderColor3 = Color3.fromRGB(0, 0, 0)
        Close.BorderSizePixel = 0
        Close.Position = UDim2.new(1, -5, 0.5, 0)
        Close.Size = UDim2.new(0, 25, 0, 25)
        Close.Name = "Close"
        Close.Parent = Top

        ImageLabel.Image = "rbxassetid://9886659671"
        ImageLabel.AnchorPoint = Vector2.new(0.5, 0.5)
        ImageLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        ImageLabel.BackgroundTransparency = 0.9990000128746033
        ImageLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
        ImageLabel.BorderSizePixel = 0
        ImageLabel.Position = UDim2.new(0.49000001, 0, 0.5, 0)
        ImageLabel.Size = UDim2.new(1, -8, 1, -8)
        ImageLabel.Parent = Close

        TextLabel2.Font = Enum.Font.GothamBold
        TextLabel2.TextColor3 = Color3.fromRGB(255, 255, 255)
        TextLabel2.TextSize = 13
        TextLabel2.Text = NotifyConfig.Content
        TextLabel2.TextXAlignment = Enum.TextXAlignment.Left
        TextLabel2.TextYAlignment = Enum.TextYAlignment.Top
        TextLabel2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        TextLabel2.BackgroundTransparency = 0.9990000128746033
        TextLabel2.TextColor3 = Color3.fromRGB(150.0000062584877, 150.0000062584877, 150.0000062584877)
        TextLabel2.BorderColor3 = Color3.fromRGB(0, 0, 0)
        TextLabel2.BorderSizePixel = 0
        TextLabel2.Position = UDim2.new(0, 65, 0, 27)
        TextLabel2.Parent = NotifyFrameReal
        TextLabel2.Size = UDim2.new(1, -90, 0, 13)

        TextLabel2.Size = UDim2.new(1, -90, 0, 13 + (13 * (TextLabel2.TextBounds.X // TextLabel2.AbsoluteSize.X)))
        TextLabel2.TextWrapped = true

        if TextLabel2.AbsoluteSize.Y < 27 then
            NotifyFrame.Size = UDim2.new(1, 0, 0, 65)
        else
            NotifyFrame.Size = UDim2.new(1, 0, 0, TextLabel2.AbsoluteSize.Y + 40)
        end
        local waitbruh = false
        function NotifyFunction:Close()
            if waitbruh then
                return false
            end
            waitbruh = true
            TweenService:Create(
                NotifyFrameReal,
                TweenInfo.new(tonumber(NotifyConfig.Time), Enum.EasingStyle.Back, Enum.EasingDirection.InOut),
                { Position = UDim2.new(0, 400, 0, 0) }
            ):Play()
            task.wait(tonumber(NotifyConfig.Time) / 1.2)
            NotifyFrame:Destroy()
        end

        table.insert(connectionsRegistry, Close.Activated:Connect(function()
            NotifyFunction:Close()
        end))
        TweenService:Create(
            NotifyFrameReal,
            TweenInfo.new(tonumber(NotifyConfig.Time), Enum.EasingStyle.Back, Enum.EasingDirection.InOut),
            { Position = UDim2.new(0, 0, 0, 0) }
        ):Play()
        task.wait(tonumber(NotifyConfig.Delay))
        NotifyFunction:Close()
    end)
    return NotifyFunction
end

function notif(msg, delay, color, title, desc, icon)
    return ZeroImpact:MakeNotify({
        Title = title or "ZeroImpact",
        Description = desc or "Notification",
        Content = msg or "Content",
        Color = color or Color3.fromRGB(130, 220, 255),
        Delay = delay or 4,
        Icon = icon
    })
end

function ZeroImpact:Window(GuiConfig)
    local UpdateSize1
    GuiConfig              = GuiConfig or {}
    GuiConfig.Title        = GuiConfig.Title or "ZeroImpact"
    GuiConfig.Footer       = GuiConfig.Footer or "ZeroImpact >:D"
    GuiConfig.Color        = GuiConfig.Color or Color3.fromRGB(0, 180, 255)
    GuiConfig.Color2       = GuiConfig.Color2 or Color3.fromRGB(150, 150, 150)
    GuiConfig.Image        = GuiConfig.Image or "76536228337525"
    GuiConfig.LogoHUB      = GuiConfig.LogoHUB or ""
    GuiConfig.WindowIMG    = GuiConfig.WindowIMG or ""
    GuiConfig["Tab Width"] = GuiConfig["Tab Width"] or 120
    GuiConfig.Version      = GuiConfig.Version or 1

    if GuiConfig.ConfigPath then
        ConfigFile = GuiConfig.ConfigPath
        local fileName = ConfigFile:match("[^/\\]+$") or ""
        local path = ""
        for part in ConfigFile:gmatch("[^/\\]+") do
            if part ~= fileName then
                path = (path == "") and part or (path .. "/" .. part)
                if not isfolder(path) then
                    makefolder(path)
                end
            end
        end
    end
    CURRENT_VERSION        = GuiConfig.Version
    if _G.ZeroImpactAutoLoad ~= false then
        LoadConfigFromFile()
    else
        ConfigData = { _version = CURRENT_VERSION }
    end

    local GuiFunc = {}

    local ZeroImpactOnTop = Instance.new("ScreenGui");
    local DropShadowHolder = Instance.new("Frame");
    local DropShadow = Instance.new("ImageLabel");
    local Main = Instance.new("Frame");
    local UICorner = Instance.new("UICorner");
    local Top = Instance.new("Frame");
    local TextLabel = Instance.new("TextLabel");
    local UICorner1 = Instance.new("UICorner");
    local TextLabel1 = Instance.new("TextLabel");
    local Close = Instance.new("TextButton");
    local ImageLabel1 = Instance.new("ImageLabel");
    local Min = Instance.new("TextButton");
    local ImageLabel2 = Instance.new("ImageLabel");
    local FullScreen = Instance.new("TextButton")
    local ImageLabel3 = Instance.new("ImageLabel")
    local LayersTab = Instance.new("Frame");

    local UICorner2 = Instance.new("UICorner");
    local UICorner3 = Instance.new("UICorner")
    local DecideFrame = Instance.new("Frame");
    local Layers = Instance.new("Frame");
    local UICorner6 = Instance.new("UICorner");
    local NameTab = Instance.new("TextLabel");
    local LayersReal = Instance.new("Frame");
    local LayersFolder = Instance.new("Folder");
    local LayersPageLayout = Instance.new("UIPageLayout");

    ZeroImpactOnTop.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ZeroImpactOnTop.Name = windowName
    ZeroImpactOnTop.ResetOnSpawn = false
    ZeroImpactOnTop.Parent = RobloxGui

    DropShadowHolder.BackgroundTransparency = 1
	--DropShadowHolder.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    DropShadowHolder.BorderSizePixel = 0
    DropShadowHolder.AnchorPoint = Vector2.new(0.5, 0.5)
    DropShadowHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
    if isMobile then
        DropShadowHolder.Size = safeSize(470, 270)
    else
        DropShadowHolder.Size = safeSize(640, 400)
    end
    DropShadowHolder.ZIndex = 0
    DropShadowHolder.Name = "DropShadowHolder"
    DropShadowHolder.Parent = ZeroImpactOnTop

    local startVisible = true
    if GuiConfig.ShowUI == false then
        startVisible = false
    else
        for k, v in pairs(ConfigData) do
            local lowerKey = string.lower(k)
            if (lowerKey == "toggle_show ui" or lowerKey == "toggle_showui") and v == false then
                startVisible = false
                break
            end
        end
    end
    DropShadowHolder.Visible = startVisible

    DropShadowHolder.Position = UDim2.new(0, (ZeroImpactOnTop.AbsoluteSize.X // 2 - DropShadowHolder.Size.X.Offset // 2), 0,
        (ZeroImpactOnTop.AbsoluteSize.Y // 2 - DropShadowHolder.Size.Y.Offset // 2))
    DropShadow.Image = "rbxassetid://6015897843"
    DropShadow.ImageColor3 = Color3.fromRGB(0, 0, 0)
    DropShadow.ImageTransparency = 1
    DropShadow.ScaleType = Enum.ScaleType.Slice
    DropShadow.SliceCenter = Rect.new(49, 49, 450, 450)
    DropShadow.AnchorPoint = Vector2.new(0.5, 0.5)
    DropShadow.BackgroundTransparency = 1
    DropShadow.BorderSizePixel = 0
    DropShadow.Position = UDim2.new(0.5, 0, 0.5, 0)
    DropShadow.Size = UDim2.new(1, 47, 1, 47)
    DropShadow.ZIndex = 0
    DropShadow.Name = "DropShadow"
    DropShadow.Parent = DropShadowHolder

    if GuiConfig.Theme then
        Main:Destroy()
        Main = Instance.new("ImageLabel")
        Main.Image = "rbxassetid://" .. GuiConfig.Theme
        Main.ScaleType = Enum.ScaleType.Crop
        Main.BackgroundTransparency = 1
        Main.ImageTransparency = GuiConfig.ThemeTransparency or 0.15
    else
        Main.BackgroundColor3 = Color3.fromRGB(15, 22, 33) -- Latar Warna Window
        Main.BackgroundTransparency = 0.06
    end

    local MainStroke = Instance.new("UIStroke")
    MainStroke.Color = Color3.fromRGB(38, 54, 76)
    MainStroke.Thickness = 1
    MainStroke.Transparency = 0.15
    MainStroke.Parent = Main

    Main.AnchorPoint = Vector2.new(0.5, 0.5)
    Main.BorderColor3 = Color3.fromRGB(0, 0, 0)
    Main.BorderSizePixel = 0
    Main.Position = UDim2.new(0.5, 0, 0.5, 0)
    Main.Size = UDim2.new(1, -47, 1, -47)
    Main.Name = "Main"
    Main.Parent = DropShadow

    UICorner3.Parent = Main
    UICorner3.CornerRadius = UDim.new(0, 10)

    Top.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Top.BackgroundTransparency = 0.9990000128746033
    Top.BorderColor3 = Color3.fromRGB(0, 0, 0)
    Top.BorderSizePixel = 0
    Top.Size = UDim2.new(1, 0, 0, 38)
    Top.Name = "Top"
    Top.Parent = Main

    TextLabel.Font = Enum.Font.GothamBold
    TextLabel.Text = GuiConfig.Title
    TextLabel.TextColor3 = GuiConfig.Color
    TextLabel.TextSize = 14
    TextLabel.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel.BackgroundTransparency = 0.9990000128746033
    TextLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TextLabel.BorderSizePixel = 0
    TextLabel.Size = UDim2.new(1, -100, 1, 0)
    TextLabel.Position = UDim2.new(0, 38, 0, 0)
    TextLabel.Parent = Top

    local LogoImg = Instance.new("ImageLabel")
	LogoImg.Image = "rbxassetid://76536228337525"
	LogoImg.BackgroundTransparency = 1
	LogoImg.BorderSizePixel = 0
	LogoImg.Size = UDim2.new(0, 22, 0, 22)
	LogoImg.Position = UDim2.new(0, 8, 0.5, -11)
	LogoImg.ScaleType = Enum.ScaleType.Fit
	LogoImg.Name = "LogoImg"
	LogoImg.Parent = Top

    UICorner1.Parent = Top

    TextLabel1.Font = Enum.Font.GothamBold
    TextLabel1.Text = "| " .. GuiConfig.Footer
    TextLabel1.TextColor3 = GuiConfig.Color2
    TextLabel1.TextSize = 14
    TextLabel1.TextXAlignment = Enum.TextXAlignment.Left
    TextLabel1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    TextLabel1.BackgroundTransparency = 0.9990000128746033
    TextLabel1.BorderColor3 = Color3.fromRGB(0, 0, 0)
    TextLabel1.BorderSizePixel = 0
    TextLabel1.Size = UDim2.new(1, -150, 1, 0)
    TextLabel1.Position = UDim2.new(0, 120, 0, 0)
    TextLabel1.Parent = Top

    local function updateTitlePositions()
        local boundsX = TextLabel.TextBounds.X
        if boundsX > 0 then
            TextLabel1.Position = UDim2.new(0, boundsX + 46, 0, 0)
            TextLabel1.Size = UDim2.new(1, -(boundsX + 110), 1, 0)
        end
    end
    TextLabel:GetPropertyChangedSignal("TextBounds"):Connect(updateTitlePositions)
    updateTitlePositions()

    Close.Font = Enum.Font.SourceSans
    Close.Text = ""
    Close.TextColor3 = Color3.fromRGB(0, 0, 0)
    Close.TextSize = 14
    Close.AnchorPoint = Vector2.new(1, 0.5)
    Close.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Close.BackgroundTransparency = 0.9990000128746033
    Close.BorderColor3 = Color3.fromRGB(0, 0, 0)
    Close.BorderSizePixel = 0
    Close.Position = UDim2.new(1, -8, 0.5, 0)
    Close.Size = UDim2.new(0, 25, 0, 25)
    Close.Name = "Close"
    Close.Parent = Top

    ImageLabel1.Image = "rbxassetid://9886659671"
    ImageLabel1.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageLabel1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ImageLabel1.BackgroundTransparency = 0.9990000128746033
    ImageLabel1.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ImageLabel1.BorderSizePixel = 0
    ImageLabel1.Position = UDim2.new(0.49, 0, 0.5, 0)
    ImageLabel1.Size = UDim2.new(1, -8, 1, -8)
    ImageLabel1.Parent = Close

    Min.Font = Enum.Font.SourceSans
    Min.Text = ""
    Min.TextColor3 = Color3.fromRGB(0, 0, 0)
    Min.TextSize = 14
    Min.AnchorPoint = Vector2.new(1, 0.5)
    Min.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Min.BackgroundTransparency = 0.9990000128746033
    Min.BorderColor3 = Color3.fromRGB(0, 0, 0)
    Min.BorderSizePixel = 0
    Min.Position = UDim2.new(1, -68, 0.5, 0) --(1, -38, 0.5, 0)
    Min.Size = UDim2.new(0, 25, 0, 25)
    Min.Name = "Min"
    Min.Parent = Top

    ImageLabel2.Image = "rbxassetid://9886659276"
    ImageLabel2.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageLabel2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ImageLabel2.BackgroundTransparency = 0.9990000128746033
    ImageLabel2.ImageTransparency = 0.2
    ImageLabel2.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ImageLabel2.BorderSizePixel = 0
    ImageLabel2.Position = UDim2.new(0.5, 0, 0.5, 0)
    ImageLabel2.Size = UDim2.new(1, -9, 1, -9)
    ImageLabel2.Parent = Min

    FullScreen.Font = Enum.Font.SourceSans
    FullScreen.Text = ""
    FullScreen.TextColor3 = Color3.fromRGB(0, 0, 0)
    FullScreen.TextSize = 14
    FullScreen.AnchorPoint = Vector2.new(1, 0.5)
    FullScreen.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    FullScreen.BackgroundTransparency = 0.9990000128746033
    FullScreen.BorderColor3 = Color3.fromRGB(0, 0, 0)
    FullScreen.BorderSizePixel = 0
    FullScreen.Position = UDim2.new(1, -38, 0.5, 0) --(1, -68, 0.5, 0)
    FullScreen.Size = UDim2.new(0, 25, 0, 25)
    FullScreen.Name = "FullScreen"
    FullScreen.Parent = Top

    ImageLabel3.Image = "rbxassetid://113480421738477" -- ganti dengan icon fullscreen sesuai assetid kamu
    ImageLabel3.AnchorPoint = Vector2.new(0.5, 0.5)
    ImageLabel3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ImageLabel3.BackgroundTransparency = 0.9990000128746033
    ImageLabel3.ImageTransparency = 0.2
    ImageLabel3.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ImageLabel3.BorderSizePixel = 0
    ImageLabel3.Position = UDim2.new(0.5, 0, 0.5, 0)
    ImageLabel3.Size = UDim2.new(1, -9, 1, -9)
    ImageLabel3.Parent = FullScreen

    LayersTab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    LayersTab.BackgroundTransparency = 1
    LayersTab.BorderColor3 = Color3.fromRGB(0, 0, 0)
    LayersTab.BorderSizePixel = 0
    LayersTab.Position = UDim2.new(0, 9, 0, 50)
    LayersTab.Size = UDim2.new(0, GuiConfig["Tab Width"], 1, -59)
    LayersTab.Name = "LayersTab"
    LayersTab.Parent = Main

    local SearchFrame = Instance.new("Frame")
    SearchFrame.Name = "SearchFrame"
    SearchFrame.Parent = LayersTab
    SearchFrame.Position = UDim2.new(0, 0, 0, 0)
    SearchFrame.Size = UDim2.new(1, 0, 0, 28)
    SearchFrame.BackgroundColor3 = Color3.fromRGB(19, 28, 42)
    SearchFrame.BackgroundTransparency = 0.15
    SearchFrame.BorderSizePixel = 0

    local SearchCorner = Instance.new("UICorner")
    SearchCorner.CornerRadius = UDim.new(0, 6)
    SearchCorner.Parent = SearchFrame

    local SearchStroke = Instance.new("UIStroke")
    SearchStroke.Color = Color3.fromRGB(45, 64, 88)
    SearchStroke.Transparency = 0.2
    SearchStroke.Thickness = 1
    SearchStroke.Parent = SearchFrame

    local SearchInput = Instance.new("TextBox")
    SearchInput.Name = "SearchInput"
    SearchInput.Parent = SearchFrame
    SearchInput.Size = UDim2.new(1, -20, 1, 0)
    SearchInput.Position = UDim2.new(0, 10, 0, 0)
    SearchInput.BackgroundTransparency = 1
    SearchInput.BorderSizePixel = 0
    SearchInput.Text = ""
    SearchInput.PlaceholderText = "Search..."
    SearchInput.PlaceholderColor3 = Color3.fromRGB(120, 140, 160)
    SearchInput.TextColor3 = Color3.fromRGB(255, 255, 255)
    SearchInput.Font = Enum.Font.Gotham
    SearchInput.TextSize = 11
    SearchInput.TextXAlignment = Enum.TextXAlignment.Left

    SearchInput.Focused:Connect(function()
        TweenService:Create(SearchStroke, TweenInfo.new(0.2), { Color = GuiConfig.Color, Transparency = 0.3 }):Play()
    end)
    SearchInput.FocusLost:Connect(function()
        TweenService:Create(SearchStroke, TweenInfo.new(0.2), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.85 }):Play()
    end)

    local searchDebounceThread = nil
    table.insert(connectionsRegistry, SearchInput:GetPropertyChangedSignal("Text"):Connect(function()
        if searchDebounceThread then
            task.cancel(searchDebounceThread)
        end
        searchDebounceThread = task.delay(0.3, function()
            searchDebounceThread = nil
            local query = SearchInput.Text:lower():gsub("%s+", "")
            
            if query == "" then
                for _, tabData in ipairs(SearchableItems) do
                    tabData.TabFrame.Visible = true
                    for _, sectionData in ipairs(tabData.Sections) do
                        sectionData.SectionFrame.Visible = true
                        sectionData.ForceOpen = false
                        for _, itemData in ipairs(sectionData.Items) do
                            itemData.Frame.Visible = true
                        end
                        sectionData.UpdateSize(true)
                    end
                    tabData.UpdateScroll()
                end
                UpdateSize1()
                return
            end
            
            for _, tabData in ipairs(SearchableItems) do
                local cleanTabName = tabData.TabName:lower():gsub("%s+", "")
                local tabMatches = cleanTabName:find(query) ~= nil
                local anySectionMatches = false
                
                for _, sectionData in ipairs(tabData.Sections) do
                    local cleanSectionTitle = sectionData.SectionTitle:lower():gsub("%s+", "")
                    local sectionMatches = cleanSectionTitle:find(query) ~= nil
                    local anyItemMatches = false
                    
                    for _, itemData in ipairs(sectionData.Items) do
                        local cleanItemTitle = itemData.Title:lower():gsub("%s+", "")
                        local itemMatches = cleanItemTitle:find(query) ~= nil
                        
                        if itemMatches or sectionMatches or tabMatches then
                            itemData.Frame.Visible = true
                            anyItemMatches = true
                        else
                            itemData.Frame.Visible = false
                        end
                    end
                    
                    if anyItemMatches or sectionMatches or tabMatches then
                        sectionData.SectionFrame.Visible = true
                        anySectionMatches = true
                        if anyItemMatches then
                            sectionData.ForceOpen = true
                        else
                            sectionData.ForceOpen = false
                        end
                    else
                        sectionData.SectionFrame.Visible = false
                        sectionData.ForceOpen = false
                    end
                    sectionData.UpdateSize(true)
                end
                
                if tabMatches or anySectionMatches then
                    tabData.TabFrame.Visible = true
                else
                    tabData.TabFrame.Visible = false
                end
                tabData.UpdateScroll()
            end
            UpdateSize1()
        end)
    end))

    UICorner2.CornerRadius = UDim.new(0, 2)
    UICorner2.Parent = LayersTab

    DecideFrame.AnchorPoint = Vector2.new(0.5, 0)
    DecideFrame.BackgroundColor3 = Color3.fromRGB(38, 54, 76)
    DecideFrame.BackgroundTransparency = 0.15
    DecideFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
    DecideFrame.BorderSizePixel = 0
    DecideFrame.Position = UDim2.new(0.5, 0, 0, 38)
    DecideFrame.Size = UDim2.new(1, 0, 0, 1)
    DecideFrame.Name = "DecideFrame"
    DecideFrame.Parent = Main

    local SidebarDivider = Instance.new("Frame")
    SidebarDivider.Name = "SidebarDivider"
    SidebarDivider.BackgroundColor3 = Color3.fromRGB(38, 54, 76)
    SidebarDivider.BackgroundTransparency = 0.15
    SidebarDivider.BorderSizePixel = 0
    SidebarDivider.Position = UDim2.new(0, GuiConfig["Tab Width"] + 18, 0, 38)
    SidebarDivider.Size = UDim2.new(0, 1, 1, -38)
    SidebarDivider.Parent = Main

    Layers.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Layers.BackgroundTransparency = 0.9990000128746033
    Layers.BorderColor3 = Color3.fromRGB(0, 0, 0)
    Layers.BorderSizePixel = 0
    Layers.Position = UDim2.new(0, GuiConfig["Tab Width"] + 28, 0, 48)
    Layers.Size = UDim2.new(1, -(GuiConfig["Tab Width"] + 38), 1, -58)
    Layers.Name = "Layers"
    Layers.Parent = Main

    UICorner6.CornerRadius = UDim.new(0, 2)
    UICorner6.Parent = Layers

	local WindowImg1 = Instance.new("ImageLabel")
	WindowImg1.Image = "rbxassetid://" .. GuiConfig.LogoHUB
	WindowImg1.BackgroundTransparency = 1
	WindowImg1.ImageTransparency = 0.8
	WindowImg1.BorderSizePixel = 0
	WindowImg1.Size = UDim2.new(0.5, 0, 0.9, 0)
	WindowImg1.Position = UDim2.new(0, 0, 0.1, 0)
	WindowImg1.ScaleType = Enum.ScaleType.Fit
	WindowImg1.Name = "WindowImg1"
	WindowImg1.ZIndex = -1
	WindowImg1.Parent = Layers

	local WindowImg2 = Instance.new("ImageLabel")
	WindowImg2.Image = "rbxassetid://" .. GuiConfig.WindowIMG
	WindowImg2.BackgroundTransparency = 1
	WindowImg2.ImageTransparency = 0.8
	WindowImg2.BorderSizePixel = 0
	WindowImg2.Size = UDim2.new(0.68, 0, 0.9, 0)
	WindowImg2.Position = UDim2.new(0.32, 0, 0.125, 0)
	WindowImg2.ScaleType = Enum.ScaleType.Fit
	WindowImg2.Name = "WindowImg2"
	WindowImg2.ZIndex = 0
	WindowImg2.Parent = Layers

    -- NameTab.Font = Enum.Font.GothamBold
    -- NameTab.Text = ""
    -- NameTab.TextColor3 = Color3.fromRGB(255, 255, 255)
    -- NameTab.TextSize = 24
    -- NameTab.TextWrapped = true
    -- NameTab.TextXAlignment = Enum.TextXAlignment.Left
    -- NameTab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    -- NameTab.BackgroundTransparency = 0.9990000128746033
    -- NameTab.BorderColor3 = Color3.fromRGB(0, 0, 0)
    -- NameTab.BorderSizePixel = 0
    -- NameTab.Size = UDim2.new(1, 0, 0, 30)
    -- NameTab.Name = "NameTab"
    -- NameTab.Parent = Layers

    LayersReal.AnchorPoint = Vector2.new(0, 1)
    LayersReal.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    LayersReal.BackgroundTransparency = 0.9990000128746033
    LayersReal.BorderColor3 = Color3.fromRGB(0, 0, 0)
    LayersReal.BorderSizePixel = 0
    LayersReal.ClipsDescendants = true
    LayersReal.Position = UDim2.new(0, 0, 1, 0)
    LayersReal.Size = UDim2.new(1, 0, 1, 0)
    LayersReal.Name = "LayersReal"
    LayersReal.Parent = Layers

    LayersFolder.Name = "LayersFolder"
    LayersFolder.Parent = LayersReal

    LayersPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    LayersPageLayout.Name = "LayersPageLayout"
    LayersPageLayout.Parent = LayersFolder
    LayersPageLayout.TweenTime = 0.5
    LayersPageLayout.EasingDirection = Enum.EasingDirection.InOut
    LayersPageLayout.EasingStyle = Enum.EasingStyle.Quad

    local ScrollTab = Instance.new("ScrollingFrame");
    local UIListLayout = Instance.new("UIListLayout");

    ScrollTab.CanvasSize = UDim2.new(0, 0, 1.10000002, 0)
    ScrollTab.ScrollBarImageColor3 = Color3.fromRGB(0, 0, 0)
    ScrollTab.ScrollBarThickness = 0
    ScrollTab.Active = true
    ScrollTab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ScrollTab.BackgroundTransparency = 0.9990000128746033
    ScrollTab.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ScrollTab.BorderSizePixel = 0
    ScrollTab.Size = UDim2.new(1, 0, 1, -36)
    ScrollTab.Position = UDim2.new(0, 0, 0, 36)
    ScrollTab.Name = "ScrollTab"
    ScrollTab.Parent = LayersTab

    UIListLayout.Padding = UDim.new(0, 3)
    UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
    UIListLayout.Parent = ScrollTab

    -- [OPTIMIZATION: Throttled/Debounced Layout Recalculation for ScrollTab]
    local isUpdatingSize1 = false
    UpdateSize1 = function()
        if isUpdatingSize1 then return end
        isUpdatingSize1 = true
        task.defer(function()
            isUpdatingSize1 = false
            local OffsetY = 0
            for _, child in ipairs(ScrollTab:GetChildren()) do
                if not child:IsA("UIListLayout") and child.Visible then
                    OffsetY = OffsetY + 3 + child.Size.Y.Offset
                end
            end
            ScrollTab.CanvasSize = UDim2.new(0, 0, 0, OffsetY)
        end)
    end
    table.insert(connectionsRegistry, ScrollTab.ChildAdded:Connect(UpdateSize1))
    table.insert(connectionsRegistry, ScrollTab.ChildRemoved:Connect(UpdateSize1))

    function GuiFunc:DestroyGui()
        -- [OPTIMIZATION: Memory Leak Prevention - Disconnect all active connections on destroy]
        for _, connection in ipairs(connectionsRegistry) do
            if connection and connection.Connected then
                pcall(function() connection:Disconnect() end)
            end
        end
        table.clear(connectionsRegistry)
        
        if RobloxGui:FindFirstChild(windowName) then
            RobloxGui[windowName]:Destroy()
        end
        if RobloxGui:FindFirstChild(toggleName) then
            RobloxGui[toggleName]:Destroy()
        end
    end

    function GuiFunc:SetVisible(state)
        if DropShadowHolder then
            DropShadowHolder.Visible = state
        end
    end

    table.insert(connectionsRegistry, Min.Activated:Connect(function()
        CircleClick(Min, Mouse.X, Mouse.Y)
        DropShadowHolder.Visible = false
    end))
    table.insert(connectionsRegistry, Close.Activated:Connect(function()
        CircleClick(Close, Mouse.X, Mouse.Y)

        local Overlay = Instance.new("Frame")
        Overlay.Size = UDim2.new(1, 0, 1, 0)
        Overlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        Overlay.BackgroundTransparency = 0.3
        Overlay.ZIndex = 50
        Overlay.Parent = DropShadowHolder

        local Dialog = Instance.new("ImageLabel")
        Dialog.Size = UDim2.new(0, 300, 0, 150)
        Dialog.Position = UDim2.new(0.5, -150, 0.5, -75)
        Dialog.Image = "rbxassetid://9542022979"
        Dialog.ImageTransparency = 0
        Dialog.BorderSizePixel = 0
        Dialog.ZIndex = 51
        Dialog.Parent = Overlay
        local UICorner = Instance.new("UICorner", Dialog)
        UICorner.CornerRadius = UDim.new(0, 8)

        local DialogGlow = Instance.new("Frame")
        DialogGlow.Size = UDim2.new(0, 310, 0, 160)
        DialogGlow.Position = UDim2.new(0.5, -155, 0.5, -80)
        DialogGlow.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        DialogGlow.BackgroundTransparency = 0.75
        DialogGlow.BorderSizePixel = 0
        DialogGlow.ZIndex = 50
        DialogGlow.Parent = Overlay

        local GlowCorner = Instance.new("UICorner", DialogGlow)
        GlowCorner.CornerRadius = UDim.new(0, 10)

        local Gradient = Instance.new("UIGradient")
        Gradient.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.0, Color3.fromRGB(0, 191, 255)),
            ColorSequenceKeypoint.new(0.25, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(0, 140, 255)),
            ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1.0, Color3.fromRGB(0, 191, 255))
        })
        Gradient.Rotation = 90
        Gradient.Parent = DialogGlow

        local Title = Instance.new("TextLabel")
        Title.Size = UDim2.new(1, 0, 0, 40)
        Title.Position = UDim2.new(0, 0, 0, 4)
        Title.BackgroundTransparency = 1
        Title.Font = Enum.Font.GothamBold
        Title.Text = "ZeroImpact Window"
        Title.TextSize = 22
        Title.TextColor3 = Color3.fromRGB(255, 255, 255)
        Title.ZIndex = 52
        Title.Parent = Dialog

        local Message = Instance.new("TextLabel")
        Message.Size = UDim2.new(1, -20, 0, 60)
        Message.Position = UDim2.new(0, 10, 0, 30)
        Message.BackgroundTransparency = 1
        Message.Font = Enum.Font.Gotham
        Message.Text = "Do you want to close this window?\nYou will not be able to open it again"
        Message.TextSize = 14
        Message.TextColor3 = Color3.fromRGB(200, 200, 200)
        Message.TextWrapped = true
        Message.ZIndex = 52
        Message.Parent = Dialog

        local Yes = Instance.new("TextButton")
        Yes.Size = UDim2.new(0.45, -10, 0, 35)
        Yes.Position = UDim2.new(0.05, 0, 1, -55)
        Yes.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Yes.BackgroundTransparency = 0.935
        Yes.Text = "Yes"
        Yes.Font = Enum.Font.GothamBold
        Yes.TextSize = 15
        Yes.TextColor3 = Color3.fromRGB(255, 255, 255)
        Yes.TextTransparency = 0.3
        Yes.ZIndex = 52
        Yes.Name = "Yes"
        Yes.Parent = Dialog
        Instance.new("UICorner", Yes).CornerRadius = UDim.new(0, 6)

        local Cancel = Instance.new("TextButton")
        Cancel.Size = UDim2.new(0.45, -10, 0, 35)
        Cancel.Position = UDim2.new(0.5, 10, 1, -55)
        Cancel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        Cancel.BackgroundTransparency = 0.935
        Cancel.Text = "Cancel"
        Cancel.Font = Enum.Font.GothamBold
        Cancel.TextSize = 15
        Cancel.TextColor3 = Color3.fromRGB(255, 255, 255)
        Cancel.TextTransparency = 0.3
        Cancel.ZIndex = 52
        Cancel.Name = "Cancel"
        Cancel.Parent = Dialog
        Instance.new("UICorner", Cancel).CornerRadius = UDim.new(0, 6)

        Yes.MouseButton1Click:Connect(function()
            if ZeroImpactOnTop then ZeroImpactOnTop:Destroy() end
            if RobloxGui:FindFirstChild(toggleName) then
                RobloxGui[toggleName]:Destroy()
            end
        end)

        Cancel.MouseButton1Click:Connect(function()
            Overlay:Destroy()
        end)
    end))

    local ToggleKey = Enum.KeyCode.F3
    table.insert(connectionsRegistry, UserInputService.InputBegan:Connect(function(input, gpe)
        if gpe then return end
        if input.KeyCode == ToggleKey then
            if DropShadowHolder then
                DropShadowHolder.Visible = not DropShadowHolder.Visible
            end
        end
    end))

    function GuiFunc:ToggleUI()
        local ScreenGui = Instance.new("ScreenGui")
        ScreenGui.Parent = RobloxGui
        ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        ScreenGui.Name = toggleName

        local MainButton = Instance.new("ImageLabel")
        MainButton.Parent = ScreenGui
        MainButton.Size = UDim2.new(0, 40, 0, 40)
        MainButton.Position = UDim2.new(0, 20, 0, 100)
        MainButton.BackgroundTransparency = 1
        MainButton.Image = "rbxassetid://" .. GuiConfig.Image
        MainButton.ScaleType = Enum.ScaleType.Fit

        local UICorner = Instance.new("UICorner")
        UICorner.CornerRadius = UDim.new(0, 6)
        UICorner.Parent = MainButton

        local Button = Instance.new("TextButton")
        Button.Parent = MainButton
        Button.Size = UDim2.new(1, 0, 1, 0)
        Button.BackgroundTransparency = 1
        Button.Text = ""

        Button.MouseButton1Click:Connect(function()
            if DropShadowHolder then
                DropShadowHolder.Visible = not DropShadowHolder.Visible
            end
        end)

        local dragging = false
        local dragStart, startPos

        local function update(input)
            local delta = input.Position - dragStart
            MainButton.Position = UDim2.new(
                startPos.X.Scale,
                startPos.X.Offset + delta.X,
                startPos.Y.Scale,
                startPos.Y.Offset + delta.Y
            )
        end

        table.insert(connectionsRegistry, Button.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = MainButton.Position
                table.insert(connectionsRegistry, input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end))
            end
        end))

        table.insert(connectionsRegistry, game:GetService("UserInputService").InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                update(input)
            end
        end))
    end

    GuiFunc:ToggleUI()

    DropShadowHolder.Size = UDim2.new(0, 115 + TextLabel.TextBounds.X + 1 + TextLabel1.TextBounds.X, 0, 350)
    MakeDraggable(Top, DropShadowHolder, GuiConfig)
    local isFullscreen = false
    local originalSize = DropShadowHolder.Size
    local originalPos  = DropShadowHolder.Position

    table.insert(connectionsRegistry, FullScreen.Activated:Connect(function()
        CircleClick(FullScreen, Mouse.X, Mouse.Y)
        isFullscreen = not isFullscreen

        if isFullscreen then
            -- simpan size & pos sebelum fullscreen
            originalSize = DropShadowHolder.Size
            originalPos  = DropShadowHolder.Position

            TweenService:Create(DropShadowHolder, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size     = UDim2.new(0.980000019, 0, 0.949999988, 0),
                Position = UDim2.new(0.5, 0, 0.5, 0),
            }):Play()
        else
            TweenService:Create(DropShadowHolder, TweenInfo.new(0.4, Enum.EasingStyle.Quart, Enum.EasingDirection.Out), {
                Size     = originalSize,
                Position = originalPos,
            }):Play()
        end
    end))

    local MoreBlur = Instance.new("Frame");
    local DropShadowHolder1 = Instance.new("Frame");
    local DropShadow1 = Instance.new("ImageLabel");
    local UICorner28 = Instance.new("UICorner");
    local ConnectButton = Instance.new("TextButton");

    MoreBlur.AnchorPoint = Vector2.new(1, 1)
    MoreBlur.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    MoreBlur.BackgroundTransparency = 0.999
    MoreBlur.BorderColor3 = Color3.fromRGB(0, 0, 0)
    MoreBlur.BorderSizePixel = 0
    MoreBlur.ClipsDescendants = true
    MoreBlur.Position = UDim2.new(1, 8, 1, 8)
    MoreBlur.Size = UDim2.new(1, 154, 1, 54)
    MoreBlur.Visible = false
    MoreBlur.Name = "MoreBlur"
    MoreBlur.Parent = Layers

    DropShadowHolder1.BackgroundTransparency = 1
    DropShadowHolder1.BorderSizePixel = 0
    DropShadowHolder1.Size = UDim2.new(1, 0, 1, 0)
    DropShadowHolder1.ZIndex = 0
    DropShadowHolder1.Name = "DropShadowHolder"
    DropShadowHolder1.Parent = MoreBlur

    DropShadow1.Image = "rbxassetid://6015897843"
    DropShadow1.ImageColor3 = Color3.fromRGB(0, 0, 0)
    DropShadow1.ImageTransparency = 1
    DropShadow1.ScaleType = Enum.ScaleType.Slice
    DropShadow1.SliceCenter = Rect.new(49, 49, 450, 450)
    DropShadow1.AnchorPoint = Vector2.new(0.5, 0.5)
    DropShadow1.BackgroundTransparency = 1
    DropShadow1.BorderSizePixel = 0
    DropShadow1.Position = UDim2.new(0.5, 0, 0.5, 0)
    DropShadow1.Size = UDim2.new(1, 35, 1, 35)
    DropShadow1.ZIndex = 0
    DropShadow1.Name = "DropShadow"
    DropShadow1.Parent = DropShadowHolder1

    UICorner28.Parent = MoreBlur

    ConnectButton.Font = Enum.Font.SourceSans
    ConnectButton.Text = ""
    ConnectButton.TextColor3 = Color3.fromRGB(0, 0, 0)
    ConnectButton.TextSize = 14
    ConnectButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    ConnectButton.BackgroundTransparency = 0.999
    ConnectButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
    ConnectButton.BorderSizePixel = 0
    ConnectButton.Size = UDim2.new(1, 0, 1, 0)
    ConnectButton.Name = "ConnectButton"
    ConnectButton.Parent = MoreBlur

    local DropdownSelect = Instance.new("Frame");
    local UICorner36 = Instance.new("UICorner");
    local UIStroke14 = Instance.new("UIStroke");
    local DropdownSelectReal = Instance.new("Frame");
    local DropdownFolder = Instance.new("Folder");
    local DropPageLayout = Instance.new("UIPageLayout");

    DropdownSelect.AnchorPoint = Vector2.new(1, 0.5)
    DropdownSelect.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
    DropdownSelect.BorderColor3 = Color3.fromRGB(0, 0, 0)
    DropdownSelect.BorderSizePixel = 0
    DropdownSelect.LayoutOrder = 1
    DropdownSelect.Position = UDim2.new(1, 172, 0.5, 0)
    DropdownSelect.Size = UDim2.new(0, 160, 1, -16)
    DropdownSelect.Name = "DropdownSelect"
    DropdownSelect.ClipsDescendants = true
    DropdownSelect.Parent = MoreBlur

    table.insert(connectionsRegistry, ConnectButton.Activated:Connect(function()
        if MoreBlur.Visible then
            TweenService:Create(MoreBlur, TweenInfo.new(0.3), { BackgroundTransparency = 0.999 }):Play()
            TweenService:Create(DropdownSelect, TweenInfo.new(0.3), { Position = UDim2.new(1, 172, 0.5, 0) }):Play()
            task.wait(0.3)
            MoreBlur.Visible = false
        end
    end))
    UICorner36.CornerRadius = UDim.new(0, 3)
    UICorner36.Parent = DropdownSelect

    UIStroke14.Color = Color3.fromRGB(12, 159, 255)
    UIStroke14.Thickness = 2.5
    UIStroke14.Transparency = 0.8
    UIStroke14.Parent = DropdownSelect

    DropdownSelectReal.AnchorPoint = Vector2.new(0.5, 0.5)
    DropdownSelectReal.BackgroundColor3 = Color3.fromRGB(12, 16, 24) -- Latar Warna Dropdown
    DropdownSelectReal.BackgroundTransparency = 0.7
    DropdownSelectReal.BorderColor3 = Color3.fromRGB(0, 0, 0)
    DropdownSelectReal.BorderSizePixel = 0
    DropdownSelectReal.LayoutOrder = 1
    DropdownSelectReal.Position = UDim2.new(0.5, 0, 0.5, 0)
    DropdownSelectReal.Size = UDim2.new(1, 1, 1, 1)
    DropdownSelectReal.Name = "DropdownSelectReal"
    DropdownSelectReal.Parent = DropdownSelect

    DropdownFolder.Name = "DropdownFolder"
    DropdownFolder.Parent = DropdownSelectReal

    DropPageLayout.EasingDirection = Enum.EasingDirection.InOut
    DropPageLayout.EasingStyle = Enum.EasingStyle.Quad
    DropPageLayout.TweenTime = 0.009999999776482582
    DropPageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    DropPageLayout.FillDirection = Enum.FillDirection.Vertical
    DropPageLayout.Archivable = false
    DropPageLayout.Name = "DropPageLayout"
    DropPageLayout.Parent = DropdownFolder
    --// Tabs
    local Tabs = {}
    local CountTab = 0
    local CountDropdown = 0
    local function countVisibleSections(col)
        local n = 0
        for _, child in ipairs(col:GetChildren()) do
            if child.Name == "Section" and child.Visible then
                n = n + 1
            end
        end
        return n
    end

    local function calcColHeight(col)
        local lay = col:FindFirstChildOfClass("UIListLayout")
        if lay and lay.AbsoluteContentSize.Y > 0 then
            return math.max(lay.AbsoluteContentSize.Y + 16, 40)
        end
        local h = 16
        for _, child in ipairs(col:GetChildren()) do
            if not child:IsA("UIListLayout") and not child:IsA("UICorner") and not child:IsA("UIStroke") and not child:IsA("UIPadding") and child.Visible then
                h = h + child.Size.Y.Offset + 6
            end
        end
        return math.max(h, 40)
    end

    local pendingScrollUpdates = setmetatable({}, { __mode = "k" })
    local deferredHiddenScrolls = setmetatable({}, { __mode = "k" })
    local function UpdateScrollFrameSize(scrollFrame)
        if not scrollFrame or not scrollFrame:IsA("ScrollingFrame") then return end
        if not scrollFrame.Visible then
            if not deferredHiddenScrolls[scrollFrame] then
                deferredHiddenScrolls[scrollFrame] = true
                local conn
                conn = scrollFrame:GetPropertyChangedSignal("Visible"):Connect(function()
                    if scrollFrame.Visible then
                        if conn then conn:Disconnect() end
                        deferredHiddenScrolls[scrollFrame] = nil
                        UpdateScrollFrameSize(scrollFrame)
                    end
                end)
            end
            return
        end
        if pendingScrollUpdates[scrollFrame] then return end
        pendingScrollUpdates[scrollFrame] = true
        task.defer(function()
            pendingScrollUpdates[scrollFrame] = nil
            if not scrollFrame.Parent or not scrollFrame.Visible then return end
            local leftCol = scrollFrame:FindFirstChild("LeftCol")
            local rightCol = scrollFrame:FindFirstChild("RightCol")
            if leftCol and rightCol then
                local rightCount = countVisibleSections(rightCol)
                local lh = calcColHeight(leftCol)
                leftCol.Visible = (countVisibleSections(leftCol) > 0)
                rightCol.Visible = (rightCount > 0)
                local rh = rightCol.Visible and calcColHeight(rightCol) or 0
                leftCol.Size = UDim2.new(0.5, -5, 0, lh)
                rightCol.Size = UDim2.new(0.5, -5, 0, rh)
                scrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.max(lh, rh) + 8)
                return
            end
            local OffsetY = 0
            for _, child in scrollFrame:GetChildren() do
                if not child:IsA("UIListLayout") and not child:IsA("UICorner") and child.Visible then
                    local sizeY = child.Size.Y.Offset
                    OffsetY = OffsetY + 3 + sizeY
                end
            end
            scrollFrame.CanvasSize = UDim2.new(0, 0, 0, OffsetY)
        end)
    end

    function Tabs:AddTab(TabConfig)
        local TabConfig = TabConfig or {}
        TabConfig.Name = TabConfig.Name or "Tab"
        TabConfig.Icon = TabConfig.Icon or ""

        local ScrolLayers = Instance.new("ScrollingFrame");

        local function UpdateScrollSize()
            UpdateScrollFrameSize(ScrolLayers)
        end

        ScrolLayers.ScrollBarImageColor3 = GuiConfig.Color
        ScrolLayers.ScrollBarThickness = 3
        ScrolLayers.Active = true
        ScrolLayers.LayoutOrder = CountTab
        ScrolLayers.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        ScrolLayers.BackgroundTransparency = 0.9990000128746033
        ScrolLayers.BorderColor3 = Color3.fromRGB(0, 0, 0)
        ScrolLayers.BorderSizePixel = 0
        ScrolLayers.Size = UDim2.new(1, 0, 1, 0)
        ScrolLayers.Name = "ScrolLayers"
        ScrolLayers.Parent = LayersFolder

        local function makeColumn(name, pos)
            local col = Instance.new("Frame")
            col.Name = name
            col.Position = pos
            col.Size = UDim2.new(0.5, -5, 0, 40)
            col.BackgroundColor3 = Color3.fromRGB(17, 25, 38)
            col.BackgroundTransparency = 0.25
            col.BorderSizePixel = 0
            col.Parent = ScrolLayers
            local c = Instance.new("UICorner", col)
            c.CornerRadius = UDim.new(0, 8)
            local st = Instance.new("UIStroke", col)
            st.Color = Color3.fromRGB(38, 54, 76)
            st.Thickness = 1
            st.Transparency = 0.2
            local pad = Instance.new("UIPadding", col)
            pad.PaddingTop = UDim.new(0, 8)
            pad.PaddingBottom = UDim.new(0, 8)
            pad.PaddingLeft = UDim.new(0, 8)
            pad.PaddingRight = UDim.new(0, 8)
            local lay = Instance.new("UIListLayout", col)
            lay.Padding = UDim.new(0, 6)
            lay.SortOrder = Enum.SortOrder.LayoutOrder
            table.insert(connectionsRegistry, lay:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(UpdateScrollSize))
            return col
        end

        local LeftCol = makeColumn("LeftCol", UDim2.new(0, 0, 0, 0))
        local RightCol = makeColumn("RightCol", UDim2.new(0.5, 5, 0, 0))

        local Tab = Instance.new("Frame");
        local UICorner3 = Instance.new("UICorner");
        local TabButton = Instance.new("TextButton");
        local TabName = Instance.new("TextLabel")
        local UIStroke2 = Instance.new("UIStroke");
        local UICorner4 = Instance.new("UICorner");

        local myTabData = {
            TabFrame = Tab,
            TabName = TabConfig.Name:gsub("^%s*|%s*", ""),
            Sections = {},
            UpdateScroll = UpdateScrollSize,
            ScrollLayers = ScrolLayers
        }
        table.insert(SearchableItems, myTabData)

        Tab.BackgroundColor3 = Color3.fromRGB(30, 44, 62)
        if CountTab == 1 then
            Tab.BackgroundTransparency = 0.2
            if SearchableItems[1] then
                SearchableItems[1].TabFrame.BackgroundTransparency = 0.999
            end
        else
            Tab.BackgroundTransparency = 0.9990000128746033
        end
        Tab.BorderColor3 = Color3.fromRGB(0, 0, 0)
        Tab.BorderSizePixel = 0
        Tab.LayoutOrder = CountTab
        Tab.Size = UDim2.new(1, 0, 0, 30)
        Tab.Name = "Tab"
        Tab.Parent = ScrollTab

        UICorner3.CornerRadius = UDim.new(0, 6)
        UICorner3.Parent = Tab

        TabButton.Font = Enum.Font.GothamBold
        TabButton.Text = ""
        TabButton.TextColor3 = Color3.fromRGB(255, 255, 255)
        TabButton.TextSize = 13
        TabButton.TextXAlignment = Enum.TextXAlignment.Left
        TabButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        TabButton.BackgroundTransparency = 0.9990000128746033
        TabButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
        TabButton.BorderSizePixel = 0
        TabButton.Size = UDim2.new(1, 0, 1, 0)
        TabButton.Name = "TabButton"
        TabButton.Parent = Tab

        TabName.Font = Enum.Font.GothamBold
        TabName.Text = tostring(TabConfig.Name)
        TabName.TextColor3 = Color3.fromRGB(255, 255, 255)
        TabName.TextSize = 13
        TabName.TextXAlignment = Enum.TextXAlignment.Left
        TabName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        TabName.BackgroundTransparency = 0.9990000128746033
        TabName.BorderColor3 = Color3.fromRGB(0, 0, 0)
        TabName.BorderSizePixel = 0
        TabName.Size = UDim2.new(1, -30, 1, 0)

        local textOffset = 8
        if TabConfig.Icon and TabConfig.Icon ~= "" then
            local IconImg = Instance.new("ImageLabel")
            IconImg.Size = UDim2.new(0, 16, 0, 16)
            IconImg.Position = UDim2.new(0, 8, 0.5, -8)
            IconImg.BackgroundTransparency = 1
            IconImg.Name = "TabIcon"
            IconImg.Parent = Tab
            
            local resolvedIcon = Icons[TabConfig.Icon] or TabConfig.Icon
            if resolvedIcon ~= "" then
                if not resolvedIcon:find("://") then
                    IconImg.Image = "rbxassetid://" .. resolvedIcon
                else
                    IconImg.Image = resolvedIcon
                end
            end
            textOffset = 30
        end

        TabName.Position = UDim2.new(0, textOffset, 0, 0)
        TabName.Name = "TabName"
        TabName.Parent = Tab

        if CountTab == 0 then
            local ChooseFrame = Instance.new("Frame");
            ChooseFrame.BackgroundColor3 = GuiConfig.Color
            ChooseFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            ChooseFrame.BorderSizePixel = 0
            ChooseFrame.Position = UDim2.new(0, 2, 0, 7)
            ChooseFrame.Size = UDim2.new(0, 3, 0, 16)
            ChooseFrame.Name = "ChooseFrame"
            ChooseFrame.Parent = Tab

            UIStroke2.Color = GuiConfig.Color
            UIStroke2.Thickness = 0
            UIStroke2.Transparency = 1
            UIStroke2.Parent = ChooseFrame

            UICorner4.CornerRadius = UDim.new(1, 0)
            UICorner4.Parent = ChooseFrame
        elseif CountTab == 1 then
            LayersPageLayout:JumpToIndex(1)
            NameTab.Text = TabConfig.Name
            CurrentTabName = TabConfig.Name:gsub("^%s*|%s*", "")
            if SearchableItems[1] then
                local firstTabFrame = SearchableItems[1].TabFrame
                local ChooseFrame = firstTabFrame:FindFirstChild("ChooseFrame")
                if ChooseFrame then
                    ChooseFrame.Position = UDim2.new(0, 2, 0, 7 + (33 * CountTab))
                end
            end
        end

        TabButton.Activated:Connect(function()
            CircleClick(TabButton, Mouse.X, Mouse.Y)
            local targetTabName = TabConfig.Name:gsub("^%s*|%s*", "")

            if targetTabName == "Favorited" then
                local favIdx = 0
                local hasFavorites = false
                for _, sData in ipairs(AllSectionsList) do
                    if sData.IsFavorited then
                        sData.SectionFrame.Parent = (favIdx % 2 == 0) and LeftCol or RightCol
                        favIdx = favIdx + 1
                        sData.UpdateSize(true)
                        hasFavorites = true
                    end
                end
                if PlaceholderFrame then
                    PlaceholderFrame.Visible = not hasFavorites
                end
                UpdateScrollSize()
            else
                if CurrentTabName == "Favorited" then
                    for _, sData in ipairs(AllSectionsList) do
                        if sData.IsFavorited then
                            sData.SectionFrame.Parent = sData.OriginalParent
                            sData.UpdateSize(true)
                            if sData.UpdateOriginalScroll then
                                sData.UpdateOriginalScroll()
                            end
                        end
                    end
                end
            end
            CurrentTabName = targetTabName

            local FrameChoose
            for a, s in ScrollTab:GetChildren() do
                for i, v in s:GetChildren() do
                    if v.Name == "ChooseFrame" then
                        FrameChoose = v
                        break
                    end
                end
            end
            if FrameChoose ~= nil and Tab.LayoutOrder ~= LayersPageLayout.CurrentPage.LayoutOrder then
                for _, TabFrame in ScrollTab:GetChildren() do
                    if TabFrame.Name == "Tab" then
                        TweenService:Create(
                            TabFrame,
                            TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                            { BackgroundTransparency = 0.9990000128746033 }
                        ):Play()
                    end
                end
                TweenService:Create(
                    Tab,
                    TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                    { BackgroundTransparency = 0.2 }
                ):Play()
                TweenService:Create(
                    FrameChoose,
                    TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                    { Position = UDim2.new(0, 2, 0, 7 + (33 * Tab.LayoutOrder)) }
                ):Play()
                LayersPageLayout:JumpToIndex(Tab.LayoutOrder)
                task.wait(0.05)
                NameTab.Text = TabConfig.Name
                TweenService:Create(
                    FrameChoose,
                    TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                    { Size = UDim2.new(0, 3, 0, 20) }
                ):Play()
                task.wait(0.2)
                TweenService:Create(
                    FrameChoose,
                    TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut),
                    { Size = UDim2.new(0, 3, 0, 16) }
                ):Play()
            end
        end)
        --// Section
        local Sections = {}
        local CountSection = 0
        function Sections:AddSection(Title, AlwaysOpen)
            local Title = Title or "Title"
            local Section = Instance.new("Frame");
            local UICorner1 = Instance.new("UICorner");
            local UIGradient = Instance.new("UIGradient");
            local targetCol = (CountSection % 2 == 0) and LeftCol or RightCol
            CountSection = CountSection + 1

            Section.BackgroundColor3 = Color3.fromRGB(21, 31, 46)
            Section.BackgroundTransparency = 0.1
            Section.BorderColor3 = Color3.fromRGB(0, 0, 0)
            Section.BorderSizePixel = 0
            Section.LayoutOrder = CountSection
            Section.ClipsDescendants = true
            Section.Size = UDim2.new(1, 0, 0, 36)
            Section.Name = "Section"
            Section.Parent = targetCol

            local SecCorner = Instance.new("UICorner")
            SecCorner.CornerRadius = UDim.new(0, 6)
            SecCorner.Parent = Section

            local SecStroke = Instance.new("UIStroke")
            SecStroke.Color = Color3.fromRGB(46, 66, 92)
            SecStroke.Thickness = 1
            SecStroke.Transparency = 0.25
            SecStroke.Parent = Section

            local SectionReal = Instance.new("Frame");
            local UICorner = Instance.new("UICorner");
            local UIStroke = Instance.new("UIStroke");
            local SectionButton = Instance.new("TextButton");
            local FeatureFrame = Instance.new("Frame");
            local FeatureImg = Instance.new("ImageLabel");
            local SectionTitle = Instance.new("TextLabel");

            SectionReal.AnchorPoint = Vector2.new(0.5, 0)
            SectionReal.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            SectionReal.BackgroundTransparency = 1
            SectionReal.BorderColor3 = Color3.fromRGB(0, 0, 0)
            SectionReal.BorderSizePixel = 0
            SectionReal.LayoutOrder = 1
            SectionReal.Position = UDim2.new(0.5, 0, 0, 0)
            SectionReal.Size = UDim2.new(1, 0, 0, 36)
            SectionReal.Name = "SectionReal"
            SectionReal.Parent = Section

            UICorner.CornerRadius = UDim.new(0, 4)
            UICorner.Parent = SectionReal

            SectionButton.Font = Enum.Font.SourceSans
            SectionButton.Text = ""
            SectionButton.TextColor3 = Color3.fromRGB(0, 0, 0)
            SectionButton.TextSize = 14
            SectionButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            SectionButton.BackgroundTransparency = 0.9990000128746033
            SectionButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
            SectionButton.BorderSizePixel = 0
            SectionButton.Size = UDim2.new(1, 0, 1, 0)
            SectionButton.Name = "SectionButton"
            SectionButton.Parent = SectionReal

            FeatureFrame.AnchorPoint = Vector2.new(1, 0.5)
            FeatureFrame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
            FeatureFrame.BackgroundTransparency = 0.9990000128746033
            FeatureFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
            FeatureFrame.BorderSizePixel = 0
            FeatureFrame.Position = UDim2.new(1, -5, 0.5, 0)
            FeatureFrame.Size = UDim2.new(0, 20, 0, 20)
            FeatureFrame.Name = "FeatureFrame"
            FeatureFrame.Parent = SectionReal

            FeatureImg.Image = "rbxassetid://16851841101"
            FeatureImg.AnchorPoint = Vector2.new(0.5, 0.5)
            FeatureImg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            FeatureImg.BackgroundTransparency = 0.9990000128746033
            FeatureImg.BorderColor3 = Color3.fromRGB(0, 0, 0)
            FeatureImg.BorderSizePixel = 0
            FeatureImg.Position = UDim2.new(0.5, 0, 0.5, 0)
            FeatureImg.Rotation = -90
            FeatureImg.Size = UDim2.new(1, 6, 1, 6)
            FeatureImg.Name = "FeatureImg"
            FeatureImg.Parent = FeatureFrame

            SectionTitle.Font = Enum.Font.GothamBold
            SectionTitle.Text = Title
            SectionTitle.TextColor3 = Color3.fromRGB(230.77499270439148, 230.77499270439148, 230.77499270439148)
            SectionTitle.TextSize = 12
            SectionTitle.TextXAlignment = Enum.TextXAlignment.Left
            SectionTitle.TextYAlignment = Enum.TextYAlignment.Center
            SectionTitle.TextWrapped = true
            SectionTitle.TextTruncate = Enum.TextTruncate.AtEnd
            SectionTitle.AnchorPoint = Vector2.new(0, 0.5)
            SectionTitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            SectionTitle.BackgroundTransparency = 0.9990000128746033
            SectionTitle.BorderColor3 = Color3.fromRGB(0, 0, 0)
            SectionTitle.BorderSizePixel = 0
            SectionTitle.Position = UDim2.new(0, 32, 0.5, 0)
            SectionTitle.Size = UDim2.new(1, -58, 0, 28)
            SectionTitle.Name = "SectionTitle"
            SectionTitle.Parent = SectionReal

            local favKey = TabConfig.Name:gsub("^%s*|%s*", "") .. "/" .. Title
            local isFav = FavoritesData[favKey] == true

            local StarBtn = Instance.new("ImageButton")
            StarBtn.Name = "StarBtn"
            StarBtn.Size = UDim2.new(0, 14, 0, 14)
            StarBtn.Position = UDim2.new(0, 10, 0.5, -7)
            StarBtn.BackgroundTransparency = 1
            StarBtn.ZIndex = 10
            StarBtn.Parent = SectionReal

            local function updateStarVisuals()
                if isFav then
                    StarBtn.Image = "rbxassetid://107005941750079"
                    StarBtn.ImageColor3 = Color3.fromRGB(255, 200, 0)
                    StarBtn.ImageTransparency = 0
                else
                    StarBtn.Image = "rbxassetid://10734966248"
                    StarBtn.ImageColor3 = Color3.fromRGB(200, 200, 200)
                    StarBtn.ImageTransparency = 0.5
                end
            end
            updateStarVisuals()

            --// Section Add
            local SectionAdd = Instance.new("Frame");
            local UICorner8 = Instance.new("UICorner");
            local UIListLayout2 = Instance.new("UIListLayout");

            SectionAdd.AnchorPoint = Vector2.new(0.5, 0)
            SectionAdd.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            SectionAdd.BackgroundTransparency = 0.9990000128746033
            SectionAdd.BorderColor3 = Color3.fromRGB(0, 0, 0)
            SectionAdd.BorderSizePixel = 0
            SectionAdd.ClipsDescendants = true
            SectionAdd.LayoutOrder = 1
            SectionAdd.Position = UDim2.new(0.5, 0, 0, 38)
            SectionAdd.Size = UDim2.new(1, -8, 0, 0)
            SectionAdd.Name = "SectionAdd"
            SectionAdd.Parent = Section

            UICorner8.CornerRadius = UDim.new(0, 2)
            UICorner8.Parent = SectionAdd

            UIListLayout2.Padding = UDim.new(0, 3)
            UIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
            UIListLayout2.Parent = SectionAdd

            local OpenSection = false

            local function UpdateSizeScroll()
                UpdateScrollSize()
            end

            local mySectionData

            -- [OPTIMIZATION: Spam-safe tweening + exact UIListLayout height]
            local sizeUpdatePending = false
            local activeSecTween, activeAddTween, activeRotTween = nil, nil, nil
            local function cancelSectionTweens()
                if activeSecTween then pcall(function() activeSecTween:Cancel() end); activeSecTween = nil end
                if activeAddTween then pcall(function() activeAddTween:Cancel() end); activeAddTween = nil end
                if activeRotTween then pcall(function() activeRotTween:Cancel() end); activeRotTween = nil end
            end
            local function getContentHeight()
                local h = UIListLayout2.AbsoluteContentSize.Y
                if h <= 0 then
                    for _, v in ipairs(SectionAdd:GetChildren()) do
                        if not v:IsA("UIListLayout") and not v:IsA("UICorner") and v.Visible then
                            h = h + v.Size.Y.Offset + 3
                        end
                    end
                end
                return math.max(h, 0)
            end
            local function getParentScroll()
                return (Section.Parent and Section.Parent.Parent and Section.Parent.Parent:IsA("ScrollingFrame")) and Section.Parent.Parent or ScrolLayers
            end

            local function runUpdateSizeSection(instant)
                local parentScroll = getParentScroll()
                cancelSectionTweens()
                if OpenSection or (mySectionData and mySectionData.ForceOpen) then
                    local contentH = getContentHeight()
                    local targetTotal = 44 + contentH
                    if math.abs(Section.Size.Y.Offset - targetTotal) <= 1 and math.abs(SectionAdd.Size.Y.Offset - contentH) <= 1 then
                        return
                    end
                    if instant == true or not DropShadowHolder.Visible then
                        if FeatureFrame and FeatureFrame.Parent then FeatureFrame.Rotation = 90 end
                        Section.Size = UDim2.new(1, 0, 0, targetTotal)
                        SectionAdd.Size = UDim2.new(1, -8, 0, contentH)
                        UpdateScrollFrameSize(parentScroll)
                    else
                        local ti = TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        if FeatureFrame and FeatureFrame.Parent then
                            activeRotTween = TweenService:Create(FeatureFrame, ti, { Rotation = 90 })
                            activeRotTween:Play()
                        end
                        activeSecTween = TweenService:Create(Section, ti, { Size = UDim2.new(1, 0, 0, targetTotal) })
                        activeAddTween = TweenService:Create(SectionAdd, ti, { Size = UDim2.new(1, -8, 0, contentH) })
                        activeSecTween:Play()
                        activeAddTween:Play()
                    end
                else
                    if math.abs(Section.Size.Y.Offset - 36) <= 1 and SectionAdd.Size.Y.Offset <= 1 then
                        return
                    end
                    if instant == true or not DropShadowHolder.Visible then
                        if FeatureFrame and FeatureFrame.Parent then FeatureFrame.Rotation = 0 end
                        Section.Size = UDim2.new(1, 0, 0, 36)
                        SectionAdd.Size = UDim2.new(1, -8, 0, 0)
                        UpdateScrollFrameSize(parentScroll)
                    else
                        local ti = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        if FeatureFrame and FeatureFrame.Parent then
                            activeRotTween = TweenService:Create(FeatureFrame, ti, { Rotation = 0 })
                            activeRotTween:Play()
                        end
                        activeSecTween = TweenService:Create(Section, ti, { Size = UDim2.new(1, 0, 0, 36) })
                        activeAddTween = TweenService:Create(SectionAdd, ti, { Size = UDim2.new(1, -8, 0, 0) })
                        activeSecTween:Play()
                        activeAddTween:Play()
                    end
                end
            end

            local instantUpdatePending = false
            local function UpdateSizeSection(instant)
                if instant then
                    if instantUpdatePending then return end
                    instantUpdatePending = true
                    sizeUpdatePending = false
                    task.defer(function()
                        if not instantUpdatePending then return end
                        instantUpdatePending = false
                        runUpdateSizeSection(true)
                    end)
                else
                    if sizeUpdatePending or instantUpdatePending then return end
                    sizeUpdatePending = true
                    task.defer(function()
                        if not sizeUpdatePending then return end
                        sizeUpdatePending = false
                        runUpdateSizeSection(false)
                    end)
                end
            end

            mySectionData = {
                SectionFrame = Section,
                SectionTitle = Title,
                Items = {},
                UpdateSize = UpdateSizeSection,
                ForceOpen = false,
                OriginalParent = targetCol,
                IsFavorited = isFav,
                TabName = TabConfig.Name:gsub("^%s*|%s*", ""),
                UpdateOriginalScroll = UpdateScrollSize
            }
            table.insert(myTabData.Sections, mySectionData)
            table.insert(AllSectionsList, mySectionData)

            StarBtn.Activated:Connect(function()
                isFav = not isFav
                FavoritesData[favKey] = isFav or nil
                mySectionData.IsFavorited = isFav
                updateStarVisuals()
                SaveFavorites()
                
                if CurrentTabName == "Favorited" then
                    if not isFav then
                        Section.Parent = mySectionData.OriginalParent
                        UpdateSizeSection(true)
                        if mySectionData.UpdateOriginalScroll then
                            mySectionData.UpdateOriginalScroll()
                        end
                        if FavoritedUpdateScroll then
                            FavoritedUpdateScroll()
                        end
                    end
                end
            end)

            if AlwaysOpen == true then
                SectionButton:Destroy()
                FeatureFrame:Destroy()
                OpenSection = true
                UpdateSizeSection()
            elseif AlwaysOpen == false then
                OpenSection = true
                UpdateSizeSection()
            else
                OpenSection = false
            end

            if AlwaysOpen ~= true then
                SectionButton.Activated:Connect(function()
                    CircleClick(SectionButton, Mouse.X, Mouse.Y)
                    OpenSection = not OpenSection
                    UpdateSizeSection(false)
                end)
            end

            if AlwaysOpen == true or AlwaysOpen == false then
                OpenSection = true
                UpdateSizeSection(true)
            end

            table.insert(connectionsRegistry, SectionAdd.ChildAdded:Connect(function() UpdateSizeSection(false) end))
            table.insert(connectionsRegistry, SectionAdd.ChildRemoved:Connect(function() UpdateSizeSection(false) end))
            table.insert(connectionsRegistry, UIListLayout2:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if OpenSection or (mySectionData and mySectionData.ForceOpen) then
                    UpdateSizeSection(true)
                end
            end))

            local Items = {}
            local CountItem = 0

            function Items:AddParagraph(ParagraphConfig)
                local ParagraphConfig = ParagraphConfig or {}
                ParagraphConfig.Title = ParagraphConfig.Title or "Title"
                ParagraphConfig.Content = ParagraphConfig.Content or "Content"
                local ParagraphFunc = {}

                local Paragraph = Instance.new("Frame")
                table.insert(mySectionData.Items, { Frame = Paragraph, Title = ParagraphConfig.Title })

                local UICorner14 = Instance.new("UICorner")
                local ParagraphTitle = Instance.new("TextLabel")
                local ParagraphContent = Instance.new("TextLabel")

                Paragraph.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
                Paragraph.BackgroundTransparency = 0.2
                Paragraph.BorderSizePixel = 0
                Paragraph.LayoutOrder = CountItem
                Paragraph.Size = UDim2.new(1, 0, 0, 46)
                Paragraph.Name = "Paragraph"
                Paragraph.Parent = SectionAdd

                UICorner14.CornerRadius = UDim.new(0, 4)
                UICorner14.Parent = Paragraph

                local iconOffset = 10
                if ParagraphConfig.Icon then
                    local IconImg = Instance.new("ImageLabel")
                    IconImg.Size = UDim2.new(0, 20, 0, 20)
                    IconImg.Position = UDim2.new(0, 8, 0, 12)
                    IconImg.BackgroundTransparency = 1
                    IconImg.Name = "ParagraphIcon"
                    IconImg.Parent = Paragraph

                    if Icons and Icons[ParagraphConfig.Icon] then
                        IconImg.Image = Icons[ParagraphConfig.Icon]
                    else
                        IconImg.Image = ParagraphConfig.Icon
                    end

                    iconOffset = 30
                end

                ParagraphTitle.Font = Enum.Font.GothamBold
                ParagraphTitle.Text = ParagraphConfig.Title
                ParagraphTitle.TextColor3 = Color3.fromRGB(231, 231, 231)
                ParagraphTitle.TextSize = 13
                ParagraphTitle.TextXAlignment = Enum.TextXAlignment.Left
                ParagraphTitle.TextYAlignment = Enum.TextYAlignment.Top
                ParagraphTitle.TextTruncate = Enum.TextTruncate.AtEnd
                ParagraphTitle.BackgroundTransparency = 1
                ParagraphTitle.Position = UDim2.new(0, iconOffset, 0, 10)
                ParagraphTitle.Size = UDim2.new(1, -iconOffset - 10, 0, 14)
                ParagraphTitle.Name = "ParagraphTitle"
                ParagraphTitle.Parent = Paragraph

                ParagraphContent.Font = Enum.Font.Gotham
                ParagraphContent.Text = ParagraphConfig.Content
                ParagraphContent.TextColor3 = Color3.fromRGB(255, 255, 255)
                ParagraphContent.TextSize = 12
                ParagraphContent.TextXAlignment = Enum.TextXAlignment.Left
                ParagraphContent.TextYAlignment = Enum.TextYAlignment.Top
                ParagraphContent.BackgroundTransparency = 1
                ParagraphContent.Position = UDim2.new(0, iconOffset, 0, 25)
                ParagraphContent.Name = "ParagraphContent"
                ParagraphContent.TextWrapped = true
                ParagraphContent.RichText = true
                ParagraphContent.Parent = Paragraph

                ParagraphContent.Size = UDim2.new(1, -iconOffset - 12, 0, math.max(ParagraphContent.TextBounds.Y, 12))

                local ParagraphButton
                if ParagraphConfig.ButtonText then
                    ParagraphButton = Instance.new("TextButton")
                    ParagraphButton.Position = UDim2.new(0, 10, 0, 42)
                    ParagraphButton.Size = UDim2.new(1, -22, 0, 28)
                    ParagraphButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    ParagraphButton.BackgroundTransparency = 0.935
                    ParagraphButton.Font = Enum.Font.GothamBold
                    ParagraphButton.TextSize = 12
                    ParagraphButton.TextTransparency = 0.3
                    ParagraphButton.TextColor3 = Color3.fromRGB(255, 255, 255)
                    ParagraphButton.Text = ParagraphConfig.ButtonText
                    ParagraphButton.TextTruncate = Enum.TextTruncate.AtEnd
                    ParagraphButton.Parent = Paragraph

                    local btnCorner = Instance.new("UICorner")
                    btnCorner.CornerRadius = UDim.new(0, 6)
                    btnCorner.Parent = ParagraphButton

                    if ParagraphConfig.ButtonCallback then
                        ParagraphButton.MouseButton1Click:Connect(ParagraphConfig.ButtonCallback)
                    end
                end

                local paraSizePending = false
                local function applyParaSize()
                    local contentH = math.max(ParagraphContent.TextBounds.Y, 12)
                    if math.abs(ParagraphContent.Size.Y.Offset - contentH) > 1 then
                        ParagraphContent.Size = UDim2.new(1, -iconOffset - 12, 0, contentH)
                    end
                    local totalHeight = contentH + 34
                    if ParagraphButton then
                        ParagraphButton.Position = UDim2.new(0, 10, 0, contentH + 30)
                        totalHeight = totalHeight + ParagraphButton.Size.Y.Offset + 6
                    end
                    if math.abs(Paragraph.Size.Y.Offset - totalHeight) > 1 then
                        Paragraph.Size = UDim2.new(1, 0, 0, totalHeight)
                        if OpenSection or (mySectionData and mySectionData.ForceOpen) then
                            UpdateSizeSection(true)
                        end
                    end
                end

                local function UpdateSize()
                    if paraSizePending then return end
                    paraSizePending = true
                    task.defer(function()
                        paraSizePending = false
                        if Paragraph.Parent then
                            applyParaSize()
                        end
                    end)
                end

                applyParaSize()

                ParagraphContent:GetPropertyChangedSignal("TextBounds"):Connect(UpdateSize)
                ParagraphContent:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    local contentH = math.max(ParagraphContent.TextBounds.Y, 12)
                    if math.abs(ParagraphContent.Size.Y.Offset - contentH) > 1 then
                        UpdateSize()
                    end
                end)

                local pendingParaContent = nil
                local lastAppliedContent = ParagraphContent.Text
                local flushConn = nil

                function ParagraphFunc:SetContent(content)
                    content = content or "Content"
                    if lastAppliedContent == content then
                        pendingParaContent = nil
                        return
                    end
                    local parentScroll = getParentScroll()
                    local tabVisible = (not parentScroll or parentScroll.Visible) and DropShadowHolder.Visible
                    if not tabVisible then
                        pendingParaContent = content
                        if not flushConn and parentScroll then
                            flushConn = parentScroll:GetPropertyChangedSignal("Visible"):Connect(function()
                                if parentScroll.Visible and pendingParaContent ~= nil then
                                    local txt = pendingParaContent
                                    pendingParaContent = nil
                                    if lastAppliedContent ~= txt then
                                        lastAppliedContent = txt
                                        ParagraphContent.Text = txt
                                        UpdateSize()
                                    end
                                end
                            end)
                        end
                        return
                    end
                    pendingParaContent = nil
                    lastAppliedContent = content
                    ParagraphContent.Text = content
                    UpdateSize()
                end

                ParagraphFunc.Frame = Paragraph
                CountItem = CountItem + 1
                return ParagraphFunc
            end

            function Items:AddPanel(PanelConfig)
                PanelConfig = PanelConfig or {}
                PanelConfig.Title = PanelConfig.Title or "Title"
                PanelConfig.Content = PanelConfig.Content or ""
                PanelConfig.Placeholder = PanelConfig.Placeholder or nil
                PanelConfig.Default = PanelConfig.Default or ""
                PanelConfig.ButtonText = PanelConfig.Button or PanelConfig.ButtonText or "Confirm"
                PanelConfig.ButtonCallback = PanelConfig.Callback or PanelConfig.ButtonCallback or function() end
                PanelConfig.SubButtonText = PanelConfig.SubButton or PanelConfig.SubButtonText or nil
                PanelConfig.SubButtonCallback = PanelConfig.SubCallback or PanelConfig.SubButtonCallback or
                    function() end

                local configKey = "Panel_" .. PanelConfig.Title
                if ConfigData[configKey] ~= nil then
                    PanelConfig.Default = ConfigData[configKey]
                end

                local PanelFunc = { Value = PanelConfig.Default }

                local baseHeight = 64

                if PanelConfig.Placeholder then
                    baseHeight = baseHeight + 40
                end

                if PanelConfig.SubButtonText then
                    baseHeight = baseHeight + 40
                else
                    baseHeight = baseHeight + 36
                end

                local Panel = Instance.new("Frame")
                Panel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                Panel.BackgroundTransparency = 0.935
                Panel.Size = UDim2.new(1, 0, 0, baseHeight)
                Panel.LayoutOrder = CountItem
                Panel.Parent = SectionAdd

                local UICorner = Instance.new("UICorner")
                UICorner.CornerRadius = UDim.new(0, 4)
                UICorner.Parent = Panel

                local Title = Instance.new("TextLabel")
                Title.Font = Enum.Font.GothamBold
                Title.Text = PanelConfig.Title
                Title.TextSize = 13
                Title.TextColor3 = Color3.fromRGB(255, 255, 255)
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.BackgroundTransparency = 1
                Title.Position = UDim2.new(0, 10, 0, 10)
                Title.Size = UDim2.new(1, -20, 0, 13)
                Title.Parent = Panel

                local Content = Instance.new("TextLabel")
                Content.Font = Enum.Font.Gotham
                Content.Text = PanelConfig.Content
                Content.TextSize = 12
                Content.TextColor3 = Color3.fromRGB(255, 255, 255)
                Content.TextTransparency = 0
                Content.TextXAlignment = Enum.TextXAlignment.Left
                Content.BackgroundTransparency = 1
                Content.RichText = true
                Content.TextWrapped = true
                Content.Position = UDim2.new(0, 10, 0, 28)
                Content.Size = UDim2.new(1, -20, 0, 28)
                Content.Parent = Panel

                local InputBox
                if PanelConfig.Placeholder then
                    local InputFrame = Instance.new("Frame")
                    InputFrame.AnchorPoint = Vector2.new(0.5, 0)
                    InputFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    InputFrame.BackgroundTransparency = 0.95
                    InputFrame.Position = UDim2.new(0.5, 0, 0, 62)
                    InputFrame.Size = UDim2.new(1, -20, 0, 30)
                    InputFrame.Parent = Panel

                    local inputCorner = Instance.new("UICorner")
                    inputCorner.CornerRadius = UDim.new(0, 4)
                    inputCorner.Parent = InputFrame

                    InputBox = Instance.new("TextBox")
                    InputBox.Font = Enum.Font.GothamBold
                    InputBox.PlaceholderText = PanelConfig.Placeholder
                    InputBox.PlaceholderColor3 = Color3.fromRGB(120, 120, 120)
                    InputBox.Text = PanelConfig.Default
                    InputBox.TextSize = 11
                    InputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
                    InputBox.BackgroundTransparency = 1
                    InputBox.TextXAlignment = Enum.TextXAlignment.Left
                    InputBox.Size = UDim2.new(1, -10, 1, -6)
                    InputBox.Position = UDim2.new(0, 5, 0, 3)
                    InputBox.Parent = InputFrame
                end

                local yBtn = 0
                if PanelConfig.Placeholder then
                    yBtn = 102
                else
                    yBtn = 62
                end

                local ButtonMain = Instance.new("TextButton")
                ButtonMain.Font = Enum.Font.GothamBold
                ButtonMain.Text = PanelConfig.ButtonText
                ButtonMain.TextColor3 = Color3.fromRGB(255, 255, 255)
                ButtonMain.TextSize = 12
                ButtonMain.TextTransparency = 0.3
                ButtonMain.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                ButtonMain.BackgroundTransparency = 0.935
                ButtonMain.Size = PanelConfig.SubButtonText and UDim2.new(0.5, -12, 0, 30) or UDim2.new(1, -20, 0, 30)
                ButtonMain.Position = UDim2.new(0, 10, 0, yBtn)
                ButtonMain.Parent = Panel

                local btnCorner = Instance.new("UICorner")
                btnCorner.CornerRadius = UDim.new(0, 6)
                btnCorner.Parent = ButtonMain

                ButtonMain.MouseButton1Click:Connect(function()
                    PanelConfig.ButtonCallback(InputBox and InputBox.Text or "")
                end)

                if PanelConfig.SubButtonText then
                    local SubButton = Instance.new("TextButton")
                    SubButton.Font = Enum.Font.GothamBold
                    SubButton.Text = PanelConfig.SubButtonText
                    SubButton.TextColor3 = Color3.fromRGB(255, 255, 255)
                    SubButton.TextSize = 12
                    SubButton.TextTransparency = 0.3
                    SubButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    SubButton.BackgroundTransparency = 0.935
                    SubButton.Size = UDim2.new(0.5, -12, 0, 30)
                    SubButton.Position = UDim2.new(0.5, 2, 0, yBtn)
                    SubButton.Parent = Panel

                    local subCorner = Instance.new("UICorner")
                    subCorner.CornerRadius = UDim.new(0, 6)
                    subCorner.Parent = SubButton

                    SubButton.MouseButton1Click:Connect(function()
                        PanelConfig.SubButtonCallback(InputBox and InputBox.Text or "")
                    end)
                end

                if InputBox then
                    InputBox.FocusLost:Connect(function()
                        PanelFunc.Value = InputBox.Text
                        ConfigData[configKey] = InputBox.Text
                        SaveConfig()
                    end)
                end

                function PanelFunc:GetInput()
                    return InputBox and InputBox.Text or ""
                end

                CountItem = CountItem + 1
                return PanelFunc
            end

            function Items:AddButton(ButtonConfig)
                ButtonConfig = ButtonConfig or {}
                ButtonConfig.Title = ButtonConfig.Title or "Confirm"
                ButtonConfig.Callback = ButtonConfig.Callback or function() end
                ButtonConfig.SubTitle = ButtonConfig.SubTitle or nil
                ButtonConfig.SubCallback = ButtonConfig.SubCallback or function() end

                local Button = Instance.new("Frame")
                table.insert(mySectionData.Items, { Frame = Button, Title = ButtonConfig.Title })
                Button.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
                Button.BackgroundTransparency = 1
                Button.Size = UDim2.new(1, 0, 0, 40)
                Button.LayoutOrder = CountItem
                Button.Parent = SectionAdd

                local UICorner = Instance.new("UICorner")
                UICorner.CornerRadius = UDim.new(0, 4)
                UICorner.Parent = Button

                -- Konfigurasi Animasi
                local tweenInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

                -- MAIN BUTTON
                local MainButton = Instance.new("TextButton")
                MainButton.Font = Enum.Font.GothamBold
                MainButton.Text = ButtonConfig.Title
                MainButton.TextTruncate = Enum.TextTruncate.AtEnd
                MainButton.TextSize = 12
                MainButton.TextColor3 = Color3.fromRGB(255, 255, 255)
                MainButton.TextTransparency = 0.15
                MainButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                MainButton.BackgroundTransparency = 0.92
                MainButton.AutoButtonColor = false
                MainButton.TextXAlignment = ButtonConfig.SubTitle and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left

                local ButtonIcon = Instance.new("ImageLabel")
                ButtonIcon.Name = "Icon"
                ButtonIcon.Parent = Button
                ButtonIcon.Size = UDim2.new(0, 16, 0, 16)
                ButtonIcon.Position = UDim2.new(1, -10, 0.5, 0)
                ButtonIcon.AnchorPoint = Vector2.new(1, 0.5)
                ButtonIcon.ZIndex = MainButton.ZIndex + 1
                ButtonIcon.BackgroundTransparency = 1
                ButtonIcon.Image = "rbxassetid://90520342625816"
                ButtonIcon.ImageColor3 = Color3.fromRGB(255, 255, 255)
                ButtonIcon.ImageTransparency = 0.3
                ButtonIcon.ScaleType = Enum.ScaleType.Fit
                ButtonIcon.Visible = (ButtonConfig.SubTitle == nil)

                local mainNormalSize = ButtonConfig.SubTitle and UDim2.new(0.5, -4, 1, -8) or UDim2.new(1, 0, 1, 0)
                local mainShrinkSize = UDim2.new(mainNormalSize.X.Scale, mainNormalSize.X.Offset - 4, mainNormalSize.Y.Scale, mainNormalSize.Y.Offset - 4)

                MainButton.Size = mainNormalSize
                MainButton.AnchorPoint = Vector2.new(0, 0)
                MainButton.Position = ButtonConfig.SubTitle and UDim2.new(0, 0, 0, 4) or UDim2.new(0, 0, 0, 0)
                MainButton.Parent = Button

                local mainCorner = Instance.new("UICorner")
                mainCorner.CornerRadius = UDim.new(0, 4)
                mainCorner.Parent = MainButton

                if not ButtonConfig.SubTitle then
                    local btnPad = Instance.new("UIPadding")
                    btnPad.PaddingLeft = UDim.new(0, 12)
                    btnPad.PaddingRight = UDim.new(0, 32)
                    btnPad.Parent = MainButton
                end

                -- Efek Animasi Main Button
                MainButton.MouseButton1Down:Connect(function()
                    TweenService:Create(MainButton, tweenInfo, {Size = mainShrinkSize}):Play()
                end)
                MainButton.MouseButton1Up:Connect(function()
                    TweenService:Create(MainButton, tweenInfo, {Size = mainNormalSize}):Play()
                end)
                MainButton.MouseLeave:Connect(function()
                    TweenService:Create(MainButton, tweenInfo, {Size = mainNormalSize}):Play()
                end)

                MainButton.MouseButton1Click:Connect(ButtonConfig.Callback)

                -- SUB BUTTON
                if ButtonConfig.SubTitle then
                    local SubButton = Instance.new("TextButton")
                    SubButton.Font = Enum.Font.GothamBold
                    SubButton.Text = ButtonConfig.SubTitle
                    SubButton.TextTruncate = Enum.TextTruncate.AtEnd
                    SubButton.TextSize = 12
                    SubButton.TextTransparency = 0.2
                    SubButton.TextColor3 = Color3.fromRGB(255, 255, 255)
                    SubButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    SubButton.BackgroundTransparency = 0.92
                    SubButton.AutoButtonColor = false

                    local subNormalSize = UDim2.new(0.5, -4, 1, -8)
                    local subShrinkSize = UDim2.new(subNormalSize.X.Scale, subNormalSize.X.Offset - 4, subNormalSize.Y.Scale, subNormalSize.Y.Offset - 4)

                    SubButton.Size = subNormalSize
                    SubButton.Position = UDim2.new(0.5, 4, 0, 4)
                    SubButton.Parent = Button

                    local subCorner = Instance.new("UICorner")
                    subCorner.CornerRadius = UDim.new(0, 4)
                    subCorner.Parent = SubButton

                    -- Efek Animasi Sub Button
                    SubButton.MouseButton1Down:Connect(function()
                        TweenService:Create(SubButton, tweenInfo, {Size = subShrinkSize}):Play()
                    end)
                    SubButton.MouseButton1Up:Connect(function()
                        TweenService:Create(SubButton, tweenInfo, {Size = subNormalSize}):Play()
                    end)
                    SubButton.MouseLeave:Connect(function()
                        TweenService:Create(SubButton, tweenInfo, {Size = subNormalSize}):Play()
                    end)

                    SubButton.MouseButton1Click:Connect(ButtonConfig.SubCallback)
                end

                CountItem = CountItem + 1
            end

            function Items:AddToggle(ToggleConfig)
                local ToggleConfig = ToggleConfig or {}
                ToggleConfig.Title = ToggleConfig.Title or "Title"
                ToggleConfig.Title2 = ToggleConfig.Title2 or ""
                ToggleConfig.Content = ToggleConfig.Content or ""
                ToggleConfig.Default = ToggleConfig.Default or false
                ToggleConfig.Callback = ToggleConfig.Callback or function() end

                local configKey = "Toggle_" .. ToggleConfig.Title
                if ConfigData[configKey] ~= nil then
                    ToggleConfig.Default = ConfigData[configKey]
                end

                local ToggleFunc = { Value = ToggleConfig.Default }

                local Toggle = Instance.new("Frame")
                table.insert(mySectionData.Items, { Frame = Toggle, Title = ToggleConfig.Title })
                local UICorner20 = Instance.new("UICorner")
                local ToggleTitle = Instance.new("TextLabel")
                local ToggleContent = Instance.new("TextLabel")
                local ToggleButton = Instance.new("TextButton")
                local FeatureFrame2 = Instance.new("Frame")
                local UICorner22 = Instance.new("UICorner")
                local UIStroke8 = Instance.new("UIStroke")
                local ToggleCircle = Instance.new("Frame")
                local UICorner23 = Instance.new("UICorner")

                Toggle.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
                Toggle.BackgroundTransparency = 0.2
                Toggle.BorderSizePixel = 0
                Toggle.LayoutOrder = CountItem
                Toggle.Name = "Toggle"
                Toggle.Parent = SectionAdd

                UICorner20.CornerRadius = UDim.new(0, 4)
                UICorner20.Parent = Toggle

                local TextCol = Instance.new("Frame")
                TextCol.Name = "TextCol"
                TextCol.BackgroundTransparency = 1
                TextCol.Position = UDim2.new(0, 10, 0, 8)
                TextCol.Size = UDim2.new(1, -58, 0, 0)
                TextCol.AutomaticSize = Enum.AutomaticSize.Y
                TextCol.Parent = Toggle

                local TextLayout = Instance.new("UIListLayout")
                TextLayout.Padding = UDim.new(0, 2)
                TextLayout.SortOrder = Enum.SortOrder.LayoutOrder
                TextLayout.Parent = TextCol

                ToggleTitle.Font = Enum.Font.GothamBold
                ToggleTitle.Text = ToggleConfig.Title
                ToggleTitle.TextSize = 12
                ToggleTitle.TextColor3 = Color3.fromRGB(231, 231, 231)
                ToggleTitle.TextXAlignment = Enum.TextXAlignment.Left
                ToggleTitle.TextYAlignment = Enum.TextYAlignment.Top
                ToggleTitle.TextWrapped = true
                ToggleTitle.BackgroundTransparency = 1
                ToggleTitle.Size = UDim2.new(1, 0, 0, 0)
                ToggleTitle.AutomaticSize = Enum.AutomaticSize.Y
                ToggleTitle.LayoutOrder = 1
                ToggleTitle.Name = "ToggleTitle"
                ToggleTitle.Parent = TextCol

                local ToggleTitle2 = Instance.new("TextLabel")
                ToggleTitle2.Font = Enum.Font.GothamBold
                ToggleTitle2.Text = ToggleConfig.Title2
                ToggleTitle2.TextSize = 11
                ToggleTitle2.TextColor3 = Color3.fromRGB(231, 231, 231)
                ToggleTitle2.TextXAlignment = Enum.TextXAlignment.Left
                ToggleTitle2.TextYAlignment = Enum.TextYAlignment.Top
                ToggleTitle2.TextWrapped = true
                ToggleTitle2.BackgroundTransparency = 1
                ToggleTitle2.Size = UDim2.new(1, 0, 0, 0)
                ToggleTitle2.AutomaticSize = Enum.AutomaticSize.Y
                ToggleTitle2.LayoutOrder = 2
                ToggleTitle2.Visible = (ToggleConfig.Title2 ~= "")
                ToggleTitle2.Name = "ToggleTitle2"
                ToggleTitle2.Parent = TextCol

                ToggleContent.Font = Enum.Font.Gotham
                ToggleContent.Text = ToggleConfig.Content
                ToggleContent.TextColor3 = Color3.fromRGB(255, 255, 255)
                ToggleContent.TextSize = 11
                ToggleContent.TextTransparency = 0.45
                ToggleContent.TextXAlignment = Enum.TextXAlignment.Left
                ToggleContent.TextYAlignment = Enum.TextYAlignment.Top
                ToggleContent.TextWrapped = true
                ToggleContent.BackgroundTransparency = 1
                ToggleContent.Size = UDim2.new(1, 0, 0, 0)
                ToggleContent.AutomaticSize = Enum.AutomaticSize.Y
                ToggleContent.LayoutOrder = 3
                ToggleContent.Visible = (ToggleConfig.Content ~= "")
                ToggleContent.Name = "ToggleContent"
                ToggleContent.Parent = TextCol

                local function updateToggleSize()
                    local h = math.max(TextLayout.AbsoluteContentSize.Y + 16, 36)
                    Toggle.Size = UDim2.new(1, 0, 0, h)
                end
                updateToggleSize()
                TextLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateToggleSize)

                ToggleButton.Font = Enum.Font.SourceSans
                ToggleButton.Text = ""
                ToggleButton.BackgroundTransparency = 1
                ToggleButton.Size = UDim2.new(1, 0, 1, 0)
                ToggleButton.Name = "ToggleButton"
                ToggleButton.Parent = Toggle

                FeatureFrame2.AnchorPoint = Vector2.new(1, 0.5)
                FeatureFrame2.BackgroundTransparency = 0.92
                FeatureFrame2.BorderSizePixel = 0
                FeatureFrame2.Position = UDim2.new(1, -15, 0.5, 0)
                FeatureFrame2.Size = UDim2.new(0, 30, 0, 15)
                FeatureFrame2.Name = "FeatureFrame"
                FeatureFrame2.Parent = Toggle

                UICorner22.Parent = FeatureFrame2

                UIStroke8.Color = Color3.fromRGB(255, 255, 255)
                UIStroke8.Thickness = 2
                UIStroke8.Transparency = 0.9
                UIStroke8.Parent = FeatureFrame2

                ToggleCircle.BackgroundColor3 = Color3.fromRGB(230, 230, 230)
                ToggleCircle.BorderSizePixel = 0
                ToggleCircle.Size = UDim2.new(0, 14, 0, 14)
                ToggleCircle.Name = "ToggleCircle"
                ToggleCircle.Parent = FeatureFrame2

                UICorner23.CornerRadius = UDim.new(0, 15)
                UICorner23.Parent = ToggleCircle

                ToggleButton.Activated:Connect(function()
                    --print("[DEBUG UI] Tombol DIKLIK! Judul:", ToggleConfig.Title, "Tab Aktif:", CurrentTabName, "Status Lama:", ToggleFunc.Value)
                    ToggleFunc.Value = not ToggleFunc.Value
                    ToggleFunc:Set(ToggleFunc.Value)
                end)

                function ToggleFunc:Set(Value, ignoreSave)
                    --print("[DEBUG UI] ToggleFunc:Set dipicu! Judul:", ToggleConfig.Title, "Value baru:", Value, "Tab Aktif:", CurrentTabName)
                    ToggleFunc.Value = Value
                    if typeof(ToggleConfig.Callback) == "function" then
                        local ok, err = pcall(function()
                            ToggleConfig.Callback(Value)
                        end)
                        if not ok then warn("Toggle Callback error:", err) end
                    end
                    ConfigData[configKey] = Value
                    if not ignoreSave then
                        SaveConfig()
                    end
                    if Value then
                        TweenService:Create(ToggleTitle, TweenInfo.new(0.2), { TextColor3 = GuiConfig.Color }):Play()
                        TweenService:Create(ToggleCircle, TweenInfo.new(0.2), { Position = UDim2.new(0, 15, 0, 0), BackgroundColor3 = Color3.fromRGB(20, 28, 40) })
                            :Play()
                        TweenService:Create(UIStroke8, TweenInfo.new(0.2), { Color = GuiConfig.Color, Transparency = 0 })
                            :Play()
                        TweenService:Create(FeatureFrame2, TweenInfo.new(0.2),
                            { BackgroundColor3 = GuiConfig.Color, BackgroundTransparency = 0 }):Play()
                    else
                        TweenService:Create(ToggleTitle, TweenInfo.new(0.2),
                            { TextColor3 = Color3.fromRGB(230, 230, 230) }):Play()
                        TweenService:Create(ToggleCircle, TweenInfo.new(0.2), { Position = UDim2.new(0, 0, 0, 0), BackgroundColor3 = Color3.fromRGB(230, 230, 230) }):Play()
                        TweenService:Create(UIStroke8, TweenInfo.new(0.2),
                            { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.9 }):Play()
                        TweenService:Create(FeatureFrame2, TweenInfo.new(0.2),
                            { BackgroundColor3 = Color3.fromRGB(255, 255, 255), BackgroundTransparency = 0.92 }):Play()
                    end
                end

                ToggleFunc:Set(ToggleFunc.Value, true)
                CountItem = CountItem + 1
                Elements[configKey] = ToggleFunc
                return ToggleFunc
            end

            function Items:AddSlider(SliderConfig)
                local SliderConfig = SliderConfig or {}
                SliderConfig.Title = SliderConfig.Title or "Slider"
                SliderConfig.Content = SliderConfig.Content or ""
                SliderConfig.Increment = SliderConfig.Increment or 1
                SliderConfig.Min = SliderConfig.Min or 0
                SliderConfig.Max = SliderConfig.Max or 100
                SliderConfig.Default = SliderConfig.Default or 50
                SliderConfig.Callback = SliderConfig.Callback or function() end

                local configKey = "Slider_" .. SliderConfig.Title
                if ConfigData[configKey] ~= nil then
                    SliderConfig.Default = ConfigData[configKey]
                end

                local SliderFunc = { Value = SliderConfig.Default }

                local Slider = Instance.new("Frame");
                table.insert(mySectionData.Items, { Frame = Slider, Title = SliderConfig.Title })
                local UICorner15 = Instance.new("UICorner");
                local SliderTitle = Instance.new("TextLabel");
                local SliderContent = Instance.new("TextLabel");
                local SliderInput = Instance.new("Frame");
                local UICorner16 = Instance.new("UICorner");
                local TextBox = Instance.new("TextBox");
                local SliderFrame = Instance.new("Frame");
                local UICorner17 = Instance.new("UICorner");
                local SliderDraggable = Instance.new("Frame");
                local UICorner18 = Instance.new("UICorner");
                local UIStroke5 = Instance.new("UIStroke");
                local SliderCircle = Instance.new("Frame");
                local UICorner19 = Instance.new("UICorner");
                local UIStroke6 = Instance.new("UIStroke");
                local UIStroke7 = Instance.new("UIStroke");

                Slider.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
                Slider.BackgroundTransparency = 0.2
                Slider.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Slider.BorderSizePixel = 0
                Slider.LayoutOrder = CountItem
                Slider.Size = UDim2.new(1, 0, 0, 46)
                Slider.Name = "Slider"
                Slider.Parent = SectionAdd

                UICorner15.CornerRadius = UDim.new(0, 4)
                UICorner15.Parent = Slider

                SliderTitle.Font = Enum.Font.GothamBold
                SliderTitle.Text = SliderConfig.Title
                SliderTitle.TextColor3 = Color3.fromRGB(230.77499270439148, 230.77499270439148, 230.77499270439148)
                SliderTitle.TextSize = 12
                SliderTitle.TextXAlignment = Enum.TextXAlignment.Left
                SliderTitle.TextYAlignment = Enum.TextYAlignment.Top
                SliderTitle.TextTruncate = Enum.TextTruncate.AtEnd
                SliderTitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                SliderTitle.BackgroundTransparency = 0.9990000128746033
                SliderTitle.BorderColor3 = Color3.fromRGB(0, 0, 0)
                SliderTitle.BorderSizePixel = 0
                SliderTitle.Position = UDim2.new(0, 10, 0, 8)
                SliderTitle.Size = UDim2.new(1, -58, 0, 15)
                SliderTitle.Name = "SliderTitle"
                SliderTitle.Parent = Slider

                SliderContent.Font = Enum.Font.Gotham
                SliderContent.Text = SliderConfig.Content
                SliderContent.TextColor3 = Color3.fromRGB(255, 255, 255)
                SliderContent.TextSize = 11
                SliderContent.TextTransparency = 0.45
                SliderContent.TextXAlignment = Enum.TextXAlignment.Left
                SliderContent.TextYAlignment = Enum.TextYAlignment.Top
                SliderContent.TextWrapped = true
                SliderContent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                SliderContent.BackgroundTransparency = 0.9990000128746033
                SliderContent.BorderColor3 = Color3.fromRGB(0, 0, 0)
                SliderContent.BorderSizePixel = 0
                SliderContent.Position = UDim2.new(0, 10, 0, 44)
                SliderContent.Size = UDim2.new(1, -20, 0, 0)
                SliderContent.Visible = (SliderConfig.Content ~= "")
                SliderContent.Name = "SliderContent"
                SliderContent.Parent = Slider

                local function updateSliderLayout()
                    if SliderConfig.Content ~= "" then
                        local ch = math.max(SliderContent.TextBounds.Y, 12)
                        SliderContent.Size = UDim2.new(1, -20, 0, ch)
                        Slider.Size = UDim2.new(1, 0, 0, 50 + ch)
                    else
                        Slider.Size = UDim2.new(1, 0, 0, 46)
                    end
                end
                updateSliderLayout()
                SliderContent:GetPropertyChangedSignal("TextBounds"):Connect(updateSliderLayout)

                SliderInput.AnchorPoint = Vector2.new(1, 0)
                SliderInput.BackgroundColor3 = GuiConfig.Color
                SliderInput.BorderColor3 = Color3.fromRGB(0, 0, 0)
                SliderInput.BackgroundTransparency = 1
                SliderInput.BorderSizePixel = 0
                SliderInput.Position = UDim2.new(1, -10, 0, 6)
                SliderInput.Size = UDim2.new(0, 38, 0, 18)
                SliderInput.Name = "SliderInput"
                SliderInput.Parent = Slider

                UICorner16.CornerRadius = UDim.new(0, 2)
                UICorner16.Parent = SliderInput

                TextBox.Font = Enum.Font.GothamBold
                TextBox.Text = "90"
                TextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
                TextBox.TextSize = 13
                TextBox.TextWrapped = true
                TextBox.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                TextBox.BackgroundTransparency = 0.9990000128746033
                TextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
                TextBox.BorderSizePixel = 0
                TextBox.Position = UDim2.new(0, -1, 0, 0)
                TextBox.Size = UDim2.new(1, 0, 1, 0)
                TextBox.Parent = SliderInput

                SliderFrame.AnchorPoint = Vector2.new(0, 0.5)
                SliderFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                SliderFrame.BackgroundTransparency = 0.800000011920929
                SliderFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                SliderFrame.BorderSizePixel = 0
                SliderFrame.Position = UDim2.new(0, 10, 0, 34)
                SliderFrame.Size = UDim2.new(1, -20, 0, 4)
                SliderFrame.Name = "SliderFrame"
                SliderFrame.Parent = Slider

                UICorner17.Parent = SliderFrame

                SliderDraggable.AnchorPoint = Vector2.new(0, 0.5)
                SliderDraggable.BackgroundColor3 = GuiConfig.Color
                SliderDraggable.BorderColor3 = Color3.fromRGB(0, 0, 0)
                SliderDraggable.BorderSizePixel = 0
                SliderDraggable.Position = UDim2.new(0, 0, 0.5, 0)
                SliderDraggable.Size = UDim2.new(0.899999976, 0, 0, 1)
                SliderDraggable.Name = "SliderDraggable"
                SliderDraggable.Parent = SliderFrame

                UICorner18.Parent = SliderDraggable

                SliderCircle.AnchorPoint = Vector2.new(1, 0.5)
                SliderCircle.BackgroundColor3 = GuiConfig.Color
                SliderCircle.BorderColor3 = Color3.fromRGB(0, 0, 0)
                SliderCircle.BorderSizePixel = 0
                SliderCircle.Position = UDim2.new(1, 4, 0.5, 0)
                SliderCircle.Size = UDim2.new(0, 8, 0, 8)
                SliderCircle.Name = "SliderCircle"
                SliderCircle.Parent = SliderDraggable

                UICorner19.Parent = SliderCircle

                UIStroke6.Color = GuiConfig.Color
                UIStroke6.Parent = SliderCircle

                local Dragging = false
                local function Round(Number, Factor)
                    local Result = math.floor(Number / Factor + (math.sign(Number) * 0.5)) * Factor
                    if Result < 0 then
                        Result = Result + Factor
                    end
                    return Result
                end
                function SliderFunc:Set(Value, ignoreAnim, ignoreSave)
                    if ignoreSave == nil then
                        ignoreSave = ignoreAnim
                    end
                    Value = math.clamp(Round(Value, SliderConfig.Increment), SliderConfig.Min, SliderConfig.Max)
                    SliderFunc.Value = Value
                    TextBox.Text = tostring(Value)
                    
                    local targetScale = (Value - SliderConfig.Min) / (SliderConfig.Max - SliderConfig.Min)
                    if ignoreAnim then
                        SliderDraggable.Size = UDim2.fromScale(targetScale, 1)
                    else
                        TweenService:Create(
                            SliderDraggable,
                            TweenInfo.new(0.3, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                            { Size = UDim2.fromScale(targetScale, 1) }
                        ):Play()
                    end

                    SliderConfig.Callback(Value)
                    ConfigData[configKey] = Value
                    if not ignoreSave then
                        SaveConfig()
                    end
                end

                SliderFrame.InputBegan:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        Dragging = true
                        TweenService:Create(
                            SliderCircle,
                            TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                            { Size = UDim2.new(0, 14, 0, 14) }
                        ):Play()
                        local SizeScale = math.clamp(
                            (Input.Position.X - SliderFrame.AbsolutePosition.X) / SliderFrame.AbsoluteSize.X,
                            0,
                            1
                        )
                        SliderFunc:Set(SliderConfig.Min + ((SliderConfig.Max - SliderConfig.Min) * SizeScale))
                    end
                end)

                SliderFrame.InputEnded:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        Dragging = false
                        SliderConfig.Callback(SliderFunc.Value)
                        TweenService:Create(
                            SliderCircle,
                            TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                            { Size = UDim2.new(0, 8, 0, 8) }
                        ):Play()
                    end
                end)

                UserInputService.InputChanged:Connect(function(Input)
                    if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
                        local SizeScale = math.clamp(
                            (Input.Position.X - SliderFrame.AbsolutePosition.X) / SliderFrame.AbsoluteSize.X,
                            0,
                            1
                        )
                        SliderFunc:Set(SliderConfig.Min + ((SliderConfig.Max - SliderConfig.Min) * SizeScale))
                    end
                end)

                TextBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local Valid = TextBox.Text:gsub("[^%d]", "")
                    if Valid ~= "" then
                        local ValidNumber = math.clamp(tonumber(Valid), SliderConfig.Min, SliderConfig.Max)
                        SliderFunc:Set(ValidNumber)
                    else
                        SliderFunc:Set(SliderConfig.Min)
                    end
                end)
                SliderFunc:Set(SliderConfig.Default, true)
                CountItem = CountItem + 1
                Elements[configKey] = SliderFunc
                return SliderFunc
            end

            function Items:AddInput(InputConfig)
                local InputConfig = InputConfig or {}
                InputConfig.Title = InputConfig.Title or "Title"
                InputConfig.Content = InputConfig.Content or ""
                InputConfig.Callback = InputConfig.Callback or function() end
                InputConfig.Default = InputConfig.Default or ""

                local configKey = "Input_" .. InputConfig.Title
                if ConfigData[configKey] ~= nil then
                    InputConfig.Default = ConfigData[configKey]
                end

                local InputFunc = { Value = InputConfig.Default }

                local Input = Instance.new("Frame");
                table.insert(mySectionData.Items, { Frame = Input, Title = InputConfig.Title })
                local UICorner12 = Instance.new("UICorner");
                local InputTitle = Instance.new("TextLabel");
                local InputContent = Instance.new("TextLabel");
                local InputFrame = Instance.new("Frame");
                local UICorner13 = Instance.new("UICorner");
                local InputTextBox = Instance.new("TextBox");

                Input.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
                Input.BackgroundTransparency = 0.2
                Input.BorderColor3 = Color3.fromRGB(0, 0, 0)
                Input.BorderSizePixel = 0
                Input.LayoutOrder = CountItem
                Input.Size = UDim2.new(1, 0, 0, 46)
                Input.Name = "Input"
                Input.Parent = SectionAdd

                UICorner12.CornerRadius = UDim.new(0, 4)
                UICorner12.Parent = Input

                InputTitle.Font = Enum.Font.GothamBold
                InputTitle.Text = InputConfig.Title or "TextBox"
                InputTitle.TextColor3 = Color3.fromRGB(230.77499270439148, 230.77499270439148, 230.77499270439148)
                InputTitle.TextSize = 12
                InputTitle.TextXAlignment = Enum.TextXAlignment.Left
                InputTitle.TextYAlignment = Enum.TextYAlignment.Top
                InputTitle.TextTruncate = Enum.TextTruncate.AtEnd
                InputTitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                InputTitle.BackgroundTransparency = 0.9990000128746033
                InputTitle.BorderColor3 = Color3.fromRGB(0, 0, 0)
                InputTitle.BorderSizePixel = 0
                InputTitle.Position = UDim2.new(0, 10, 0, 8)
                InputTitle.Size = UDim2.new(1, -20, 0, 15)
                InputTitle.Name = "InputTitle"
                InputTitle.Parent = Input

                local hasInputContent = InputConfig.Content and InputConfig.Content ~= ""
                InputContent.Font = Enum.Font.Gotham
                InputContent.Text = InputConfig.Content or ""
                InputContent.TextColor3 = Color3.fromRGB(255, 255, 255)
                InputContent.TextSize = 11
                InputContent.TextTransparency = 0.45
                InputContent.TextWrapped = true
                InputContent.TextXAlignment = Enum.TextXAlignment.Left
                InputContent.TextYAlignment = Enum.TextYAlignment.Top
                InputContent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                InputContent.BackgroundTransparency = 0.9990000128746033
                InputContent.BorderColor3 = Color3.fromRGB(0, 0, 0)
                InputContent.BorderSizePixel = 0
                InputContent.Position = UDim2.new(0, 10, 0, 24)
                InputContent.Size = UDim2.new(1, -20, 0, 0)
                InputContent.Visible = hasInputContent
                InputContent.Name = "InputContent"
                InputContent.Parent = Input

                InputFrame.AnchorPoint = Vector2.new(0, 0)
                InputFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                InputFrame.BackgroundTransparency = 0.92
                InputFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
                InputFrame.BorderSizePixel = 0
                InputFrame.ClipsDescendants = true
                InputFrame.Position = UDim2.new(0, 10, 0, 27)
                InputFrame.Size = UDim2.new(1, -20, 0, 26)
                InputFrame.Name = "InputFrame"
                InputFrame.Parent = Input

                local function updateInputLayout()
                    if hasInputContent then
                        local ch = math.max(InputContent.TextBounds.Y, 12)
                        InputContent.Size = UDim2.new(1, -20, 0, ch)
                        local yOff = 28 + ch
                        InputFrame.Position = UDim2.new(0, 10, 0, yOff)
                        Input.Size = UDim2.new(1, 0, 0, yOff + 33)
                    else
                        InputFrame.Position = UDim2.new(0, 10, 0, 27)
                        Input.Size = UDim2.new(1, 0, 0, 60)
                    end
                end
                updateInputLayout()
                InputContent:GetPropertyChangedSignal("TextBounds"):Connect(updateInputLayout)

                UICorner13.CornerRadius = UDim.new(0, 4)
                UICorner13.Parent = InputFrame

                InputTextBox.CursorPosition = -1
                InputTextBox.Font = Enum.Font.GothamBold
                InputTextBox.PlaceholderColor3 = Color3.fromRGB(120.00000044703484, 120.00000044703484,
                    120.00000044703484)
                InputTextBox.PlaceholderText = "Input Here"
                InputTextBox.Text = InputConfig.Default
                InputTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
                InputTextBox.TextSize = 12
                InputTextBox.TextXAlignment = Enum.TextXAlignment.Left
                InputTextBox.AnchorPoint = Vector2.new(0, 0.5)
                InputTextBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                InputTextBox.BackgroundTransparency = 0.9990000128746033
                InputTextBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
                InputTextBox.BorderSizePixel = 0
                InputTextBox.Position = UDim2.new(0, 5, 0.5, 0)
                InputTextBox.Size = UDim2.new(1, -10, 1, -8)
                InputTextBox.Name = "InputTextBox"
                InputTextBox.Parent = InputFrame
                function InputFunc:Set(Value, ignoreSave)
                    InputTextBox.Text = Value
                    InputFunc.Value = Value
                    InputConfig.Callback(Value)
                    ConfigData[configKey] = Value
                    if not ignoreSave then
                        SaveConfig()
                    end
                end

                InputFunc:Set(InputFunc.Value, true)

                InputTextBox.FocusLost:Connect(function()
                    InputFunc:Set(InputTextBox.Text)
                end)
                CountItem = CountItem + 1
                Elements[configKey] = InputFunc
                return InputFunc
            end
            
            function Items:AddDropdown(DropdownConfig)
                local DropdownConfig = DropdownConfig or {}
                DropdownConfig.Title = DropdownConfig.Title or "Title"
                DropdownConfig.Content = DropdownConfig.Content or ""
                DropdownConfig.Multi = DropdownConfig.Multi or false
                DropdownConfig.Options = DropdownConfig.Options or {}
                DropdownConfig.Default = DropdownConfig.Default or (DropdownConfig.Multi and {} or nil)
                DropdownConfig.Callback = DropdownConfig.Callback or function() end

                local configKey = "Dropdown_" .. DropdownConfig.Title
                if ConfigData[configKey] ~= nil then
                    DropdownConfig.Default = ConfigData[configKey]
                end

                local DropdownFunc = { Value = DropdownConfig.Default, Options = DropdownConfig.Options }

                local Dropdown = Instance.new("Frame")
                table.insert(mySectionData.Items, { Frame = Dropdown, Title = DropdownConfig.Title })
                local DropdownButton = Instance.new("TextButton")
                local UICorner10 = Instance.new("UICorner")
                local DropdownTitle = Instance.new("TextLabel")
                local DropdownContent = Instance.new("TextLabel")
                local SelectOptionsFrame = Instance.new("Frame")
                local UICorner11 = Instance.new("UICorner")
                local OptionSelecting = Instance.new("TextLabel")
                local OptionImg = Instance.new("ImageLabel")

                Dropdown.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
                Dropdown.BackgroundTransparency = 0.2
                Dropdown.BorderSizePixel = 0
                Dropdown.LayoutOrder = CountItem
                Dropdown.Size = UDim2.new(1, 0, 0, 60)
                Dropdown.Name = "Dropdown"
                Dropdown.Parent = SectionAdd

                DropdownButton.Text = ""
                DropdownButton.BackgroundTransparency = 1
                DropdownButton.Size = UDim2.new(1, 0, 1, 0)
                DropdownButton.Name = "ToggleButton"
                DropdownButton.Parent = Dropdown

                UICorner10.CornerRadius = UDim.new(0, 4)
                UICorner10.Parent = Dropdown

                DropdownTitle.Font = Enum.Font.GothamBold
                DropdownTitle.Text = DropdownConfig.Title
                DropdownTitle.TextColor3 = Color3.fromRGB(230, 230, 230)
                DropdownTitle.TextSize = 12
                DropdownTitle.TextXAlignment = Enum.TextXAlignment.Left
                DropdownTitle.TextTruncate = Enum.TextTruncate.AtEnd
                DropdownTitle.BackgroundTransparency = 1
                DropdownTitle.Position = UDim2.new(0, 10, 0, 8)
                DropdownTitle.Size = UDim2.new(1, -20, 0, 15)
                DropdownTitle.Name = "DropdownTitle"
                DropdownTitle.Parent = Dropdown

                DropdownContent.Font = Enum.Font.Gotham
                DropdownContent.Text = DropdownConfig.Content
                DropdownContent.TextColor3 = Color3.fromRGB(255, 255, 255)
                DropdownContent.TextSize = 11
                DropdownContent.TextTransparency = 0.45
                DropdownContent.TextWrapped = true
                DropdownContent.TextXAlignment = Enum.TextXAlignment.Left
                DropdownContent.BackgroundTransparency = 1
                DropdownContent.Visible = false
                DropdownContent.Position = UDim2.new(0, 10, 0, 56)
                DropdownContent.Size = UDim2.new(1, -20, 0, 14)
                DropdownContent.Name = "DropdownContent"
                DropdownContent.Parent = Dropdown

                SelectOptionsFrame.AnchorPoint = Vector2.new(0, 0)
                SelectOptionsFrame.BackgroundTransparency = 0.92
                SelectOptionsFrame.Position = UDim2.new(0, 10, 0, 27)
                SelectOptionsFrame.Size = UDim2.new(1, -20, 0, 26)
                SelectOptionsFrame.Name = "SelectOptionsFrame"
                SelectOptionsFrame.LayoutOrder = CountDropdown
                SelectOptionsFrame.Parent = Dropdown

                UICorner11.CornerRadius = UDim.new(0, 4)
                UICorner11.Parent = SelectOptionsFrame

                OptionSelecting.Font = Enum.Font.GothamBold
                OptionSelecting.Text = DropdownConfig.Multi and "Select Options" or "Select Option"
                OptionSelecting.TextColor3 = Color3.fromRGB(255, 255, 255)
                OptionSelecting.TextSize = 12
                OptionSelecting.TextTransparency = 0.6
                OptionSelecting.TextXAlignment = Enum.TextXAlignment.Left
                OptionSelecting.AnchorPoint = Vector2.new(0, 0.5)
                OptionSelecting.BackgroundTransparency = 1
                OptionSelecting.Position = UDim2.new(0, 5, 0.5, 0)
                OptionSelecting.Size = UDim2.new(1, -30, 1, -8)
                OptionSelecting.Name = "OptionSelecting"
                OptionSelecting.Parent = SelectOptionsFrame

                OptionImg.Image = "rbxassetid://16851841101"
                OptionImg.ImageColor3 = Color3.fromRGB(230, 230, 230)
                OptionImg.AnchorPoint = Vector2.new(1, 0.5)
                OptionImg.BackgroundTransparency = 1
                OptionImg.Position = UDim2.new(1, 0, 0.5, 0)
                OptionImg.Size = UDim2.new(0, 25, 0, 25)
                OptionImg.Name = "OptionImg"
                OptionImg.Parent = SelectOptionsFrame

                local DropdownContainer = Instance.new("Frame")
                DropdownContainer.Size = UDim2.new(1, 0, 1, 0)
                DropdownContainer.BackgroundTransparency = 1
                DropdownContainer.Parent = DropdownFolder

                local SearchBox = Instance.new("TextBox")
                SearchBox.PlaceholderText = "Search"
                SearchBox.Font = Enum.Font.Gotham
                SearchBox.Text = ""
                SearchBox.TextSize = 12
                SearchBox.TextColor3 = Color3.fromRGB(255, 255, 255)
                SearchBox.BackgroundColor3 = Color3.fromRGB(12, 16, 24)
                SearchBox.BackgroundTransparency = 0.9
                SearchBox.BorderSizePixel = 0
                SearchBox.Size = UDim2.new(1, 0, 0, 25)
                SearchBox.Position = UDim2.new(0, 0, 0, 0)
                SearchBox.ClearTextOnFocus = false
                SearchBox.Name = "SearchBox"
                SearchBox.Parent = DropdownContainer

                local ScrollSelect = Instance.new("ScrollingFrame")
                ScrollSelect.Size = UDim2.new(1, 0, 1, -30)
                ScrollSelect.Position = UDim2.new(0, 0, 0, 30)
                ScrollSelect.ScrollBarImageTransparency = 1
                ScrollSelect.BorderSizePixel = 0
                ScrollSelect.BackgroundTransparency = 1
                ScrollSelect.ScrollBarThickness = 0
                ScrollSelect.CanvasSize = UDim2.new(0, 0, 0, 0)
                ScrollSelect.Name = "ScrollSelect"
                ScrollSelect.Parent = DropdownContainer

                local UIListLayout4 = Instance.new("UIListLayout")
                UIListLayout4.Padding = UDim.new(0, 3)
                UIListLayout4.SortOrder = Enum.SortOrder.LayoutOrder
                UIListLayout4.Parent = ScrollSelect

                UIListLayout4:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    ScrollSelect.CanvasSize = UDim2.new(0, 0, 0, UIListLayout4.AbsoluteContentSize.Y)
                end)

                SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                    local query = string.lower(SearchBox.Text)
                    for _, option in pairs(ScrollSelect:GetChildren()) do
                        if option.Name == "Option" and option:FindFirstChild("OptionText") then
                            local text = string.lower(option.OptionText.Text)
                            option.Visible = query == "" or string.find(text, query, 1, true)
                        end
                    end
                    ScrollSelect.CanvasSize = UDim2.new(0, 0, 0, UIListLayout4.AbsoluteContentSize.Y)
                end)

                local isOptionsRendered = false

 -- Helper to resolve labels for multi/single selected values
local function updateSelectingText()
    local texts = {}
    local val = DropdownFunc.Value
    
    -- 🔥 FIX BUG INTERNAL UI (Paling Aman):
    -- Kita paksa valuesToFind agar dipastikan SELALU berupa Table, gak peduli config lu kosong/nil/string.
    local valuesToFind = {}
    if DropdownConfig.Multi then
        if type(val) == "table" then
            -- Jika tipenya array murni dari config [1]="Item", atau bentuk dictionary
            local isDict = false
            for k, _ in pairs(val) do
                if type(k) == "string" then isDict = true break end
            end
            
            if isDict then
                -- Jika tak sengaja berubah jadi dictionary akibat callback GAG2, ubah balik ke array sementara
                for itemName, enabled in pairs(val) do
                    if enabled then table.insert(valuesToFind, itemName) end
                end
            else
                valuesToFind = val
            end
        else
            -- Jika val ternyata nil atau string rusak akibat proses load, amankan jadi table kosong
            valuesToFind = (type(val) == "string" and val ~= "") and { val } or {}
        end
    else
        valuesToFind = (val ~= nil) and { val } or {}
    end
    
    for _, opt in ipairs(DropdownFunc.Options) do
        local label, value
        if typeof(opt) == "table" and opt.Label and opt.Value ~= nil then
            label = tostring(opt.Label)
            value = opt.Value
        else
            label = tostring(opt)
            value = opt
        end
        -- Di sini dijamin aman 100% dari crash karena valuesToFind sudah dipastikan berwujud Table
        if table.find(valuesToFind, value) then
            table.insert(texts, label)
        end
    end
    
    OptionSelecting.Text = (#texts == 0)
        and (DropdownConfig.Multi and "Select Options" or "Select Option")
        or table.concat(texts, ", ")
end

                -- [OPTIMIZATION: Lazy instantiation of Dropdown option GUI elements]
                local function renderOptions()
                    if isOptionsRendered then return end
                    isOptionsRendered = true

                    -- Clear options safely
                    for _, DropFrame in ipairs(ScrollSelect:GetChildren()) do
                        if DropFrame.Name == "Option" then
                            DropFrame:Destroy()
                        end
                    end

                    local count = 0
                    for _, option in ipairs(DropdownFunc.Options) do
                        local label, value
                        if typeof(option) == "table" and option.Label and option.Value ~= nil then
                            label = tostring(option.Label)
                            value = option.Value
                        else
                            label = tostring(option)
                            value = option
                        end

                        local Option = Instance.new("Frame")
                        local OptionButton = Instance.new("TextButton")
                        local OptionText = Instance.new("TextLabel")
                        local ChooseFrame = Instance.new("Frame")
                        local UIStroke15 = Instance.new("UIStroke")
                        local UICorner38 = Instance.new("UICorner")
                        local UICorner37 = Instance.new("UICorner")

                        Option.BackgroundTransparency = 1
                        Option.Size = UDim2.new(1, 0, 0, 30)
                        Option.Name = "Option"
                        Option.Parent = ScrollSelect

                        UICorner37.CornerRadius = UDim.new(0, 3)
                        UICorner37.Parent = Option

                        OptionButton.BackgroundTransparency = 1
                        OptionButton.Size = UDim2.new(1, 0, 1, 0)
                        OptionButton.Text = ""
                        OptionButton.Name = "OptionButton"
                        OptionButton.Parent = Option

                        OptionText.Font = Enum.Font.GothamBold
                        OptionText.Text = label
                        OptionText.TextSize = 13
                        OptionText.TextColor3 = Color3.fromRGB(230, 230, 230)
                        OptionText.Position = UDim2.new(0, 8, 0, 8)
                        OptionText.Size = UDim2.new(1, -100, 0, 13)
                        OptionText.BackgroundTransparency = 1
                        OptionText.TextXAlignment = Enum.TextXAlignment.Left
                        OptionText.Name = "OptionText"
                        OptionText.Parent = Option

                        Option:SetAttribute("RealValue", value)

                        ChooseFrame.AnchorPoint = Vector2.new(0, 0.5)
                        ChooseFrame.BackgroundColor3 = GuiConfig.Color
                        ChooseFrame.Position = UDim2.new(0, 2, 0.5, 0)
                        ChooseFrame.Size = UDim2.new(0, 0, 0, 0)
                        ChooseFrame.Name = "ChooseFrame"
                        ChooseFrame.Parent = Option

                        UIStroke15.Color = GuiConfig.Color
                        UIStroke15.Thickness = 1.6
                        UIStroke15.Transparency = 0.999
                        UIStroke15.Parent = ChooseFrame
                        UICorner38.Parent = ChooseFrame

                        -- Check visual selection state
                        local selected = false
                        if DropdownConfig.Multi then
                            selected = table.find(DropdownFunc.Value, value) ~= nil
                        else
                            selected = DropdownFunc.Value == value
                        end

                        if selected then
                            ChooseFrame.Size = UDim2.new(0, 1, 0, 12)
                            UIStroke15.Transparency = 0
                            Option.BackgroundTransparency = 0.935
                        end

                        OptionButton.Activated:Connect(function()
                            if DropdownConfig.Multi then
                                if not table.find(DropdownFunc.Value, value) then
                                    table.insert(DropdownFunc.Value, value)
                                else
                                    for idx, v in ipairs(DropdownFunc.Value) do
                                        if v == value then
                                            table.remove(DropdownFunc.Value, idx)
                                            break
                                        end
                                    end
                                end
                            else
                                DropdownFunc.Value = value
                            end
                            DropdownFunc:Set(DropdownFunc.Value)
                        end)

                        count = count + 1
                        -- Micro-yield every 40 items during lazy-render to prevent drop-frame stutter
                        if count % 40 == 0 then
                            task.wait()
                        end
                    end
                end

                DropdownButton.Activated:Connect(function()
                    if not MoreBlur.Visible then
                        renderOptions()
                        MoreBlur.Visible = true
                        DropPageLayout:JumpToIndex(SelectOptionsFrame.LayoutOrder)
                        TweenService:Create(MoreBlur, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
                        TweenService:Create(DropdownSelect, TweenInfo.new(0.3), { Position = UDim2.new(1, -11, 0.5, 0) })
                            :Play()
                    end
                end)

                function DropdownFunc:Clear()
                    isOptionsRendered = false
                    for _, DropFrame in ipairs(ScrollSelect:GetChildren()) do
                        if DropFrame.Name == "Option" then
                            DropFrame:Destroy()
                        end
                    end
                    DropdownFunc.Value = DropdownConfig.Multi and {} or nil
                    DropdownFunc.Options = {}
                    OptionSelecting.Text = DropdownConfig.Multi and "Select Options" or "Select Option"
                end

                function DropdownFunc:AddOption(option)
                    table.insert(DropdownFunc.Options, option)
                    if isOptionsRendered then
                        isOptionsRendered = false
                        renderOptions()
                    end
                end

                function DropdownFunc:Set(Value, ignoreSave)
                    if DropdownConfig.Multi then
                        DropdownFunc.Value = type(Value) == "table" and Value or {}
                    else
                        DropdownFunc.Value = (type(Value) == "table" and Value[1]) or Value
                    end

                    ConfigData[configKey] = DropdownFunc.Value
                    if not ignoreSave then
                        SaveConfig()
                    end

                    updateSelectingText()

                    if isOptionsRendered then
                        for _, Drop in ipairs(ScrollSelect:GetChildren()) do
                            if Drop.Name == "Option" and Drop:FindFirstChild("OptionText") then
                                local v = Drop:GetAttribute("RealValue")
                                local selected = DropdownConfig.Multi and table.find(DropdownFunc.Value, v) or
                                    DropdownFunc.Value == v

                                if selected then
                                    TweenService:Create(Drop.ChooseFrame, TweenInfo.new(0.2),
                                        { Size = UDim2.new(0, 1, 0, 12) }):Play()
                                    TweenService:Create(Drop.ChooseFrame.UIStroke, TweenInfo.new(0.2), { Transparency = 0 })
                                        :Play()
                                    TweenService:Create(Drop, TweenInfo.new(0.2), { BackgroundTransparency = 0.935 }):Play()
                                else
                                    TweenService:Create(Drop.ChooseFrame, TweenInfo.new(0.1),
                                        { Size = UDim2.new(0, 0, 0, 0) }):Play()
                                    TweenService:Create(Drop.ChooseFrame.UIStroke, TweenInfo.new(0.1),
                                        { Transparency = 0.999 }):Play()
                                    TweenService:Create(Drop, TweenInfo.new(0.1), { BackgroundTransparency = 0.999 }):Play()
                                end
                            end
                        end
                    end

                    if typeof(DropdownConfig.Callback) == "function" then
                        local ok, err = pcall(function()
                            if DropdownConfig.Multi then
                                DropdownConfig.Callback(DropdownFunc.Value)
                            else
                                local str = (DropdownFunc.Value ~= nil) and tostring(DropdownFunc.Value) or ""
                                DropdownConfig.Callback(str)
                            end
                        end)
                        if not ok then warn("Dropdown Callback error:", err) end
                    end
                end

                function DropdownFunc:SetValue(val)
                    self:Set(val)
                end

                function DropdownFunc:GetValue()
                    return self.Value
                end

                function DropdownFunc:SetValues(newList, selecting)
                    DropdownFunc.Options = newList or {}
                    DropdownFunc.Value = selecting or (DropdownConfig.Multi and {} or nil)
                    isOptionsRendered = false
                    
                    for _, DropFrame in ipairs(ScrollSelect:GetChildren()) do
                        if DropFrame.Name == "Option" then
                            DropFrame:Destroy()
                        end
                    end

                    updateSelectingText()

                    if MoreBlur.Visible and DropPageLayout.CurrentPage == DropdownContainer then
                        renderOptions()
                    end
                end

                DropdownFunc:SetValues(DropdownFunc.Options, DropdownFunc.Value)
                DropdownFunc:Set(DropdownFunc.Value, true)

                CountItem = CountItem + 1
                CountDropdown = CountDropdown + 1
                Elements[configKey] = DropdownFunc
                return DropdownFunc
            end
            function Items:AddDivider()
                local Divider = Instance.new("Frame")
                Divider.Name = "Divider"
                Divider.Parent = SectionAdd
                Divider.AnchorPoint = Vector2.new(0.5, 0)
                Divider.Position = UDim2.new(0.5, 0, 0, 0)
                Divider.Size = UDim2.new(1, 0, 0, 2)
                Divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                Divider.BackgroundTransparency = 0
                Divider.BorderSizePixel = 0
                Divider.LayoutOrder = CountItem

                local UIGradient = Instance.new("UIGradient")
                UIGradient.Color = ColorSequence.new {
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 20, 20)),
                    ColorSequenceKeypoint.new(0.5, GuiConfig.Color),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 20, 20))
                }
                UIGradient.Parent = Divider

                local UICorner = Instance.new("UICorner")
                UICorner.CornerRadius = UDim.new(0, 2)
                UICorner.Parent = Divider

                CountItem = CountItem + 1
                return Divider
            end

            function Items:AddSubSection(title)
                title = title or "Sub Section"

                local SubSection = Instance.new("Frame")
                SubSection.Name = "SubSection"
                SubSection.Parent = SectionAdd
                SubSection.BackgroundTransparency = 1
                SubSection.Size = UDim2.new(1, 0, 0, 22)
                SubSection.LayoutOrder = CountItem

                local Background = Instance.new("Frame")
                Background.Parent = SubSection
                Background.Size = UDim2.new(1, 0, 1, 0)
                Background.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                Background.BackgroundTransparency = 0.935
                Background.BorderSizePixel = 0
                Instance.new("UICorner", Background).CornerRadius = UDim.new(0, 6)

                local Label = Instance.new("TextLabel")
                Label.Parent = SubSection
                Label.AnchorPoint = Vector2.new(0, 0.5)
                Label.Position = UDim2.new(0, 10, 0.5, 0)
                Label.Size = UDim2.new(1, -20, 1, 0)
                Label.BackgroundTransparency = 1
                Label.Font = Enum.Font.GothamBold
                Label.Text = "â”€â”€ [ " .. title .. " ] â”€â”€"
                Label.TextColor3 = Color3.fromRGB(230, 230, 230)
                Label.TextSize = 12
                Label.TextXAlignment = Enum.TextXAlignment.Left

                CountItem = CountItem + 1
                return SubSection
            end


            function Items:AddTiles(TilesConfig)
                TilesConfig = TilesConfig or {}
                TilesConfig.Title = TilesConfig.Title or "Target Tile Matrix"
                TilesConfig.Content = TilesConfig.Content or "Select relative tiles around player"
                TilesConfig.GridSize = TilesConfig.GridSize or 5
                TilesConfig.Default = TilesConfig.Default or { ["1_0"] = true }
                TilesConfig.Callback = TilesConfig.Callback or function() end

                local Selected = {}
                for k, v in pairs(TilesConfig.Default) do
                    if v == true then
                        Selected[k] = true
                    end
                end

                local TilesFrame = Instance.new("Frame")
                table.insert(mySectionData.Items, { Frame = TilesFrame, Title = TilesConfig.Title })
                TilesFrame.BackgroundColor3 = Color3.fromRGB(20, 28, 40)
                TilesFrame.BackgroundTransparency = 0.2
                TilesFrame.BorderSizePixel = 0
                TilesFrame.Size = UDim2.new(1, 0, 0, 220)
                TilesFrame.LayoutOrder = CountItem
                TilesFrame.Name = "TilesMatrix"
                TilesFrame.Parent = SectionAdd

                local UICornerTiles = Instance.new("UICorner")
                UICornerTiles.CornerRadius = UDim.new(0, 4)
                UICornerTiles.Parent = TilesFrame

                local UIStrokeTiles = Instance.new("UIStroke")
                UIStrokeTiles.Color = Color3.fromRGB(35, 45, 65)
                UIStrokeTiles.Thickness = 1
                UIStrokeTiles.Parent = TilesFrame

                local TitleLabel = Instance.new("TextLabel")
                TitleLabel.Font = Enum.Font.GothamBold
                TitleLabel.Text = "    " .. TilesConfig.Title
                TitleLabel.TextSize = 12
                TitleLabel.TextColor3 = GuiConfig.Color or Color3.fromRGB(0, 180, 255)
                TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
                TitleLabel.BackgroundTransparency = 1
                TitleLabel.Size = UDim2.new(1, -10, 0, 20)
                TitleLabel.Position = UDim2.new(0, 0, 0, 6)
                TitleLabel.Parent = TilesFrame

                local SubLabel = Instance.new("TextLabel")
                SubLabel.Font = Enum.Font.Gotham
                SubLabel.Text = "    " .. TilesConfig.Content
                SubLabel.TextSize = 10
                SubLabel.TextColor3 = Color3.fromRGB(150, 160, 180)
                SubLabel.TextXAlignment = Enum.TextXAlignment.Left
                SubLabel.BackgroundTransparency = 1
                SubLabel.Size = UDim2.new(1, -10, 0, 14)
                SubLabel.Position = UDim2.new(0, 0, 0, 24)
                SubLabel.Parent = TilesFrame

                local GridHolder = Instance.new("Frame")
                GridHolder.Size = UDim2.new(0, 160, 0, 160)
                GridHolder.Position = UDim2.new(0, 10, 0, 44)
                GridHolder.BackgroundTransparency = 1
                GridHolder.Parent = TilesFrame

                local GridLayout = Instance.new("UIGridLayout")
                GridLayout.CellSize = UDim2.new(0, 28, 0, 28)
                GridLayout.CellPadding = UDim2.new(0, 4, 0, 4)
                GridLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                GridLayout.VerticalAlignment = Enum.VerticalAlignment.Center
                GridLayout.Parent = GridHolder

                local tileButtons = {}
                local halfGrid = math.floor(TilesConfig.GridSize / 2)

                for dy = -halfGrid, halfGrid do
                    for dx = -halfGrid, halfGrid do
                        local key = dx .. "_" .. dy
                        local btn = Instance.new("TextButton")
                        btn.Size = UDim2.new(0, 28, 0, 28)
                        btn.BorderSizePixel = 0
                        btn.AutoButtonColor = false
                        btn.Parent = GridHolder

                        local bc = Instance.new("UICorner")
                        bc.CornerRadius = UDim.new(0, 4)
                        bc.Parent = btn

                        local bs = Instance.new("UIStroke")
                        bs.Thickness = 1
                        bs.Parent = btn

                        if dx == 0 and dy == 0 then
                            btn.BackgroundColor3 = Color3.fromRGB(25, 35, 50)
                            btn.Text = "👤"
                            btn.TextSize = 12
                            bs.Color = Color3.fromRGB(255, 200, 0)
                        else
                            btn.Font = Enum.Font.GothamBold
                            btn.TextSize = 9
                            btn.Text = (dx >= 0 and "+" .. dx or dx) .. "\n" .. (dy >= 0 and "+" .. dy or dy)

                            local function updateVisual()
                                local isActive = Selected[key] == true
                                btn.BackgroundColor3 = isActive and (GuiConfig.Color or Color3.fromRGB(0, 180, 255)) or Color3.fromRGB(15, 22, 32)
                                btn.TextColor3 = isActive and Color3.fromRGB(15, 17, 22) or Color3.fromRGB(160, 170, 190)
                                bs.Color = isActive and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(35, 45, 65)
                            end

                            updateVisual()

                            btn.MouseButton1Click:Connect(function()
                                Selected[key] = not Selected[key]
                                if not Selected[key] then Selected[key] = nil end
                                updateVisual()
                                pcall(TilesConfig.Callback, Selected)
                                if SaveConfigToFile then SaveConfigToFile() end
                            end)

                            tileButtons[key] = updateVisual
                        end
                    end
                end

                local PresetHolder = Instance.new("Frame")
                PresetHolder.Size = UDim2.new(1, -185, 0, 160)
                PresetHolder.Position = UDim2.new(0, 178, 0, 44)
                PresetHolder.BackgroundTransparency = 1
                PresetHolder.Parent = TilesFrame

                local PresetLayout = Instance.new("UIListLayout")
                PresetLayout.Padding = UDim.new(0, 6)
                PresetLayout.Parent = PresetHolder

                local function addPreset(label, callback)
                    local pBtn = Instance.new("TextButton")
                    pBtn.Size = UDim2.new(1, 0, 0, 26)
                    pBtn.BackgroundColor3 = Color3.fromRGB(15, 22, 32)
                    pBtn.BorderSizePixel = 0
                    pBtn.Text = label
                    pBtn.Font = Enum.Font.GothamMedium
                    pBtn.TextSize = 11
                    pBtn.TextColor3 = Color3.fromRGB(220, 225, 235)
                    pBtn.Parent = PresetHolder

                    local pc = Instance.new("UICorner")
                    pc.CornerRadius = UDim.new(0, 4)
                    pc.Parent = pBtn

                    local ps = Instance.new("UIStroke")
                    ps.Color = Color3.fromRGB(35, 45, 65)
                    ps.Thickness = 1
                    ps.Parent = pBtn

                    pBtn.MouseButton1Click:Connect(function()
                        callback()
                        for _, updater in pairs(tileButtons) do updater() end
                        pcall(TilesConfig.Callback, Selected)
                        if SaveConfigToFile then SaveConfigToFile() end
                    end)
                end

                addPreset("Depan (+1 X)", function()
                    table.clear(Selected)
                    Selected["1_0"] = true
                end)

                addPreset("Depan 2 (+1, +2)", function()
                    table.clear(Selected)
                    Selected["1_0"] = true
                    Selected["2_0"] = true
                end)

                addPreset("Kiri & Kanan (-1, +1)", function()
                    table.clear(Selected)
                    Selected["-1_0"] = true
                    Selected["1_0"] = true
                end)

                addPreset("Reset / Clear", function()
                    table.clear(Selected)
                end)

                CountItem = CountItem + 1

                local TilesFunc = {}
                function TilesFunc:Get()
                    return Selected
                end
                function TilesFunc:Set(tbl)
                    Selected = tbl or {}
                    for _, updater in pairs(tileButtons) do updater() end
                    pcall(TilesConfig.Callback, Selected)
                end
                function TilesFunc:Clear()
                    table.clear(Selected)
                    for _, updater in pairs(tileButtons) do updater() end
                    pcall(TilesConfig.Callback, Selected)
                end
                return TilesFunc
            end

            return Items
        end

        CountTab = CountTab + 1
        local safeName = TabConfig.Name:gsub("%s+", "_")
        _G[safeName] = Sections
        return Sections
    end

    function Tabs:DestroyGui()
        GuiFunc:DestroyGui()
    end

    function Tabs:ToggleUI()
        GuiFunc:ToggleUI()
    end

    function Tabs:SetVisible(state)
        GuiFunc:SetVisible(state)
    end

    -- Auto-create the Favorited Tab
    local FavoritedSections = Tabs:AddTab({ Name = " | Favorited", Icon = "star" })
    
    -- Expose FavoritedUpdateScroll and setup placeholder
    if SearchableItems[1] then
        FavoritedUpdateScroll = SearchableItems[1].UpdateScroll
        local favScrollLayers = SearchableItems[1].ScrollLayers
        
        PlaceholderFrame = Instance.new("Frame")
        PlaceholderFrame.Name = "PlaceholderFrame"
        PlaceholderFrame.Size = UDim2.new(1, 0, 1, 0)
        PlaceholderFrame.BackgroundTransparency = 1
        PlaceholderFrame.Parent = favScrollLayers
        
        local PlaceholderLabel = Instance.new("TextLabel")
        PlaceholderLabel.Name = "PlaceholderLabel"
        PlaceholderLabel.Size = UDim2.new(0.9, 0, 0.4, 0)
        PlaceholderLabel.Position = UDim2.new(0.05, 0, 0.3, 0)
        PlaceholderLabel.BackgroundTransparency = 1
        PlaceholderLabel.Font = Enum.Font.Gotham
        PlaceholderLabel.TextSize = 12
        PlaceholderLabel.TextColor3 = Color3.fromRGB(150, 170, 190)
        PlaceholderLabel.Text = "No favorite sections yet.\n\nClick the star icon on any section to add it here!"
        PlaceholderLabel.TextWrapped = true
        PlaceholderLabel.Parent = PlaceholderFrame
    end

    return Tabs
end

return ZeroImpact
