-- Client-side Guard Script met sleepbare GUI voor Executor
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local OFFSET = Vector3.new(0, 2.5, 4)
local activeGuard = nil
local isActivated = false

local function createNoobModel()
	local model = Instance.new("Model")
	model.Name = "Guard"

	local function makePart(name, size, color)
		local part = Instance.new("Part")
		part.Name = name
		part.Size = size
		part.Color = color
		part.Material = Enum.Material.SmoothPlastic
		part.TopSurface = Enum.SurfaceType.Smooth
		part.BottomSurface = Enum.SurfaceType.Smooth
		part.Anchored = true
		part.CanCollide = false
		part.Massless = true
		part.Parent = model
		return part
	end

	local yellow = Color3.fromRGB(245, 205, 48)
	local blue   = Color3.fromRGB(13, 105, 172)
	local green  = Color3.fromRGB(75, 151, 75)

	local torso    = makePart("Torso", Vector3.new(2, 2, 1), yellow)
	local head     = makePart("Head", Vector3.new(1.25, 1.25, 1.25), yellow)
	local leftArm  = makePart("Left Arm", Vector3.new(1, 2, 1), green)
	local rightArm = makePart("Right Arm", Vector3.new(1, 2, 1), green)
	local leftLeg  = makePart("Left Leg", Vector3.new(1, 2, 1), blue)
	local rightLeg = makePart("Right Leg", Vector3.new(1, 2, 1), blue)

	local headMesh = Instance.new("SpecialMesh")
	headMesh.MeshType = Enum.MeshType.Head
	headMesh.Scale = Vector3.new(1.25, 1.25, 1.25)
	headMesh.Parent = head

	model.PrimaryPart = torso
	return model, torso, head, leftArm, rightArm, leftLeg, rightLeg
end

local function sayBubble(model, text)
	local head = model:FindFirstChild("Head")
	if not head then return end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "GuardChat"
	billboard.Size = UDim2.new(0, 150, 0, 50)
	billboard.StudsOffset = Vector3.new(0, 2, 0)
	billboard.Adornee = head
	billboard.Parent = head

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	label.BackgroundTransparency = 0.1
	label.Text = text
	label.TextColor3 = Color3.fromRGB(0, 0, 0)
	label.TextScaled = true
	label.Font = Enum.Font.GothamBold
	label.Parent = billboard

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = label

	task.delay(2.5, function()
		if billboard and billboard.Parent then
			billboard:Destroy()
		end
	end)
end

local function stopGuard()
	if activeGuard then
		if activeGuard.connection then
			activeGuard.connection:Disconnect()
		end
		if activeGuard.model then
			activeGuard.model:Destroy()
		end
		activeGuard = nil
	end
end

