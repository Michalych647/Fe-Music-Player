local Players = game:GetService("Players")
local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local folderName = "Musical"

if not listfiles or not getcustomasset or not makefolder or not isfolder then
    return warn("Your executor is too weak! Required: listfiles, getcustomasset, makefolder, isfolder")
end

if not isfolder(folderName) then
    makefolder(folderName)
    warn("Folder '" .. folderName .. "' created. Put MP3/OGG files there and restart the script.")
    return
end

local files = listfiles(folderName)
local tracks = {}

for _, file in ipairs(files) do
    local ext = file:sub(-4):lower()
    if ext == ".mp3" or ext == ".ogg" then
        table.insert(tracks, file)
    end
end

if #tracks == 0 then
    return warn("No .mp3 or .ogg files found in '" .. folderName .. "' folder!")
end

local Colors = {
    Background = Color3.fromRGB(18, 18, 18),
    Sidebar = Color3.fromRGB(0, 0, 0),
    Surface = Color3.fromRGB(24, 24, 24),
    SurfaceHover = Color3.fromRGB(40, 40, 40),
    Primary = Color3.fromRGB(30, 215, 96),
    PrimaryHover = Color3.fromRGB(29, 185, 84),
    Text = Color3.fromRGB(255, 255, 255),
    TextSubdued = Color3.fromRGB(179, 179, 179),
    TextDark = Color3.fromRGB(120, 120, 120),
    Slider = Color3.fromRGB(83, 83, 83),
    SliderFill = Color3.fromRGB(30, 215, 96),
    Selected = Color3.fromRGB(45, 45, 45),
    Border = Color3.fromRGB(40, 40, 40),
    InputBg = Color3.fromRGB(35, 35, 35),
}

local function GetTrackName(path)
    local name = path:match("([^/\\]+)$") or path
    name = name:gsub("%.mp3$", ""):gsub("%.ogg$", ""):gsub("%.MP3$", ""):gsub("%.OGG$", "")
    return name
end

local function FormatTime(seconds)
    if not seconds or seconds ~= seconds then seconds = 0 end
    local mins = math.floor(seconds / 60)
    local secs = math.floor(seconds % 60)
    return string.format("%d:%02d", mins, secs)
end

local function CreateCorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius or 8)
    corner.Parent = parent
    return corner
end

local function CreateStroke(parent, color, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color or Colors.Border
    stroke.Thickness = thickness or 1
    stroke.Parent = parent
    return stroke
end

local function CreatePadding(parent, padding)
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, padding)
    pad.PaddingBottom = UDim.new(0, padding)
    pad.PaddingLeft = UDim.new(0, padding)
    pad.PaddingRight = UDim.new(0, padding)
    pad.Parent = parent
    return pad
end

local existingGui = Player.PlayerGui:FindFirstChild("SpotifyMusicPlayer")
if existingGui then existingGui:Destroy() end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "SpotifyMusicPlayer"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = Player.PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 780, 0, 520)
MainFrame.Position = UDim2.new(0.5, -175, 0.5, -150)
MainFrame.BackgroundColor3 = Colors.Background
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui
CreateCorner(MainFrame, 12)
CreateStroke(MainFrame, Colors.Border, 1)

local UIScale = Instance.new("UIScale")
UIScale.Parent = MainFrame

local function UpdateScale()
    local viewportSize = workspace.CurrentCamera.ViewportSize
    local minDimension = math.min(viewportSize.X, viewportSize.Y)
    local scale = math.clamp(minDimension / 700, 0.55, 1)
    UIScale.Scale = scale
end

UpdateScale()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(UpdateScale)

local MinimizedButton = Instance.new("TextButton")
MinimizedButton.Name = "MinimizedButton"
MinimizedButton.Size = UDim2.new(0, 60, 0, 60)
MinimizedButton.Position = UDim2.new(1, -80, 1, -80)
MinimizedButton.BackgroundColor3 = Colors.Primary
MinimizedButton.Text = "👌"
MinimizedButton.TextSize = 30
MinimizedButton.Font = Enum.Font.GothamBold
MinimizedButton.Visible = false
MinimizedButton.ZIndex = 999999
MinimizedButton.Parent = ScreenGui
CreateCorner(MinimizedButton, 30)

local minDragging = false
local minDragInput, minDragStart, minStartPos

MinimizedButton.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        minDragging = true
        minDragStart = input.Position
        minStartPos = MinimizedButton.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                minDragging = false
            end
        end)
    end
