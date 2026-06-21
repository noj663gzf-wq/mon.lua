local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

-- ==================== UI ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "UnnamedEnhancements"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = player:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 380, 0, 520)
MainFrame.Position = UDim2.new(0.5, -190, 0.5, -260)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 12)

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.BackgroundColor3 = Color3.fromRGB(90, 80, 200)
Title.Text = "Unnamed Enhancements"
Title.TextColor3 = Color3.new(1,1,1)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 16
Title.Parent = MainFrame
Instance.new("UICorner", Title).CornerRadius = UDim.new(0, 12)

-- 탭 바
local TabBar = Instance.new("Frame")
TabBar.Size = UDim2.new(1, -20, 0, 45)
TabBar.Position = UDim2.new(0, 10, 0, 55)
TabBar.BackgroundTransparency = 1
TabBar.Parent = MainFrame

local TabListLayout = Instance.new("UIListLayout", TabBar)
TabListLayout.FillDirection = Enum.FillDirection.Horizontal
TabListLayout.Padding = UDim.new(0, 6)

local tabs = {}
local containers = {}

local function CreateTab(name, default)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(0, 110, 1, 0)
	btn.BackgroundColor3 = default and Color3.fromRGB(90, 80, 200) or Color3.fromRGB(30, 30, 38)
	btn.Text = name
	btn.TextColor3 = Color3.new(1,1,1)
	btn.Font = Enum.Font.GothamSemibold
	btn.TextSize = 14
	btn.Parent = TabBar
	Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
	
	local container = Instance.new("ScrollingFrame")
	container.Size = UDim2.new(1, -20, 1, -115)
	container.Position = UDim2.new(0, 10, 0, 110)
	container.BackgroundTransparency = 1
	container.ScrollBarThickness = 4
	container.Visible = default
	container.Parent = MainFrame
	
	local list = Instance.new("UIListLayout", container)
	list.Padding = UDim.new(0, 8)
	
	table.insert(tabs, btn)
	containers[name] = container
	
	btn.MouseButton1Click:Connect(function()
		for _, t in ipairs(tabs) do t.BackgroundColor3 = Color3.fromRGB(30, 30, 38) end
		btn.BackgroundColor3 = Color3.fromRGB(90, 80, 200)
		for _, c in pairs(containers) do c.Visible = false end
		container.Visible = true
	end)
	
	return container
end

local MainTab = CreateTab("Main", true)
local WorldTab = CreateTab("World", false)
local VisualTab = CreateTab("Visuals", false)

-- ==================== 토글 함수 ====================
local function CreateToggle(parent, label, default)
	local Frame = Instance.new("Frame")
	Frame.Size = UDim2.new(1, 0, 0, 50)
	Frame.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
	Frame.Parent = parent
	Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 10)
	
	local Label = Instance.new("TextLabel")
	Label.Size = UDim2.new(1, -80, 1, 0)
	Label.BackgroundTransparency = 1
	Label.Text = "   " .. label
	Label.TextColor3 = Color3.fromRGB(235, 235, 245)
	Label.Font = Enum.Font.GothamSemibold
	Label.TextSize = 15
	Label.TextXAlignment = Enum.TextXAlignment.Left
	Label.Parent = Frame
	
	local ToggleBtn = Instance.new("TextButton")
	ToggleBtn.Size = UDim2.new(0, 46, 0, 26)
	ToggleBtn.Position = UDim2.new(1, -60, 0.5, -13)
	ToggleBtn.BackgroundColor3 = default and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(55, 55, 65)
	ToggleBtn.Text = ""
	ToggleBtn.Parent = Frame
	Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)
	
	local enabled = default
	
	ToggleBtn.MouseButton1Click:Connect(function()
		enabled = not enabled
		ToggleBtn.BackgroundColor3 = enabled and Color3.fromRGB(80, 200, 120) or Color3.fromRGB(55, 55, 65)
	end)
	
	return function() return enabled end
end

-- ==================== 토글 생성 ====================
local getSlingshot = CreateToggle(MainTab, "슬링샷 TP", false)
local getTpLock    = CreateToggle(MainTab, "TP락", false)
local getVoid      = CreateToggle(MainTab, "보이드 스팸", false)
local getAimHack   = CreateToggle(MainTab, "에임핵", false)

local getWalkSpeed = CreateToggle(WorldTab, "월드 스피드", false)
local getNoGravity = CreateToggle(WorldTab, "무중력", false)
local getInfJump   = CreateToggle(WorldTab, "무한 점프", false)

local getESPBox   = CreateToggle(VisualTab, "ESP 박스", false)
local getNameESP  = CreateToggle(VisualTab, "이름 ESP", false)
local getTracers  = CreateToggle(VisualTab, "트레이서", false)

-- ==================== ESP ====================
local ESP = {}

local function CreateESP(plr)
	if plr == player then return end
	local box = Drawing.new("Square")
	box.Thickness = 2; box.Filled = false; box.Transparency = 1; box.Color = Color3.fromRGB(255, 50, 50)
	local name = Drawing.new("Text")
	name.Size = 16; name.Center = true; name.Outline = true; name.Color = Color3.fromRGB(255, 255, 255)
	local tracer = Drawing.new("Line")
	tracer.Thickness = 2; tracer.Color = Color3.fromRGB(0, 255, 255); tracer.Transparency = 1
	ESP[plr] = {Box = box, Name = name, Tracer = tracer}
