local player = game.Players.LocalPlayer
local UIS = game:GetService("UserInputService")
local RS = game:GetService("RunService")


local gui = Instance.new("ScreenGui")
gui.Name = "ZaurixUI"
gui.ResetOnSpawn = false
gui.Parent = player:WaitForChild("PlayerGui")


local hue = 0
local function getColor()
	hue = (hue + 0.003) % 1
	return Color3.fromHSV(hue,1,1)
end


local open = Instance.new("TextButton", gui)
open.Size = UDim2.new(0,140,0,45)
open.Position = UDim2.new(0,20,1,-70)
open.Text = "⚡ ZAURIX"
open.BackgroundColor3 = Color3.fromRGB(20,0,40)
open.BackgroundTransparency = 0.3
open.TextColor3 = Color3.new(1,1,1)

local lockBtn = Instance.new("TextButton", gui)
lockBtn.Size = UDim2.new(0,40,0,40)
lockBtn.Position = open.Position + UDim2.new(0,150,0,0)
lockBtn.Text = "🔓"
lockBtn.BackgroundTransparency = 0.3

local locked=false

lockBtn.MouseButton1Click:Connect(function()
	locked = not locked
	lockBtn.Text = locked and "🔒" or "🔓"
end)

-- DRAG
local dragging=false
local startPos,startFrame

open.InputBegan:Connect(function(i)
	if locked then return end
	if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
		dragging=true
		startPos=i.Position
		startFrame=open.Position
	end
end)

UIS.InputChanged:Connect(function(i)
	if dragging then
		local delta=i.Position-startPos
		open.Position=UDim2.new(startFrame.X.Scale,startFrame.X.Offset+delta.X,startFrame.Y.Scale,startFrame.Y.Offset+delta.Y)
		lockBtn.Position=open.Position + UDim2.new(0,150,0,0)
	end
end)

UIS.InputEnded:Connect(function()
	dragging=false
end)

-- PANEL
local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0,380,0,240)
frame.Position = UDim2.new(0.5,-190,0.5,-120)
frame.BackgroundColor3 = Color3.fromRGB(20,0,40)
frame.BackgroundTransparency = 0.3
frame.Visible=false

-- CERRAR
local close = Instance.new("TextButton", frame)
close.Size = UDim2.new(0,30,0,30)
close.Position = UDim2.new(1,-35,0,5)
close.Text="❌"
close.ZIndex=10

-- SCROLL
local scroll = Instance.new("ScrollingFrame", frame)
scroll.Size = UDim2.new(1,0,0,140)
scroll.CanvasSize = UDim2.new(3,0,0,0)
scroll.ScrollingDirection = Enum.ScrollingDirection.X
scroll.BackgroundTransparency=1

-- CONFIG PANEL
local configPanel = Instance.new("Frame", frame)
configPanel.Size = UDim2.new(1,0,0,100)
configPanel.Position = UDim2.new(0,0,1,-100)
configPanel.BackgroundColor3 = Color3.fromRGB(30,0,60)
configPanel.BackgroundTransparency = 0.3

-- VARIABLES
local speedVal=40
local jumpVal=100
local aimbotStrength=0.1
local fovSize=120

local speedOn=false
local jumpOn=false
local aimbotOn=false
local espOn=false

local teamCheck=false
local wallCheck=false

-- DRAW
local fov = Drawing.new("Circle")
fov.Filled = false
fov.Thickness = 2
fov.Transparency = 1
fov.NumSides = 100
fov.Visible = false

local cross = Drawing.new("Circle")
cross.Radius = 4
cross.Filled = true
cross.Transparency = 1
cross.NumSides = 20
cross.Visible = false