end)

MinimizedButton.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        minDragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == minDragInput and minDragging then
        local delta = input.Position - minDragStart
        MinimizedButton.Position = UDim2.new(
            minStartPos.X.Scale, minStartPos.X.Offset + delta.X,
            minStartPos.Y.Scale, minStartPos.Y.Offset + delta.Y
        )
    end
end)

local TitleBar = Instance.new("Frame")
TitleBar.Name = "TitleBar"
TitleBar.Size = UDim2.new(1, 0, 0, 40)
TitleBar.Position = UDim2.new(0, 0, 0, 0)
TitleBar.BackgroundColor3 = Colors.Sidebar
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame
CreateCorner(TitleBar, 12)

local TitleBarFix = Instance.new("Frame")
TitleBarFix.Size = UDim2.new(1, 0, 0, 15)
TitleBarFix.Position = UDim2.new(0, 0, 1, -15)
TitleBarFix.BackgroundColor3 = Colors.Sidebar
TitleBarFix.BorderSizePixel = 0
TitleBarFix.Parent = TitleBar

local SpotifyIcon = Instance.new("TextLabel")
SpotifyIcon.Name = "SpotifyIcon"
SpotifyIcon.Size = UDim2.new(0, 30, 0, 30)
SpotifyIcon.Position = UDim2.new(0, 12, 0.5, -15)
SpotifyIcon.BackgroundColor3 = Colors.Primary
SpotifyIcon.Text = "♪"
SpotifyIcon.TextColor3 = Colors.Sidebar
SpotifyIcon.TextSize = 18
SpotifyIcon.Font = Enum.Font.GothamBold
SpotifyIcon.Parent = TitleBar
CreateCorner(SpotifyIcon, 15)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "Title"
TitleLabel.Size = UDim2.new(0, 200, 1, 0)
TitleLabel.Position = UDim2.new(0, 50, 0, 0)
TitleLabel.BackgroundTransparency = 1
TitleLabel.Text = "Spotify Player"
TitleLabel.TextColor3 = Colors.Text
TitleLabel.TextSize = 16
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
TitleLabel.Parent = TitleBar

local CloseButton = Instance.new("TextButton")
CloseButton.Name = "CloseButton"
CloseButton.Size = UDim2.new(0, 30, 0, 30)
CloseButton.Position = UDim2.new(1, -38, 0.5, -15)
CloseButton.BackgroundColor3 = Colors.SurfaceHover
CloseButton.Text = "X"
CloseButton.TextColor3 = Colors.TextSubdued
CloseButton.TextSize = 14
CloseButton.Font = Enum.Font.GothamBold
CloseButton.Parent = TitleBar
CreateCorner(CloseButton, 15)

local isMinimized = false

CloseButton.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    
    if isMinimized then
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In)
        local tween = TweenService:Create(MainFrame, tweenInfo, {
            Size = UDim2.new(0, 0, 0, 0),
            Position = UDim2.new(0.5, 0, 0.5, 0)
        })
        tween:Play()
        tween.Completed:Connect(function()
            MainFrame.Visible = false
            MinimizedButton.Visible = true
            
            MinimizedButton.Size = UDim2.new(0, 0, 0, 0)
            local btnTween = TweenService:Create(MinimizedButton, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Size = UDim2.new(0, 60, 0, 60)
            })
            btnTween:Play()
        end)
    else
        MinimizedButton.Visible = false
        MainFrame.Visible = true
        MainFrame.Size = UDim2.new(0, 0, 0, 0)
        MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local tween = TweenService:Create(MainFrame, tweenInfo, {
            Size = UDim2.new(0, 780, 0, 520),
            Position = UDim2.new(0.5, -175, 0.5, -150)
        })
        tween:Play()
    end
end)

MinimizedButton.MouseButton1Click:Connect(function()
    if isMinimized then
        isMinimized = false
        MinimizedButton.Visible = false
        MainFrame.Visible = true
        MainFrame.Size = UDim2.new(0, 0, 0, 0)
        MainFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
        
        local tweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
        local tween = TweenService:Create(MainFrame, tweenInfo, {
            Size = UDim2.new(0, 780, 0, 520),
            Position = UDim2.new(0.5, -175, 0.5, -150)
        })
        tween:Play()
    end
end)

local dragging = false
local dragInput, dragStart, startPos

TitleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

TitleBar.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

