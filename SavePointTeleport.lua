-- SavePointTeleport.lua
-- Made by: CheesePizzaLover
-- LocalScript → place inside StarterPlayerScripts or StarterCharacterScripts

local Players          = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService     = game:GetService("TweenService")

local player = Players.LocalPlayer

-- ── Helpers ──────────────────────────────────────────────────

local function getCharParts()
	local char = player.Character or player.CharacterAdded:Wait()
	local hrp  = char:WaitForChild("HumanoidRootPart")
	local hum  = char:WaitForChild("Humanoid")
	return hrp, hum
end

local function makeCorner(parent, radius)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 12)
	c.Parent = parent
	return c
end

local function makeStroke(parent, color, transparency, thickness)
	local s = Instance.new("UIStroke")
	s.Color        = color or Color3.fromRGB(80, 90, 140)
	s.Transparency = transparency or 0.5
	s.Thickness    = thickness or 1.2
	s.Parent       = parent
	return s
end

-- ── GUI Root ─────────────────────────────────────────────────

local gui = Instance.new("ScreenGui")
gui.Name            = "SavePointGUI"
gui.ResetOnSpawn    = false
gui.ZIndexBehavior  = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset  = true
gui.Parent          = player:WaitForChild("PlayerGui")

-- ── Main Frame ───────────────────────────────────────────────

local frame = Instance.new("Frame")
frame.Name                 = "MainFrame"
frame.Size                 = UDim2.new(0, 244, 0, 222)
frame.Position             = UDim2.new(0, 24, 0.5, -111)
frame.BackgroundColor3     = Color3.fromRGB(12, 12, 18)
frame.BackgroundTransparency = 0.06
frame.BorderSizePixel      = 0
frame.Parent               = gui
makeCorner(frame, 16)
makeStroke(frame, Color3.fromRGB(75, 85, 145), 0.48, 1.2)

-- Top colour bar
local accentBar = Instance.new("Frame")
accentBar.Size             = UDim2.new(1, 0, 0, 3)
accentBar.BackgroundColor3 = Color3.fromRGB(105, 145, 255)
accentBar.BorderSizePixel  = 0
accentBar.ZIndex           = 2
accentBar.Parent           = frame
makeCorner(accentBar, 16)

-- ── Title Bar (drag handle) ───────────────────────────────────

local titleBar = Instance.new("Frame")
titleBar.Size                 = UDim2.new(1, 0, 0, 46)
titleBar.BackgroundTransparency = 1
titleBar.ZIndex               = 3
titleBar.Parent               = frame

-- macOS-style dots
local DOT_COLORS = {
	Color3.fromRGB(255, 95,  87),
	Color3.fromRGB(255, 189, 46),
	Color3.fromRGB(40,  200, 64),
}
for i, col in ipairs(DOT_COLORS) do
	local dot = Instance.new("Frame")
	dot.Size             = UDim2.new(0, 10, 0, 10)
	dot.Position         = UDim2.new(0, 10 + (i - 1) * 16, 0.5, -5)
	dot.BackgroundColor3 = col
	dot.BorderSizePixel  = 0
	dot.ZIndex           = 4
	dot.Parent           = titleBar
	makeCorner(dot, 99)
end

local titleLabel = Instance.new("TextLabel")
titleLabel.Size                = UDim2.new(1, -90, 1, 0)
titleLabel.Position            = UDim2.new(0, 66, 0, 0)
titleLabel.Text                = "Save Point"
titleLabel.Font                = Enum.Font.GothamBold
titleLabel.TextSize            = 13
titleLabel.TextColor3          = Color3.fromRGB(210, 215, 255)
titleLabel.TextXAlignment      = Enum.TextXAlignment.Left
titleLabel.BackgroundTransparency = 1
titleLabel.ZIndex              = 4
titleLabel.Parent              = titleBar

-- Info / ? button (top-right of title bar)
local infoBtn = Instance.new("TextButton")
infoBtn.Size             = UDim2.new(0, 22, 0, 22)
infoBtn.Position         = UDim2.new(1, -30, 0.5, -11)
infoBtn.Text             = "?"
infoBtn.Font             = Enum.Font.GothamBold
infoBtn.TextSize         = 12
infoBtn.TextColor3       = Color3.fromRGB(175, 185, 255)
infoBtn.BackgroundColor3 = Color3.fromRGB(35, 38, 72)
infoBtn.BorderSizePixel  = 0
infoBtn.AutoButtonColor  = false
infoBtn.ZIndex           = 5
infoBtn.Parent           = titleBar
makeCorner(infoBtn, 99)
makeStroke(infoBtn, Color3.fromRGB(95, 110, 210), 0.5, 1)

-- Divider under title
local divider = Instance.new("Frame")
divider.Size                 = UDim2.new(1, -24, 0, 1)
divider.Position             = UDim2.new(0, 12, 0, 46)
divider.BackgroundColor3     = Color3.fromRGB(255, 255, 255)
divider.BackgroundTransparency = 0.87
divider.BorderSizePixel      = 0
divider.Parent               = frame