local function spawnGuard()
	stopGuard()

	local character = LocalPlayer.Character
	local hrp = character and character:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	local model, torso, head, leftArm, rightArm, leftLeg, rightLeg = createNoobModel()
	model.Parent = workspace

	local baseArmOffsetL = CFrame.new(-1.5, 0, 0)
	local baseArmOffsetR = CFrame.new(1.5, 0, 0)
	local baseLegOffsetL = CFrame.new(-0.5, -2, 0)
	local baseLegOffsetR = CFrame.new(0.5, -2, 0)
	local baseHeadOffset = CFrame.new(0, 1.625, 0)

	local spawnCF = CFrame.new(hrp.Position + Vector3.new(0, -12, 0))
	torso.CFrame = spawnCF
	head.CFrame = spawnCF * baseHeadOffset
	leftArm.CFrame = spawnCF * baseArmOffsetL
	rightArm.CFrame = spawnCF * baseArmOffsetR
	leftLeg.CFrame = spawnCF * baseLegOffsetL
	rightLeg.CFrame = spawnCF * baseLegOffsetR

	local data = {
		model = model,
		torso = torso,
		head = head,
		leftArm = leftArm,
		rightArm = rightArm,
		leftLeg = leftLeg,
		rightLeg = rightLeg,
		target = nil,
		connection = nil,
		rising = true,
		riseAlpha = 0,
		following = true,
		returning = false,
	}

	local t = 0
	local flyBlend = 0

	data.connection = RunService.Heartbeat:Connect(function(dt)
		if not model.Parent then return end
		local char = LocalPlayer.Character
		local playerHRP = char and char:FindFirstChild("HumanoidRootPart")
		if not playerHRP then return end

		t = t + dt * 1.8
		local breath = math.sin(t) * 0.04
		local sway = math.sin(t * 0.7) * 0.06
		local armWave = math.sin(t * 1.2) * 0.08
		local flyWave = math.sin(t * 6) * 0.12

		if data.rising then
			data.riseAlpha = data.riseAlpha + dt * 4.5
			local alpha = math.clamp(data.riseAlpha, 0, 1)
			local smooth = 1 - (1 - alpha) * (1 - alpha)

			local groundPos = playerHRP.Position + Vector3.new(0, -12, 0)
			local behindCF = playerHRP.CFrame * CFrame.new(OFFSET) * CFrame.Angles(0, math.rad(180), 0)
			local currentPos = groundPos:Lerp(behindCF.Position, smooth)

			local standCF = CFrame.new(currentPos) * behindCF.Rotation
			local torsoCF = standCF

			torso.CFrame = torsoCF
			head.CFrame = torsoCF * baseHeadOffset
			leftArm.CFrame = torsoCF * baseArmOffsetL * CFrame.Angles(math.rad(-70), math.rad(10), math.rad(-15))
			rightArm.CFrame = torsoCF * baseArmOffsetR * CFrame.Angles(math.rad(-75), math.rad(-10), math.rad(18))
			leftLeg.CFrame = torsoCF * baseLegOffsetL * CFrame.Angles(math.rad(15), 0, math.rad(-4))
			rightLeg.CFrame = torsoCF * baseLegOffsetR * CFrame.Angles(math.rad(10), 0, math.rad(4))

			if alpha >= 1 then
				data.rising = false
				sayBubble(model, "Hey boss!")
			end
			return
		end

		if data.returning then
			local targetCF = playerHRP.CFrame * CFrame.new(OFFSET) * CFrame.Angles(0, math.rad(180), 0)
			local myPos = torso.Position
			local targetPos = targetCF.Position
			local dist = (targetPos - myPos).Magnitude

			if dist <= 4 then
				data.returning = false
				data.following = true
			else
				local dir = (targetPos - myPos).Unit
				local newPos = myPos + dir * math.clamp(dt * 45, 0, dist)
				local flyCF = CFrame.lookAt(newPos, targetPos) * CFrame.Angles(0, math.rad(180), 0) * CFrame.Angles(math.rad(55), 0, 0)
				torso.CFrame = flyCF

				local torsoCF = torso.CFrame
				head.CFrame = torsoCF * baseHeadOffset * CFrame.Angles(math.rad(-15), math.rad(4), 0)
				leftArm.CFrame = torsoCF * baseArmOffsetL * CFrame.Angles(math.rad(-160), 0, math.rad(-5))
				rightArm.CFrame = torsoCF * baseArmOffsetR * CFrame.Angles(math.rad(-160), 0, math.rad(5))
				leftLeg.CFrame = torsoCF * baseLegOffsetL * CFrame.Angles(math.rad(-10), 0, 0)
				rightLeg.CFrame = torsoCF * baseLegOffsetR * CFrame.Angles(math.rad(-10), 0, 0)
				return
			end
		end

		if data.target and data.target.Character then
			local targetHRP = data.target.Character:FindFirstChild("HumanoidRootPart")
			if targetHRP then
				local targetPos = targetHRP.Position
				local myPos = torso.Position
				local dir = (targetPos - myPos)
				local dist = dir.Magnitude

				if dist > 4 then
					local dirUnit = dir.Unit
					local newPos = myPos + dirUnit * math.clamp(dt * 45, 0, dist)
					local flyCF = CFrame.lookAt(newPos, targetPos) * CFrame.Angles(0, math.rad(180), 0) * CFrame.Angles(math.rad(55), 0, 0)
					torso.CFrame = flyCF

					local torsoCF = torso.CFrame
					head.CFrame = torsoCF * baseHeadOffset * CFrame.Angles(math.rad(-15), math.rad(4), 0)
					leftArm.CFrame = torsoCF * baseArmOffsetL * CFrame.Angles(math.rad(-160), 0, math.rad(-5))
					rightArm.CFrame = torsoCF * baseArmOffsetR * CFrame.Angles(math.rad(-160), 0, math.rad(5))
					leftLeg.CFrame = torsoCF * baseLegOffsetL * CFrame.Angles(math.rad(-10), 0, 0)
					rightLeg.CFrame = torsoCF * baseLegOffsetR * CFrame.Angles(math.rad(-10), 0, 0)
				else
					local torsoCF = CFrame.lookAt(myPos, targetPos) * CFrame.Angles(0, math.rad(180), 0)
					torso.CFrame = torsoCF
					head.CFrame = torsoCF * baseHeadOffset * CFrame.Angles(math.rad(-10), 0, 0)

					local punch = math.sin(t * 25) * 0.5
					leftArm.CFrame = torsoCF * baseArmOffsetL * CFrame.Angles(math.rad(-120) + punch, math.rad(10), math.rad(-10))
					rightArm.CFrame = torsoCF * baseArmOffsetR * CFrame.Angles(math.rad(-120) - punch, math.rad(-10), math.rad(10))
					leftLeg.CFrame = torsoCF * baseLegOffsetL * CFrame.Angles(math.rad(15), 0, math.rad(-4))
					rightLeg.CFrame = torsoCF * baseLegOffsetR * CFrame.Angles(math.rad(10), 0, math.rad(4))
				end
				return
			end
		end

		if not data.following and not data.returning then
			local torsoCF = torso.CFrame
			head.CFrame = torsoCF * baseHeadOffset * CFrame.Angles(breath, math.rad(4), 0)
			local lStill = CFrame.Angles(math.rad(-70) + breath + armWave, math.rad(10), math.rad(-15) + sway)
			local rStill = CFrame.Angles(math.rad(-75) - breath - armWave, math.rad(-10), math.rad(18) - sway)
			leftArm.CFrame = torsoCF * baseArmOffsetL * lStill
			rightArm.CFrame = torsoCF * baseArmOffsetR * rStill
			leftLeg.CFrame = torsoCF * baseLegOffsetL * CFrame.Angles(math.rad(15), 0, math.rad(-4))
			rightLeg.CFrame = torsoCF * baseLegOffsetR * CFrame.Angles(math.rad(10), 0, math.rad(4))
			return
		end

		local targetCF = playerHRP.CFrame * CFrame.new(OFFSET) * CFrame.Angles(0, math.rad(180), 0)
		local myPos = torso.Position
		local targetPos = targetCF.Position
		local distToPlayer = (targetPos - myPos).Magnitude

		if distToPlayer > 50 then
			local dir = (targetPos - myPos).Unit
			local newPos = myPos + dir * math.clamp(dt * 80, 0, distToPlayer)
			local flyCF = CFrame.lookAt(newPos, targetPos) * CFrame.Angles(0, math.rad(180), 0) * CFrame.Angles(math.rad(55), 0, 0)
			torso.CFrame = flyCF

			local torsoCF = torso.CFrame
			head.CFrame = torsoCF * baseHeadOffset * CFrame.Angles(math.rad(-15), math.rad(4), 0)
			leftArm.CFrame = torsoCF * baseArmOffsetL * CFrame.Angles(math.rad(-160), 0, math.rad(-5))
			rightArm.CFrame = torsoCF * baseArmOffsetR * CFrame.Angles(math.rad(-160), 0, math.rad(5))
			leftLeg.CFrame = torsoCF * baseLegOffsetL * CFrame.Angles(math.rad(-10), 0, 0)
			rightLeg.CFrame = torsoCF * baseLegOffsetR * CFrame.Angles(math.rad(-10), 0, 0)
			flyBlend = 1
			return
		end

		local velocity = playerHRP.AssemblyLinearVelocity
		local speed = Vector3.new(velocity.X, 0, velocity.Z).Magnitude
		local isMoving = speed > 2 or distToPlayer > 6

		local targetBlend = isMoving and 1 or 0
		flyBlend = flyBlend + (targetBlend - flyBlend) * math.clamp(dt * 12, 0, 1)

		local standCF = playerHRP.CFrame * CFrame.new(OFFSET) * CFrame.Angles(0, math.rad(180), 0)
		local flyTilt = CFrame.Angles(math.rad(55) * flyBlend, 0, 0)
		local torsoCF = standCF * flyTilt

		torso.CFrame = torsoCF
		head.CFrame = torsoCF * baseHeadOffset
			* CFrame.Angles(math.rad(-15) * flyBlend + breath, math.rad(4), 0)

		local lStill = CFrame.Angles(math.rad(-70) + breath + armWave, math.rad(10), math.rad(-15) + sway)
		local lFly   = CFrame.Angles(math.rad(-160) + flyWave, 0, math.rad(-5))
		leftArm.CFrame = torsoCF * baseArmOffsetL * lStill:Lerp(lFly, flyBlend)

		local rStill = CFrame.Angles(math.rad(-75) - breath - armWave, math.rad(-10), math.rad(18) - sway)
		local rFly   = CFrame.Angles(math.rad(-160) - flyWave, 0, math.rad(5))
		rightArm.CFrame = torsoCF * baseArmOffsetR * rStill:Lerp(rFly, flyBlend)

		local llStill = CFrame.Angles(math.rad(15) + breath * 0.8, 0, math.rad(-4))
		local llFly   = CFrame.Angles(math.rad(-10) + flyWave * 0.5, 0, 0)
		leftLeg.CFrame = torsoCF * baseLegOffsetL * llStill:Lerp(llFly, flyBlend)

		local rlStill = CFrame.Angles(math.rad(10) - breath * 0.8, 0, math.rad(4))
		local rlFly   = CFrame.Angles(math.rad(-10) - flyWave * 0.5, 0, 0)
		rightLeg.CFrame = torsoCF * baseLegOffsetR * rlStill:Lerp(rlFly, flyBlend)
	end)

	activeGuard = data