local ContentFrame = Instance.new("Frame")
ContentFrame.Name = "ContentFrame"
ContentFrame.Size = UDim2.new(1, 0, 1, -40)
ContentFrame.Position = UDim2.new(0, 0, 0, 40)
ContentFrame.BackgroundTransparency = 1
ContentFrame.Parent = MainFrame

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 280, 1, -10)
Sidebar.Position = UDim2.new(0, 10, 0, 5)
Sidebar.BackgroundColor3 = Colors.Surface
Sidebar.BorderSizePixel = 0
Sidebar.Parent = ContentFrame
CreateCorner(Sidebar, 8)

local SidebarHeader = Instance.new("Frame")
SidebarHeader.Name = "Header"
SidebarHeader.Size = UDim2.new(1, 0, 0, 50)
SidebarHeader.BackgroundTransparency = 1
SidebarHeader.Parent = Sidebar

local LibraryLabel = Instance.new("TextLabel")
LibraryLabel.Size = UDim2.new(1, -20, 0, 25)
LibraryLabel.Position = UDim2.new(0, 15, 0, 8)
LibraryLabel.BackgroundTransparency = 1
LibraryLabel.Text = "📚 Your Library"
LibraryLabel.TextColor3 = Colors.TextSubdued
LibraryLabel.TextSize = 14
LibraryLabel.Font = Enum.Font.GothamBold
LibraryLabel.TextXAlignment = Enum.TextXAlignment.Left
LibraryLabel.Parent = SidebarHeader

local TrackCount = Instance.new("TextLabel")
TrackCount.Size = UDim2.new(1, -20, 0, 15)
TrackCount.Position = UDim2.new(0, 15, 0, 32)
TrackCount.BackgroundTransparency = 1
TrackCount.Text = #tracks .. " tracks"
TrackCount.TextColor3 = Colors.TextDark
TrackCount.TextSize = 11
TrackCount.Font = Enum.Font.Gotham
TrackCount.TextXAlignment = Enum.TextXAlignment.Left
TrackCount.Parent = SidebarHeader

local SearchContainer = Instance.new("Frame")
SearchContainer.Name = "SearchContainer"
SearchContainer.Size = UDim2.new(1, -20, 0, 35)
SearchContainer.Position = UDim2.new(0, 10, 0, 55)
SearchContainer.BackgroundColor3 = Colors.InputBg
SearchContainer.Parent = Sidebar
CreateCorner(SearchContainer, 6)

local SearchIcon = Instance.new("TextLabel")
SearchIcon.Size = UDim2.new(0, 30, 1, 0)
SearchIcon.Position = UDim2.new(0, 5, 0, 0)
SearchIcon.BackgroundTransparency = 1
SearchIcon.Text = "🔍"
SearchIcon.TextSize = 14
SearchIcon.Parent = SearchContainer

