-- DTEX GALAXY V7.5 (FUN DEV HUB)

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local lp = Players.LocalPlayer
local char = lp.Character or lp.CharacterAdded:Wait()
local hum = char:WaitForChild("Humanoid")

------------------------------------------------
-- VALUES
------------------------------------------------
local speed = 16
local jump = 50

local infJump = false
local esp = false
local reverse = false
local freeze = false

------------------------------------------------
-- GUI
------------------------------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "DtexGalaxyV7_5"
gui.ResetOnSpawn = false
gui.Parent = lp:WaitForChild("PlayerGui")

------------------------------------------------
-- DRAG BUTTON 💩
------------------------------------------------
local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0,55,0,55)
openBtn.Position = UDim2.new(0,20,0.5,-25)
openBtn.BackgroundColor3 = Color3.fromRGB(255,255,255)
openBtn.Text = "💩"
openBtn.TextSize = 20
openBtn.Parent = gui
Instance.new("UICorner", openBtn).CornerRadius = UDim.new(0,10)

local dragging, startPos, startDrag

openBtn.InputBegan:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        startDrag = i.Position
        startPos = openBtn.Position
    end
end)

openBtn.InputEnded:Connect(function()
    dragging = false
end)

UIS.InputChanged:Connect(function(i)
    if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
        local delta = i.Position - startDrag
        openBtn.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

------------------------------------------------
-- MAIN FRAME
------------------------------------------------
local frame = Instance.new("Frame")
frame.Size = UDim2.new(0,260,0,320)
frame.Position = UDim2.new(0.5,-130,0.5,-160)
frame.BackgroundColor3 = Color3.fromRGB(18,18,18)
frame.Visible = false
frame.Parent = gui

Instance.new("UICorner", frame).CornerRadius = UDim.new(0,12)

local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(255,255,255)

------------------------------------------------
-- OPEN ANIMATION
------------------------------------------------
local function open()
    frame.Visible = true
    frame.Size = UDim2.new(0,0,0,0)

    TweenService:Create(frame, TweenInfo.new(0.25), {
        Size = UDim2.new(0,260,0,320)
    }):Play()
end

local function close()
    local t = TweenService:Create(frame, TweenInfo.new(0.2), {
        Size = UDim2.new(0,0,0,0)
    })
    t:Play()
    t.Completed:Wait()
    frame.Visible = false
end

openBtn.MouseButton1Click:Connect(function()
    if frame.Visible then close() else open() end
end)

------------------------------------------------
-- APPLY STATS
------------------------------------------------
local function apply()
    hum.WalkSpeed = speed
    hum.JumpPower = jump
end

------------------------------------------------
-- SPEED / JUMP
------------------------------------------------
local function adjust(name, y, get, set, step)
    local f = Instance.new("Frame")
    f.Size = UDim2.new(0.9,0,0,32)
    f.Position = UDim2.new(0.05,0,0,y)
    f.BackgroundColor3 = Color3.fromRGB(30,30,30)
    f.Parent = frame
    Instance.new("UICorner", f)

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(0.4,0,1,0)
    label.BackgroundTransparency = 1
    label.Text = name
    label.TextColor3 = Color3.fromRGB(255,255,255)
    label.Parent = f

    local minus = Instance.new("TextButton")
    minus.Size = UDim2.new(0,25,0,22)
    minus.Position = UDim2.new(0.45,0,0.2,0)
    minus.Text = "-"
    minus.Parent = f

    local value = Instance.new("TextLabel")
    value.Size = UDim2.new(0,50,1,0)
    value.Position = UDim2.new(0.6,0,0,0)
    value.BackgroundTransparency = 1
    value.TextColor3 = Color3.fromRGB(255,255,255)
    value.Text = tostring(get())
    value.Parent = f

    local plus = Instance.new("TextButton")
    plus.Size = UDim2.new(0,25,0,22)
    plus.Position = UDim2.new(0.8,0,0.2,0)
    plus.Text = "+"
    plus.Parent = f

    minus.MouseButton1Click:Connect(function()
        set(-step)
        value.Text = tostring(get())
        apply()
    end)

    plus.MouseButton1Click:Connect(function()
        set(step)
        value.Text = tostring(get())
        apply()
    end)
end

adjust("Speed", 40,
function() return speed end,
function(v)
    speed = math.clamp(speed + v, 8, 30)
end,1)

adjust("Jump", 80,
function() return jump end,
function(v)
    jump = math.clamp(jump + v, 20, 120)
end,5)

apply()

------------------------------------------------
-- INF JUMP
------------------------------------------------
UIS.JumpRequest:Connect(function()
    if infJump then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
    end
end)

------------------------------------------------
-- TOGGLE BUTTONS
------------------------------------------------
local function toggle(txt, y, cb)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0.9,0,0,30)
    b.Position = UDim2.new(0.05,0,0,y)
    b.BackgroundColor3 = Color3.fromRGB(40,40,40)
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.Text = txt.." OFF"
    b.Parent = frame
    Instance.new("UICorner", b)

    local state = false

    b.MouseButton1Click:Connect(function()
        state = not state
        b.Text = txt.." "..(state and "ON" or "OFF")
        cb(state)
    end)