-- SLIDER
local function slider(parent,text,min,max,default,callback,posY)
	local label = Instance.new("TextLabel", parent)
	label.Position = UDim2.new(0,10,0,posY)
	label.Size = UDim2.new(1,-20,0,20)
	label.Text = text..": "..default
	label.BackgroundTransparency=1
	label.TextColor3=Color3.new(1,1,1)
	
	local bar = Instance.new("Frame", parent)
	bar.Position = UDim2.new(0,10,0,posY+25)
	bar.Size = UDim2.new(1,-20,0,8)
	bar.BackgroundColor3 = Color3.fromRGB(60,0,100)
	bar.BackgroundTransparency = 0.3
	
	local fill = Instance.new("Frame", bar)
	fill.Size = UDim2.new((default-min)/(max-min),0,1,0)
	fill.BackgroundColor3 = Color3.fromRGB(140,0,255)
	
	local dragging=false
	
	local function update(input)
		local x=(input.Position.X-bar.AbsolutePosition.X)/bar.AbsoluteSize.X
		x=math.clamp(x,0,1)
		fill.Size=UDim2.new(x,0,1,0)
		local val=math.floor(min+(max-min)*x)
		label.Text=text..": "..val
		callback(val)
	end
	
	bar.InputBegan:Connect(function(i)
		if i.UserInputType==Enum.UserInputType.MouseButton1 or i.UserInputType==Enum.UserInputType.Touch then
			dragging=true
			update(i)
		end
	end)
	
	UIS.InputChanged:Connect(function(i)
		if dragging then update(i) end
	end)
	
	UIS.InputEnded:Connect(function()
		dragging=false
	end)
end

-- LIMPIAR CONFIG
local function clearConfig()
	for _,v in pairs(configPanel:GetChildren()) do
		if v:IsA("GuiObject") then v:Destroy() end
	end
end

-- MÓDULOS
local function module(name,x,callback)
	local m = Instance.new("Frame", scroll)
	m.Size = UDim2.new(0,140,0,120)
	m.Position = UDim2.new(0,x,0,10)
	m.BackgroundColor3 = Color3.fromRGB(50,0,90)
	m.BackgroundTransparency = 0.3
	
	local btn = Instance.new("TextButton", m)
	btn.Size=UDim2.new(1,0,0,30)
	btn.Text=name.." 🔴"
	btn.BackgroundTransparency = 0.3
	
	local gear = Instance.new("TextButton", m)
	gear.Size=UDim2.new(0,30,0,30)
	gear.Position=UDim2.new(1,-30,0,0)
	gear.Text="⚙️"
	gear.BackgroundTransparency = 0.3
	
	local state=false
	
	btn.MouseButton1Click:Connect(function()
		state=not state
		btn.Text=name.." "..(state and "🟢" or "🔴")
		callback(state)
	end)
	
	return gear
end

-- ESP
module("ESP",0,function(v)
	espOn=v
end)

task.spawn(function()
	while true do
		if espOn then
			for _,p in pairs(game.Players:GetPlayers()) do
				if p~=player and p.Character and p.Character:FindFirstChild("Head") then
					if not p.Character:FindFirstChild("Highlight") then
						local h=Instance.new("Highlight")
						h.FillColor=Color3.fromRGB(140,0,255)
						h.OutlineColor=Color3.fromRGB(255,255,255)
						h.Parent=p.Character
					end
				end
			end
		else
			for _,p in pairs(game.Players:GetPlayers()) do
				if p.Character and p.Character:FindFirstChild("Highlight") then
					p.Character.Highlight:Destroy()
				end
			end
		end
		task.wait(0.5)
	end
end)

-- SPEED
local spGear = module("SPEED",150,function(v) speedOn=v end)
spGear.MouseButton1Click:Connect(function()
	clearConfig()
	slider(configPanel,"Speed",20,120,40,function(v) speedVal=v end,0)
end)

-- JUMP
local jGear = module("JUMP",300,function(v) jumpOn=v end)
jGear.MouseButton1Click:Connect(function()
	clearConfig()
	slider(configPanel,"Jump",50,200,100,function(v) jumpVal=v end,0)
end)

-- WALLCHECK
local function isVisible(target)
	local origin = workspace.CurrentCamera.CFrame.Position
	local direction = (target.Position - origin)

	local params = RaycastParams.new()
	params.FilterDescendantsInstances = {player.Character}
	params.FilterType = Enum.RaycastFilterType.Blacklist

	local ray = workspace:Raycast(origin, direction, params)

	if ray then
		return ray.Instance:IsDescendantOf(target.Parent)
	end
	
	return true
end

-- AIMBOT
local aGear = module("AIM",450,function(v)
	aimbotOn=v
	cross.Visible=v
	fov.Visible=v
end)