local SearchBox = Instance.new("TextBox")
SearchBox.Name = "SearchBox"
SearchBox.Size = UDim2.new(1, -45, 1, 0)
SearchBox.Position = UDim2.new(0, 35, 0, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.Text = ""
SearchBox.PlaceholderText = "Search tracks..."
SearchBox.PlaceholderColor3 = Colors.TextDark
SearchBox.TextColor3 = Colors.Text
SearchBox.TextSize = 13
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.Parent = SearchContainer

local TrackListContainer = Instance.new("Frame")
TrackListContainer.Name = "TrackListContainer"
TrackListContainer.Size = UDim2.new(1, -10, 1, -105)
TrackListContainer.Position = UDim2.new(0, 5, 0, 100)
TrackListContainer.BackgroundTransparency = 1
TrackListContainer.ClipsDescendants = true
TrackListContainer.Parent = Sidebar

local TrackList = Instance.new("ScrollingFrame")
TrackList.Name = "TrackList"
TrackList.Size = UDim2.new(1, 0, 1, 0)
TrackList.BackgroundTransparency = 1
TrackList.BorderSizePixel = 0
TrackList.ScrollBarThickness = 4
TrackList.ScrollBarImageColor3 = Colors.TextDark
TrackList.CanvasSize = UDim2.new(0, 0, 0, 0)
TrackList.AutomaticCanvasSize = Enum.AutomaticSize.Y
TrackList.Parent = TrackListContainer

local TrackListLayout = Instance.new("UIListLayout")
TrackListLayout.SortOrder = Enum.SortOrder.LayoutOrder
TrackListLayout.Padding = UDim.new(0, 3)
TrackListLayout.Parent = TrackList

local PlayerPanel = Instance.new("ScrollingFrame")
PlayerPanel.Name = "PlayerPanel"
PlayerPanel.Size = UDim2.new(1, -310, 1, -10)
PlayerPanel.Position = UDim2.new(0, 300, 0, 5)
PlayerPanel.BackgroundColor3 = Colors.Surface
PlayerPanel.BorderSizePixel = 0
PlayerPanel.ScrollBarThickness = 4
PlayerPanel.ScrollBarImageColor3 = Colors.TextDark
PlayerPanel.CanvasSize = UDim2.new(0, 0, 0, 520)
PlayerPanel.Parent = ContentFrame
CreateCorner(PlayerPanel, 8)

local NoTrackLabel = Instance.new("TextLabel")
NoTrackLabel.Name = "NoTrackLabel"
NoTrackLabel.Size = UDim2.new(1, 0, 1, 0)
NoTrackLabel.BackgroundTransparency = 1
NoTrackLabel.Text = "Select a track to play"
NoTrackLabel.TextColor3 = Colors.TextDark
NoTrackLabel.TextSize = 16
NoTrackLabel.Font = Enum.Font.Gotham
NoTrackLabel.Parent = PlayerPanel

local PlayerContent = Instance.new("Frame")
PlayerContent.Name = "PlayerContent"
PlayerContent.Size = UDim2.new(1, 0, 0, 520)
PlayerContent.BackgroundTransparency = 1
PlayerContent.Visible = false
PlayerContent.Parent = PlayerPanel

local AlbumArt = Instance.new("Frame")
AlbumArt.Name = "AlbumArt"
AlbumArt.Size = UDim2.new(0, 160, 0, 160)
AlbumArt.Position = UDim2.new(0.5, -80, 0, 30)
AlbumArt.BackgroundColor3 = Colors.SurfaceHover
AlbumArt.Parent = PlayerContent
CreateCorner(AlbumArt, 10)

local MusicIcon = Instance.new("TextLabel")
MusicIcon.Name = "MusicIcon"
MusicIcon.Size = UDim2.new(1, 0, 1, 0)
MusicIcon.BackgroundTransparency = 1
MusicIcon.Text = "🎵"
MusicIcon.TextSize = 70
MusicIcon.Parent = AlbumArt

local CurrentTrackName = Instance.new("TextLabel")
CurrentTrackName.Name = "TrackName"
CurrentTrackName.Size = UDim2.new(1, -40, 0, 28)
CurrentTrackName.Position = UDim2.new(0, 20, 0, 200)
CurrentTrackName.BackgroundTransparency = 1
CurrentTrackName.Text = "Track Name"
CurrentTrackName.TextColor3 = Colors.Text
CurrentTrackName.TextSize = 20
CurrentTrackName.Font = Enum.Font.GothamBold
CurrentTrackName.TextTruncate = Enum.TextTruncate.AtEnd
CurrentTrackName.Parent = PlayerContent

local ArtistLabel = Instance.new("TextLabel")
ArtistLabel.Name = "Artist"
ArtistLabel.Size = UDim2.new(1, -40, 0, 20)
ArtistLabel.Position = UDim2.new(0, 20, 0, 228)
ArtistLabel.BackgroundTransparency = 1
ArtistLabel.Text = "Local File"
ArtistLabel.TextColor3 = Colors.TextSubdued
ArtistLabel.TextSize = 14
ArtistLabel.Font = Enum.Font.Gotham
ArtistLabel.Parent = PlayerContent

local ProgressContainer = Instance.new("Frame")
ProgressContainer.Name = "ProgressContainer"
ProgressContainer.Size = UDim2.new(1, -40, 0, 45)
ProgressContainer.Position = UDim2.new(0, 20, 0, 260)
ProgressContainer.BackgroundTransparency = 1
ProgressContainer.Parent = PlayerContent

local ProgressBarBg = Instance.new("Frame")
ProgressBarBg.Name = "ProgressBarBg"
ProgressBarBg.Size = UDim2.new(1, 0, 0, 8)
ProgressBarBg.Position = UDim2.new(0, 0, 0, 8)
ProgressBarBg.BackgroundColor3 = Colors.Slider
ProgressBarBg.Parent = ProgressContainer
CreateCorner(ProgressBarBg, 4)

local ProgressBarFill = Instance.new("Frame")
ProgressBarFill.Name = "ProgressBarFill"
ProgressBarFill.Size = UDim2.new(0, 0, 1, 0)
ProgressBarFill.BackgroundColor3 = Colors.SliderFill
ProgressBarFill.Parent = ProgressBarBg
CreateCorner(ProgressBarFill, 4)

local ProgressKnob = Instance.new("Frame")
ProgressKnob.Name = "ProgressKnob"
ProgressKnob.Size = UDim2.new(0, 16, 0, 16)
ProgressKnob.Position = UDim2.new(1, -8, 0.5, -8)
ProgressKnob.BackgroundColor3 = Colors.Text
ProgressKnob.ZIndex = 2
ProgressKnob.Parent = ProgressBarFill
CreateCorner(ProgressKnob, 8)

local CurrentTimeLabel = Instance.new("TextLabel")
CurrentTimeLabel.Name = "CurrentTime"
CurrentTimeLabel.Size = UDim2.new(0, 50, 0, 18)
CurrentTimeLabel.Position = UDim2.new(0, 0, 0, 24)
CurrentTimeLabel.BackgroundTransparency = 1
CurrentTimeLabel.Text = "0:00"
CurrentTimeLabel.TextColor3 = Colors.TextSubdued
CurrentTimeLabel.TextSize = 12
CurrentTimeLabel.Font = Enum.Font.Gotham
CurrentTimeLabel.TextXAlignment = Enum.TextXAlignment.Left
CurrentTimeLabel.Parent = ProgressContainer

local TotalTimeLabel = Instance.new("TextLabel")
TotalTimeLabel.Name = "TotalTime"
TotalTimeLabel.Size = UDim2.new(0, 50, 0, 18)
TotalTimeLabel.Position = UDim2.new(1, -50, 0, 24)
TotalTimeLabel.BackgroundTransparency = 1
TotalTimeLabel.Text = "0:00"
TotalTimeLabel.TextColor3 = Colors.TextSubdued
TotalTimeLabel.TextSize = 12
TotalTimeLabel.Font = Enum.Font.Gotham
TotalTimeLabel.TextXAlignment = Enum.TextXAlignment.Right
TotalTimeLabel.Parent = ProgressContainer

local ControlsContainer = Instance.new("Frame")
ControlsContainer.Name = "ControlsContainer"
ControlsContainer.Size = UDim2.new(1, -40, 0, 55)
ControlsContainer.Position = UDim2.new(0, 20, 0, 310)
ControlsContainer.BackgroundTransparency = 1
ControlsContainer.Parent = PlayerContent

local PlayButton = Instance.new("TextButton")
PlayButton.Name = "PlayButton"
PlayButton.Size = UDim2.new(0, 90, 0, 45)
PlayButton.Position = UDim2.new(0.5, -70, 0, 0)
PlayButton.BackgroundColor3 = Colors.Primary
PlayButton.Text = "▶ Play"
PlayButton.TextColor3 = Colors.Sidebar
PlayButton.TextSize = 14
PlayButton.Font = Enum.Font.GothamBold
PlayButton.Parent = ControlsContainer
CreateCorner(PlayButton, 22)

local LoopButton = Instance.new("TextButton")
LoopButton.Name = "LoopButton"
LoopButton.Size = UDim2.new(0, 55, 0, 45)
LoopButton.Position = UDim2.new(0.5, 30, 0, 0)
LoopButton.BackgroundColor3 = Colors.SurfaceHover
LoopButton.Text = "🔁"
LoopButton.TextColor3 = Colors.TextSubdued
LoopButton.TextSize = 20
LoopButton.Font = Enum.Font.Gotham
LoopButton.Parent = ControlsContainer
CreateCorner(LoopButton, 22)

local SettingsContainer = Instance.new("Frame")
SettingsContainer.Name = "SettingsContainer"
SettingsContainer.Size = UDim2.new(1, -40, 0, 75)
SettingsContainer.Position = UDim2.new(0, 20, 0, 370)
SettingsContainer.BackgroundTransparency = 1
SettingsContainer.Parent = PlayerContent

local VolumeContainer = Instance.new("Frame")
VolumeContainer.Name = "VolumeContainer"
VolumeContainer.Size = UDim2.new(0.48, 0, 0, 70)
VolumeContainer.BackgroundColor3 = Colors.InputBg
VolumeContainer.Parent = SettingsContainer
CreateCorner(VolumeContainer, 8)

local VolumeLabel = Instance.new("TextLabel")
VolumeLabel.Size = UDim2.new(1, 0, 0, 22)
VolumeLabel.Position = UDim2.new(0, 0, 0, 8)
VolumeLabel.BackgroundTransparency = 1
VolumeLabel.Text = "🔊 Volume"
VolumeLabel.TextColor3 = Colors.TextSubdued
VolumeLabel.TextSize = 12
VolumeLabel.Font = Enum.Font.GothamBold
VolumeLabel.Parent = VolumeContainer

local VolumeInput = Instance.new("TextBox")
VolumeInput.Name = "VolumeInput"
VolumeInput.Size = UDim2.new(1, -20, 0, 28)
VolumeInput.Position = UDim2.new(0, 10, 0, 32)
VolumeInput.BackgroundColor3 = Colors.Background
VolumeInput.Text = "1"
VolumeInput.TextColor3 = Colors.Text
VolumeInput.TextSize = 15
VolumeInput.Font = Enum.Font.GothamBold
VolumeInput.Parent = VolumeContainer
CreateCorner(VolumeInput, 5)

local SpeedContainer = Instance.new("Frame")
SpeedContainer.Name = "SpeedContainer"
SpeedContainer.Size = UDim2.new(0.48, 0, 0, 70)
SpeedContainer.Position = UDim2.new(0.52, 0, 0, 0)
SpeedContainer.BackgroundColor3 = Colors.InputBg
SpeedContainer.Parent = SettingsContainer
CreateCorner(SpeedContainer, 8)

local SpeedLabel = Instance.new("TextLabel")
SpeedLabel.Size = UDim2.new(1, 0, 0, 22)
SpeedLabel.Position = UDim2.new(0, 0, 0, 8)
SpeedLabel.BackgroundTransparency = 1
SpeedLabel.Text = "⚡ Speed"
SpeedLabel.TextColor3 = Colors.TextSubdued
SpeedLabel.TextSize = 12
SpeedLabel.Font = Enum.Font.GothamBold
SpeedLabel.Parent = SpeedContainer

local SpeedInput = Instance.new("TextBox")
SpeedInput.Name = "SpeedInput"
SpeedInput.Size = UDim2.new(1, -20, 0, 28)
SpeedInput.Position = UDim2.new(0, 10, 0, 32)
SpeedInput.BackgroundColor3 = Colors.Background
SpeedInput.Text = "1"
SpeedInput.TextColor3 = Colors.Text
SpeedInput.TextSize = 15
SpeedInput.Font = Enum.Font.GothamBold
SpeedInput.Parent = SpeedContainer
CreateCorner(SpeedInput, 5)

local NavigationContainer = Instance.new("Frame")
NavigationContainer.Name = "NavigationContainer"
NavigationContainer.Size = UDim2.new(1, -40, 0, 55)
NavigationContainer.Position = UDim2.new(0, 20, 0, 455)
NavigationContainer.BackgroundTransparency = 1
NavigationContainer.Parent = PlayerContent

local BackButton = Instance.new("TextButton")
BackButton.Name = "BackButton"
BackButton.Size = UDim2.new(0.48, 0, 0, 50)
BackButton.Position = UDim2.new(0, 0, 0, 0)
BackButton.BackgroundColor3 = Colors.SurfaceHover
BackButton.Text = "⏮ Back"
BackButton.TextColor3 = Colors.Text
BackButton.TextSize = 15
BackButton.Font = Enum.Font.GothamBold
BackButton.Parent = NavigationContainer
CreateCorner(BackButton, 10)

local NextButton = Instance.new("TextButton")
NextButton.Name = "NextButton"
NextButton.Size = UDim2.new(0.48, 0, 0, 50)
NextButton.Position = UDim2.new(0.52, 0, 0, 0)
NextButton.BackgroundColor3 = Colors.SurfaceHover
NextButton.Text = "Next ⏭"
NextButton.TextColor3 = Colors.Text
NextButton.TextSize = 15
NextButton.Font = Enum.Font.GothamBold
NextButton.Parent = NavigationContainer
CreateCorner(NextButton, 10)

local currentSound = nil
local currentTrackIndex = 0
local isPlaying = false
local isLooping = false
local trackButtons = {}

local function CreateTrackButton(trackPath, index)
    local trackName = GetTrackName(trackPath)
    
    local button = Instance.new("TextButton")
    button.Name = "Track_" .. index
    button.Size = UDim2.new(1, -10, 0, 50)
    button.BackgroundColor3 = Colors.Surface
    button.Text = ""
    button.AutoButtonColor = false
    button.LayoutOrder = index
    button.Parent = TrackList
    CreateCorner(button, 6)
    
    local trackIndex = Instance.new("TextLabel")
    trackIndex.Size = UDim2.new(0, 28, 1, 0)
    trackIndex.Position = UDim2.new(0, 8, 0, 0)
    trackIndex.BackgroundTransparency = 1
    trackIndex.Text = tostring(index)
    trackIndex.TextColor3 = Colors.TextDark
    trackIndex.TextSize = 13
    trackIndex.Font = Enum.Font.Gotham
    trackIndex.Parent = button
    
    local musicNote = Instance.new("TextLabel")
    musicNote.Size = UDim2.new(0, 35, 0, 35)
    musicNote.Position = UDim2.new(0, 38, 0.5, -17)
    musicNote.BackgroundColor3 = Colors.SurfaceHover
    musicNote.Text = "🎵"
    musicNote.TextSize = 16
    musicNote.Parent = button
    CreateCorner(musicNote, 4)
    
    local trackLabel = Instance.new("TextLabel")
    trackLabel.Name = "TrackLabel"
    trackLabel.Size = UDim2.new(1, -90, 0, 22)
    trackLabel.Position = UDim2.new(0, 80, 0, 6)
    trackLabel.BackgroundTransparency = 1
    trackLabel.Text = trackName
    trackLabel.TextColor3 = Colors.Text
    trackLabel.TextSize = 14
    trackLabel.Font = Enum.Font.GothamSemibold
    trackLabel.TextXAlignment = Enum.TextXAlignment.Left
    trackLabel.TextTruncate = Enum.TextTruncate.AtEnd
    trackLabel.Parent = button
    
    local fileType = Instance.new("TextLabel")
    fileType.Size = UDim2.new(1, -85, 0, 16)
    fileType.Position = UDim2.new(0, 80, 0, 28)
    fileType.BackgroundTransparency = 1
    fileType.Text = trackPath:sub(-4):upper() .. " • Local File"
    fileType.TextColor3 = Colors.TextDark
    fileType.TextSize = 11
    fileType.Font = Enum.Font.Gotham
    fileType.TextXAlignment = Enum.TextXAlignment.Left
    fileType.Parent = button
    
    button.MouseEnter:Connect(function()
        if currentTrackIndex ~= index then
            TweenService:Create(button, TweenInfo.new(0.15), {BackgroundColor3 = Colors.SurfaceHover}):Play()
        end
    end)
    
    button.MouseLeave:Connect(function()
        if currentTrackIndex ~= index then
            TweenService:Create(button, TweenInfo.new(0.15), {BackgroundColor3 = Colors.Surface}):Play()
        end
    end)
    
    trackButtons[index] = {
        button = button,
        path = trackPath,
        name = trackName,
        label = trackLabel
    }
    
    return button
end

for i, track in ipairs(tracks) do
    CreateTrackButton(track, i)
end

local function HighlightTrack(index)
    for i, data in pairs(trackButtons) do
        if i == index then
            data.button.BackgroundColor3 = Colors.Selected
            data.label.TextColor3 = Colors.Primary
        else
            data.button.BackgroundColor3 = Colors.Surface
            data.label.TextColor3 = Colors.Text
        end
    end
end

SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
    local query = SearchBox.Text:lower()
    
    for i, data in pairs(trackButtons) do
        if query == "" or data.name:lower():find(query, 1, true) then
            data.button.Visible = true
        else
            data.button.Visible = false
        end
    end
end)