-- Status line
local statusLabel = Instance.new("TextLabel")
statusLabel.Size                = UDim2.new(1, -24, 0, 20)
statusLabel.Position            = UDim2.new(0, 12, 0, 54)
statusLabel.Text                = "No save point set."
statusLabel.Font                = Enum.Font.Gotham
statusLabel.TextSize            = 11
statusLabel.TextColor3          = Color3.fromRGB(115, 120, 165)
statusLabel.TextXAlignment      = Enum.TextXAlignment.Left
statusLabel.BackgroundTransparency = 1
statusLabel.ZIndex              = 3
statusLabel.Parent              = frame

-- ── Button Factory ───────────────────────────────────────────

local function makeButton(yPos, labelText, baseCol, hoverCol, strokeCol)
	local btn = Instance.new("TextButton")
	btn.Size             = UDim2.new(1, -24, 0, 44)
	btn.Position         = UDim2.new(0, 12, 0, yPos)
	btn.Text             = ""
	btn.BackgroundColor3 = baseCol
	btn.BorderSizePixel  = 0
	btn.AutoButtonColor  = false
	btn.ZIndex           = 3
	btn.Parent           = frame
	makeCorner(btn, 10)
	makeStroke(btn, strokeCol, 0.52, 1)

	local lbl = Instance.new("TextLabel")
	lbl.Size                = UDim2.new(1, 0, 1, 0)
	lbl.Text                = labelText
	lbl.Font                = Enum.Font.GothamSemibold
	lbl.TextSize            = 13
	lbl.TextColor3          = Color3.fromRGB(235, 238, 255)
	lbl.BackgroundTransparency = 1
	lbl.ZIndex              = 4
	lbl.Parent              = btn

	local tweenIn  = TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = hoverCol })
	local tweenOut = TweenService:Create(btn, TweenInfo.new(0.2),  { BackgroundColor3 = baseCol  })

	btn.MouseEnter:Connect(function() tweenIn:Play()  end)
	btn.MouseLeave:Connect(function() tweenOut:Play() end)

	btn.MouseButton1Down:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.07), { Size = UDim2.new(1, -28, 0, 41) }):Play()
	end)
	btn.MouseButton1Up:Connect(function()
		TweenService:Create(btn, TweenInfo.new(0.12), { Size = UDim2.new(1, -24, 0, 44) }):Play()
	end)

	return btn, lbl
end

local saveBtn, saveLbl = makeButton(
	82,
	"⬡  Set Save Point",
	Color3.fromRGB(26, 52, 128),
	Color3.fromRGB(52, 98, 218),
	Color3.fromRGB(90, 130, 255)
)

local tpBtn, tpLbl = makeButton(
	136,
	"⟶  Teleport to Save",
	Color3.fromRGB(16, 78, 44),
	Color3.fromRGB(28, 155, 76),
	Color3.fromRGB(48, 210, 108)
)

-- Credit
local credit = Instance.new("TextLabel")
credit.Size                = UDim2.new(1, 0, 0, 18)
credit.Position            = UDim2.new(0, 0, 1, -21)
credit.Text                = "Made by: CheesePizzaLover"
credit.Font                = Enum.Font.Gotham
credit.TextSize            = 10
credit.TextColor3          = Color3.fromRGB(85, 88, 130)
credit.BackgroundTransparency = 1
credit.ZIndex              = 3
credit.Parent              = frame

-- ── Instructions Popup ───────────────────────────────────────

local popup = Instance.new("Frame")
popup.Size             = UDim2.new(0, 244, 0, 220)
popup.Position         = UDim2.new(0, 0, 1, 10)
popup.BackgroundColor3 = Color3.fromRGB(12, 12, 20)
popup.BorderSizePixel  = 0
popup.ZIndex           = 10
popup.Visible          = false
popup.Parent           = frame
makeCorner(popup, 14)
makeStroke(popup, Color3.fromRGB(78, 88, 160), 0.44, 1.2)

local popupAccent = Instance.new("Frame")
popupAccent.Size             = UDim2.new(1, 0, 0, 3)
popupAccent.BackgroundColor3 = Color3.fromRGB(105, 145, 255)
popupAccent.BorderSizePixel  = 0
popupAccent.ZIndex           = 11
popupAccent.Parent           = popup
makeCorner(popupAccent, 14)

local popupTitle = Instance.new("TextLabel")
popupTitle.Size                = UDim2.new(1, -16, 0, 34)
popupTitle.Position            = UDim2.new(0, 12, 0, 8)
popupTitle.Text                = "How to Use"
popupTitle.Font                = Enum.Font.GothamBold
popupTitle.TextSize            = 13
popupTitle.TextColor3          = Color3.fromRGB(210, 215, 255)
popupTitle.TextXAlignment      = Enum.TextXAlignment.Left
popupTitle.BackgroundTransparency = 1
popupTitle.ZIndex              = 11
popupTitle.Parent              = popup