end

------------------------------------------------
-- ESP
------------------------------------------------
toggle("ESP", 115, function(v)
    esp = v

    if v then
        for _,p in pairs(Players:GetPlayers()) do
            if p ~= lp and p.Character and p.Character:FindFirstChild("Head") then
                local bb = Instance.new("BillboardGui", p.Character.Head)
                bb.Size = UDim2.new(0,100,0,25)
                bb.AlwaysOnTop = true

                local t = Instance.new("TextLabel", bb)
                t.Size = UDim2.new(1,0,1,0)
                t.BackgroundTransparency = 1
                t.TextColor3 = Color3.fromRGB(0,255,0)

                RunService.RenderStepped:Connect(function()
                    if p.Character then
                        t.Text = p.Name
                    end
                end)
            end
        end
    end
end)

------------------------------------------------
-- INFINITE JUMP
------------------------------------------------
toggle("Infinite Jump", 150, function(v)
    infJump = v
end)

------------------------------------------------
-- REVERSE WALK (MICHAEL JACKSON STYLE)
------------------------------------------------
toggle("Reverse Walk", 185, function(v)
    reverse = v
end)

RunService.RenderStepped:Connect(function()
    if reverse and char and char:FindFirstChild("HumanoidRootPart") then
        local hrp = char.HumanoidRootPart
        hrp.CFrame = hrp.CFrame * CFrame.Angles(0, math.rad(180), 0)
    end
end)

------------------------------------------------
-- FREEZE ANIMATION (stand like “hack pose”)
------------------------------------------------
toggle("Freeze Pose", 220, function(v)
    freeze = v
end)

RunService.RenderStepped:Connect(function()
    if freeze and char then
        for _,v in pairs(char:GetDescendants()) do
            if v:IsA("Motor6D") then
                v.Transform = CFrame.new()
            end
        end
    end
end)

------------------------------------------------
-- RESET ALL
------------------------------------------------
local reset = Instance.new("TextButton")
reset.Size = UDim2.new(0.9,0,0,30)
reset.Position = UDim2.new(0.05,0,0,255)
reset.Text = "RESET ALL"
reset.BackgroundColor3 = Color3.fromRGB(200,60,60)
reset.Parent = frame
Instance.new("UICorner", reset)

reset.MouseButton1Click:Connect(function()
    speed = 16
    jump = 50
    infJump = false
    esp = false
    reverse = false
    freeze = false
    apply()
    frame.Visible = false
end)

------------------------------------------------
-- RESPAWN FIX
------------------------------------------------
lp.CharacterAdded:Connect(function(c)
    char = c
    hum = c:WaitForChild("Humanoid")
    apply()
end)