local function PlayTrack(index)
    if currentSound then
        currentSound:Stop()
        currentSound:Destroy()
        currentSound = nil
    end
    
    local trackData = trackButtons[index]
    if not trackData then return end
    
    currentTrackIndex = index
    HighlightTrack(index)
    
    NoTrackLabel.Visible = false
    PlayerContent.Visible = true
    CurrentTrackName.Text = trackData.name
    
    currentSound = Instance.new("Sound")
    currentSound.Name = "SpotifyPlayer"
    currentSound.Parent = SoundService
    currentSound.SoundId = getcustomasset(trackData.path)
    currentSound.Volume = tonumber(VolumeInput.Text) or 1
    currentSound.PlaybackSpeed = tonumber(SpeedInput.Text) or 1
    currentSound.Looped = isLooping
    
    currentSound:Play()
    isPlaying = true
    PlayButton.Text = "⏸ Pause"
    PlayButton.BackgroundColor3 = Colors.PrimaryHover
    
    currentSound.Ended:Connect(function()
        if not isLooping then
            local nextIndex = currentTrackIndex + 1
            if nextIndex > #tracks then
                nextIndex = 1
            end
            PlayTrack(nextIndex)
        end
    end)
end

for i, data in pairs(trackButtons) do
    data.button.MouseButton1Click:Connect(function()
        PlayTrack(i)
    end)