end

LocalPlayer.Chatted:Connect(function(message)
	local msg = string.lower(message)

	if msg == "/jojo come" or msg == "/jojo summon" then
		if not isActivated then
			isActivated = true
			spawnGuard()
		end
	elseif msg == "/jojo desummon" or msg == "/jojo stop" then
		isActivated = false
		stopGuard()
	elseif msg == "/jojo stand" then
		if activeGuard then
			activeGuard.following = false
			activeGuard.returning = false
		end
	elseif msg == "/jojo follow" then
		if activeGuard then
			activeGuard.following = false
			activeGuard.returning = true
		end
	elseif string.sub(msg, 1, 11) == "/jojo fight" then
		local targetName = string.sub(message, 13)
		local targetPlayer = Players:FindFirstChild(targetName)
		if targetPlayer and activeGuard then
			activeGuard.target = targetPlayer
			activeGuard.returning = false
		end
	end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if gameProcessed then return end
	if input.KeyCode == Enum.KeyCode.G then
		isActivated = true
		spawnGuard()
	elseif input.KeyCode == Enum.KeyCode.H then
		isActivated = false
		stopGuard()
	end
end)

-- GUI in CoreGui of PlayerGui
local parentGui = (gethui and gethui()) or game:GetService("CoreGui")
if not pcall(function() parentGui.Name = "CoreGui" end) then
	parentGui = LocalPlayer:WaitForChild("PlayerGui")