local popupDiv = Instance.new("Frame")
popupDiv.Size                 = UDim2.new(1, -20, 0, 1)
popupDiv.Position             = UDim2.new(0, 10, 0, 42)
popupDiv.BackgroundColor3     = Color3.fromRGB(255, 255, 255)
popupDiv.BackgroundTransparency = 0.87
popupDiv.BorderSizePixel      = 0
popupDiv.ZIndex               = 11
popupDiv.Parent               = popup

local popupBody = Instance.new("TextLabel")
popupBody.Size                = UDim2.new(1, -22, 1, -56)
popupBody.Position            = UDim2.new(0, 11, 0, 50)
popupBody.Font                = Enum.Font.Gotham
popupBody.TextSize            = 11.5
popupBody.TextColor3          = Color3.fromRGB(165, 170, 218)
popupBody.TextXAlignment      = Enum.TextXAlignment.Left
popupBody.TextYAlignment      = Enum.TextYAlignment.Top
popupBody.BackgroundTransparency = 1
popupBody.TextWrapped         = true
popupBody.ZIndex              = 11
popupBody.Parent              = popup
popupBody.Text = 
	"1.  Stand where you want to save.\n" ..
	"\n" ..
	"2.  Press  ⬡ Set Save Point.\n" ..
	"\n" ..
	"3.  Go anywhere in the map.\n" ..
	"\n" ..
	"4.  Press  ⟶ Teleport to Save.\n" ..
	"\n" ..
	"⚠  Teleporting far away?\n" ..
	"    Spam the button 3–5 times.\n" ..
	"    Roblox can fight the position\n" ..
	"    — repeated presses force it."

-- Toggle popup open/closed
local popupOpen = false
infoBtn.MouseButton1Click:Connect(function()
	popupOpen = not popupOpen
	popup.Visible   = popupOpen
	infoBtn.Text    = popupOpen and "✕" or "?"
	infoBtn.TextColor3 = popupOpen
		and Color3.fromRGB(255, 110, 110)
		or  Color3.fromRGB(175, 185, 255)
end)

-- ── Drag Logic ───────────────────────────────────────────────

local dragging, dragStart, startPos = false, nil, nil

titleBar.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging  = true
		dragStart = input.Position
		startPos  = frame.Position
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if not dragging then return end
	if input.UserInputType == Enum.UserInputType.MouseMovement
		or input.UserInputType == Enum.UserInputType.Touch then
		local d = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale, startPos.X.Offset + d.X,
			startPos.Y.Scale, startPos.Y.Offset + d.Y
		)
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1
		or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

-- ── Feedback Helper ──────────────────────────────────────────

local function flash(lbl, msg, col, resetMsg)
	lbl.Text      = msg
	lbl.TextColor3 = col
	task.wait(1.5)
	lbl.Text      = resetMsg
	lbl.TextColor3 = Color3.fromRGB(235, 238, 255)
end

-- ── Core Logic ───────────────────────────────────────────────

local savedCFrame = nil

saveBtn.MouseButton1Click:Connect(function()
	local hrp = getCharParts()
	if not hrp then return end

	savedCFrame = hrp.CFrame

	local p = hrp.Position
	statusLabel.Text = string.format(
		"Saved: %d, %d, %d",
		math.floor(p.X), math.floor(p.Y), math.floor(p.Z)
	)
	statusLabel.TextColor3 = Color3.fromRGB(80, 210, 140)

	flash(saveLbl, "✓  Position Saved", Color3.fromRGB(90, 255, 160), "⬡  Set Save Point")

	statusLabel.TextColor3 = Color3.fromRGB(115, 120, 165)
end)

tpBtn.MouseButton1Click:Connect(function()
	if not savedCFrame then
		flash(tpLbl, "✗  No Save Set", Color3.fromRGB(255, 100, 100), "⟶  Teleport to Save")
		return
	end

	local hrp, hum = getCharParts()
	if not hrp or not hum then return end

	-- Freeze humanoid so server physics doesn't snap back
	local prevWalk = hum.WalkSpeed
	local prevJump = hum.JumpPower
	hum.WalkSpeed = 0
	hum.JumpPower = 0

	local target = savedCFrame + Vector3.new(0, 3, 0)

	-- Apply across 3 physics frames to beat server correction
	for _ = 1, 3 do
		hrp.AssemblyLinearVelocity  = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = target
		task.wait()
	end

	-- Restore movement
	hum.WalkSpeed = prevWalk
	hum.JumpPower = prevJump

	flash(tpLbl, "✓  Teleported!", Color3.fromRGB(90, 255, 160), "⟶  Teleport to Save")
end)