end

local function UpdateESP()
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr == player then continue end
		local char = plr.Character
		if not char then continue end
		local root = char:FindFirstChild("HumanoidRootPart")
		local head = char:FindFirstChild("Head")
		local hum = char:FindFirstChild("Humanoid")
		if not root or not head or not hum or hum.Health <= 0 then continue end
		
		local screenPos, onScreen = camera:WorldToViewportPoint(root.Position)
		if not onScreen then continue end
		
		local top = camera:WorldToViewportPoint(head.Position + Vector3.new(0, 2.5, 0))
		local bottom = camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
		local height = bottom.Y - top.Y
		local width = height / 2.2
		
		if ESP[plr] then
			local e = ESP[plr]
			if getESPBox() then
				e.Box.Size = Vector2.new(width, height)
				e.Box.Position = Vector2.new(top.X - width/2, top.Y)
				e.Box.Visible = true
			else e.Box.Visible = false end
			
			if getNameESP() then
				e.Name.Text = plr.Name .. " [" .. math.floor(hum.Health) .. "]"
				e.Name.Position = Vector2.new(top.X, top.Y - 22)
				e.Name.Visible = true
			else e.Name.Visible = false end
			
			if getTracers() then
				e.Tracer.From = Vector2.new(camera.ViewportSize.X/2, camera.ViewportSize.Y - 30)
				e.Tracer.To = Vector2.new(screenPos.X, screenPos.Y)
				e.Tracer.Visible = true
			else e.Tracer.Visible = false end
		end
	end
end

Players.PlayerAdded:Connect(function(plr)
	plr.CharacterAdded:Connect(function() task.wait(0.5) CreateESP(plr) end)
end)
for _, plr in ipairs(Players:GetPlayers()) do CreateESP(plr) end

-- ==================== 메인 루프 ====================
RunService.RenderStepped:Connect(function()
	UpdateESP()
	
	local char = player.Character
	if not char then return end
	local root = char:FindFirstChild("HumanoidRootPart")
	local hum = char:FindFirstChild("Humanoid")
	if not root or not hum then return end

	-- TP락
	if getTpLock() then
		local closest, minDist = nil, math.huge
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and p.Character then
				local h = p.Character:FindFirstChild("Humanoid")
				local head = p.Character:FindFirstChild("Head")
				if h and head and h.Health > 0 then
					local d = (head.Position - root.Position).Magnitude
					if d < minDist then minDist = d; closest = head end
				end
			end
		end
		if closest then root.CFrame = CFrame.new(closest.Position + Vector3.new(0, 4, 0)) end
	end

	-- 슬링샷 TP (새로운 고성능 버전으로 교체)
	if getSlingshot() then
		for _, obj in ipairs(workspace:GetDescendants()) do
			if obj:IsA("BasePart") then
				local n = obj.Name:lower()
				if (n:find("projectile") or n:find("bullet") or n:find("shot") or n:find("rock") or n:find("ball")) 
					and obj.Parent ~= char then
					
					local enemies = {}
					for _, p in ipairs(Players:GetPlayers()) do
						if p ~= player and p.Character then
							local head = p.Character:FindFirstChild("Head")
							local hum = p.Character:FindFirstChild("Humanoid")
							if head and hum and hum.Health > 0 then
								table.insert(enemies, head)
							end
						end
					end
					if #enemies > 0 then
						local target = enemies[math.random(1, #enemies)]
						obj.CFrame = CFrame.new(target.Position)
						obj.AssemblyLinearVelocity = Vector3.new(0,0,0)
						obj.Transparency = 1
					end
				end
			end
		end
	end

	-- 에임핵
	if getAimHack() then
		local closest, minDist = nil, math.huge
		local rootPos = root.Position
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= player and p.Character then
				local head = p.Character:FindFirstChild("Head")
				local hum = p.Character:FindFirstChild("Humanoid")
				if head and hum and hum.Health > 0 then
					local d = (head.Position - rootPos).Magnitude
					if d < minDist then minDist = d; closest = head end
				end
			end
		end
		if closest then
			camera.CFrame = CFrame.lookAt(camera.CFrame.Position, closest.Position)
			local lookAtCFrame = CFrame.lookAt(root.Position, closest.Position)
			root.CFrame = CFrame.new(root.Position) * lookAtCFrame.Rotation
		end
	end

	-- World
	if getVoid() then root.CFrame += Vector3.new(35000, 0, 0) end
	if getWalkSpeed() then hum.WalkSpeed = 1000 else hum.WalkSpeed = 16 end
	if getNoGravity() then root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, 0, root.AssemblyLinearVelocity.Z) end
end)

-- 무한 점프
UserInputService.InputBegan:Connect(function(input, gp)
	if gp then return end
	if input.KeyCode == Enum.KeyCode.Space and getInfJump() then
		local char = player.Character
		if char and char:FindFirstChild("Humanoid") then
			char.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
		end
	end
end)

print("✅ 슬링샷 TP 교체 완료!")