end

PlayButton.MouseButton1Click:Connect(function()
    if not currentSound then
        if #tracks > 0 then
            PlayTrack(1)
        end
        return
    end
    
    if isPlaying then
        currentSound:Pause()
        isPlaying = false
        PlayButton.Text = "▶ Play"
        PlayButton.BackgroundColor3 = Colors.Primary
    else
        currentSound:Resume()
        isPlaying = true
        PlayButton.Text = "⏸ Pause"
        PlayButton.BackgroundColor3 = Colors.PrimaryHover
    end
end)

LoopButton.MouseButton1Click:Connect(function()
    isLooping = not isLooping
    
    if isLooping then
        LoopButton.BackgroundColor3 = Colors.Primary
        LoopButton.TextColor3 = Colors.Sidebar
    else
        LoopButton.BackgroundColor3 = Colors.SurfaceHover
        LoopButton.TextColor3 = Colors.TextSubdued
    end
    
    if currentSound then
        currentSound.Looped = isLooping
    end
end)

BackButton.MouseButton1Click:Connect(function()
    if #tracks == 0 then return end
    
    local prevIndex = currentTrackIndex - 1
    if prevIndex < 1 then
        prevIndex = #tracks
    end
    PlayTrack(prevIndex)
end)

NextButton.MouseButton1Click:Connect(function()
    if #tracks == 0 then return end
    
    local nextIndex = currentTrackIndex + 1
    if nextIndex > #tracks then
        nextIndex = 1
    end
    PlayTrack(nextIndex)
end)