aGear.MouseButton1Click:Connect(function()
	clearConfig()
	
	slider(configPanel,"Fuerza",1,20,10,function(v)
		aimbotStrength = v/20
	end,0)
	
	slider(configPanel,"FOV",50,300,120,function(v)
		fovSize=v
	end,40)
	
	local teamBtn = Instance.new("TextButton", configPanel)
	teamBtn.Size=UDim2.new(0.5,0,0,30)
	teamBtn.Position=UDim2.new(0,0,1,-30)
	teamBtn.Text="Team OFF"
	teamBtn.BackgroundTransparency = 0.3
	
	teamBtn.MouseButton1Click:Connect(function()
		teamCheck=not teamCheck
		teamBtn.Text="Team "..(teamCheck and "ON" or "OFF")
	end)
	
	local wallBtn = Instance.new("TextButton", configPanel)
	wallBtn.Size=UDim2.new(0.5,0,0,30)
	wallBtn.Position=UDim2.new(0.5,0,1,-30)
	wallBtn.Text="Wall OFF"
	wallBtn.BackgroundTransparency = 0.3
	
	wallBtn.MouseButton1Click:Connect(function()
		wallCheck=not wallCheck
		wallBtn.Text="Wall "..(wallCheck and "ON" or "OFF")
	end)
end)

-- LOOP (FOV FIX)
RS.RenderStepped:Connect(function()
	local cam=workspace.CurrentCamera
	
	local c=getColor()
	fov.Color=c
	cross.Color=c
	
	frame.BackgroundColor3 = c:Lerp(Color3.new(0,0,0),0.7)
	configPanel.BackgroundColor3 = c:Lerp(Color3.new(0,0,0),0.6)
	
	cross.Position=Vector2.new(cam.ViewportSize.X/2,cam.ViewportSize.Y/2)
	
	fov.Position = Vector2.new(cam.ViewportSize.X/2, cam.ViewportSize.Y/2)
	fov.Radius = fovSize
	fov.Visible = aimbotOn
	
	if player.Character and player.Character:FindFirstChild("Humanoid") then
		local h=player.Character.Humanoid
		
		h.WalkSpeed = speedOn and speedVal or 16
		
		if jumpOn then
			h.JumpPower = jumpVal
		else
			h.JumpPower = 50
		end
	end
	
	if aimbotOn then
		local closest=nil
		local dist=math.huge
		
		for _,p in pairs(game.Players:GetPlayers()) do
			if p~=player and p.Character and p.Character:FindFirstChild("Head") and p.Character:FindFirstChild("Humanoid") then
				
				if p.Character.Humanoid.Health <= 0 then continue end
				if teamCheck and p.Team==player.Team then continue end
				
				local pos,vis=cam:WorldToViewportPoint(p.Character.Head.Position)
				
				if vis then
					local mag=(Vector2.new(pos.X,pos.Y)-cross.Position).Magnitude
					
					if mag<fovSize and mag<dist then
						
						if wallCheck and not isVisible(p.Character.Head) then
							continue
						end
						
						dist=mag
						closest=p
					end
				end
			end
		end
		
		if closest then
			local targetPos = closest.Character.Head.Position
			
			if aimbotStrength >= 0.8 then
				cam.CFrame = CFrame.new(cam.CFrame.Position,targetPos)
			else
				cam.CFrame = cam.CFrame:Lerp(
					CFrame.new(cam.CFrame.Position,targetPos),
					aimbotStrength
				)
			end
		end
	end
end)

-- RESET AL MORIR
player.CharacterAdded:Connect(function(char)
	local hum = char:WaitForChild("Humanoid")
	hum.WalkSpeed = 16
	hum.JumpPower = 50
end)

-- NOTI
local function notify()
	local n = Instance.new("TextLabel", gui)
	n.Size = UDim2.new(0,200,0,50)
	n.Position = UDim2.new(0.5,-100,0,20)
	n.Text = "✨ diviértete"
	n.BackgroundColor3 = Color3.fromRGB(30,0,60)
	n.BackgroundTransparency = 0.3
	n.TextColor3 = Color3.new(1,1,1)
	
	task.delay(2,function()
		n:Destroy()
	end)
end

-- OPEN/CLOSE
open.MouseButton1Click:Connect(function()
	frame.Visible=true
	open.Visible=false
	lockBtn.Visible=false
	notify()
end)

close.MouseButton1Click:Connect(function()
	frame.Visible=false
	open.Visible=true
	lockBtn.Visible=true
end)