end

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "JojoGuardGUI"
screenGui.ResetOnSpawn = false
screenGui.Parent = parentGui

local frame = Instance.new("Frame")
frame.Size = UDim2.new(0, 220, 0, 260)
frame.Position = UDim2.new(0.5, -110, 0.5, -130)
frame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
frame.BorderSizePixel = 0
frame.Active = true
frame.Parent = screenGui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
title.Text = "JOJO GUARD"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.Font = Enum.Font.GothamBold
title.TextScaled = true
title.Parent = frame

local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -20, 0, 30)
status.Position = UDim2.new(0, 10, 0, 40)
status.BackgroundTransparency = 1
status.Text = "Status: INACTIEF"
status.TextColor3 = Color3.fromRGB(255, 80, 80)
status.Font = Enum.Font.GothamBold
status.TextScaled = true
status.Parent = frame

local function makeBtn(text, yPos, callback)
	local btn = Instance.new("TextButton")
	btn.Size = UDim2.new(1, -20, 0, 35)
	btn.Position = UDim2.new(0, 10, 0, yPos)
	btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	btn.TextColor3 = Color3.fromRGB(255, 255, 255)
	btn.Text = text
	btn.Font = Enum.Font.Gotham
	btn.TextScaled = true
	btn.Parent = frame
	btn.MouseButton1Click:Connect(callback)
	return btn
end

makeBtn("Activeer (kom tevoorschijn)", 80, function()
	isActivated = true
	status.Text = "Status: ACTIEF"
	status.TextColor3 = Color3.fromRGB(80, 255, 80)
	spawnGuard()
end)

makeBtn("Stand (blijf staan)", 125, function()
	if activeGuard then
		activeGuard.following = false
		activeGuard.returning = false
	end
end)

makeBtn("Follow (volg mij)", 170, function()
	if activeGuard then
		activeGuard.following = false
		activeGuard.returning = true
	end
end)

makeBtn("Stop / Verwijder", 215, function()
	isActivated = false
	status.Text = "Status: INACTIEF"
	status.TextColor3 = Color3.fromRGB(255, 80, 80)
	stopGuard()
end)

-- Sleep-functionaliteit voor het frame
local dragging = false
local dragInput, dragStart, startPos

frame.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		dragStart = input.Position
		startPos = frame.Position

		input.Changed:Connect(function()
			if input.UserInputState == Enum.UserInputState.End then
				dragging = false
			end
		end)
	end
end)

frame.InputChanged:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
		dragInput = input
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if input == dragInput and dragging then
		local delta = input.Position - dragStart
		frame.Position = UDim2.new(
			startPos.X.Scale,
			startPos.X.Offset + delta.X,
			startPos.Y.Scale,
			startPos.Y.Offset + delta.Y
		)
	end
end)

print("Jojo Guard GUI met sleepfunctie geladen!")