VolumeInput.FocusLost:Connect(function()
    local value = tonumber(VolumeInput.Text)
    if not value then
        VolumeInput.Text = "1"
        value = 1
    elseif value < 0.5 then
        VolumeInput.Text = "0.5"
        value = 0.5
    elseif value > 10 then
        VolumeInput.Text = "10"
        value = 10
    end
    
    if currentSound then
        currentSound.Volume = value
    end
end)

SpeedInput.FocusLost:Connect(function()
    local value = tonumber(SpeedInput.Text)
    if not value then
        SpeedInput.Text = "1"
        value = 1
    elseif value < 0.5 then
        SpeedInput.Text = "0.5"
        value = 0.5
    elseif value > 2 then
        SpeedInput.Text = "2"
        value = 2
    end
    
    if currentSound then
        currentSound.PlaybackSpeed = value
    end
end)

local isDraggingProgress = false

ProgressBarBg.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDraggingProgress = true
    end
end)

ProgressBarBg.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDraggingProgress = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if isDraggingProgress and currentSound and currentSound.TimeLength > 0 then
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            local mousePos = input.Position.X
            local barStart = ProgressBarBg.AbsolutePosition.X
            local barWidth = ProgressBarBg.AbsoluteSize.X
            
            local percent = math.clamp((mousePos - barStart) / barWidth, 0, 1)
            currentSound.TimePosition = percent * currentSound.TimeLength
        end
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        isDraggingProgress = false
    end
end)

RunService.Heartbeat:Connect(function()
    if currentSound and currentSound.TimeLength > 0 then
        local progress = currentSound.TimePosition / currentSound.TimeLength
        progress = math.clamp(progress, 0, 1)
        
        ProgressBarFill.Size = UDim2.new(progress, 0, 1, 0)
        
        CurrentTimeLabel.Text = FormatTime(currentSound.TimePosition)
        TotalTimeLabel.Text = FormatTime(currentSound.TimeLength)
    end
end)

local function AddHoverEffect(button, normalColor, hoverColor)
    button.MouseEnter:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {BackgroundColor3 = hoverColor}):Play()
    end)
    button.MouseLeave:Connect(function()
        TweenService:Create(button, TweenInfo.new(0.15), {BackgroundColor3 = normalColor}):Play()
    end)
end

AddHoverEffect(CloseButton, Colors.SurfaceHover, Color3.fromRGB(200, 50, 50))
AddHoverEffect(BackButton, Colors.SurfaceHover, Colors.Primary)
AddHoverEffect(NextButton, Colors.SurfaceHover, Colors.Primary)
