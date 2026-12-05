
-- Bayreuth Bus Simulator
-- Vehicle Prototype
-- Session 04 - Debug Version 1.0

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- Remote Events
local remotes = ReplicatedStorage:WaitForChild("Remotes")
local vehicleInput = remotes:WaitForChild("VehicleInput")
local vehicleExit = remotes:WaitForChild("VehicleExit")

-- Configuration
local MAX_SPEED = 40
local ACCELERATION = 15
local BRAKE_FORCE = 45
local COAST_DECELERATION = 2.5
local TURN_RATE = math.rad(32)

-- =========================================
-- CREATE VEHICLE
-- =========================================

local bus = Instance.new("Model")
bus.Name = "BusPrototype"

local baseCFrame = CFrame.new(0, 1, -25)

-- Main chassis
local chassis = Instance.new("Part")
chassis.Name = "Chassis"
chassis.Size = Vector3.new(8, 2, 20)
chassis.CFrame = baseCFrame
chassis.Color = Color3.fromRGB(65, 65, 70)
chassis.Material = Enum.Material.Metal
chassis.Anchored = false
chassis.CanCollide = true
chassis.Parent = bus

bus.PrimaryPart = chassis

-- =========================================
-- CREATE BODY PARTS
-- =========================================

local function addPart(
    name,
    size,
    offset,
    color,
    material,
    canCollide,
    shape
)
    local part = Instance.new("Part")

    part.Name = name
    part.Size = size
    part.CFrame = baseCFrame * offset
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Anchored = false
    part.CanCollide = canCollide
    part.Massless = true

    if shape then
        part.Shape = shape
    end

    part.Parent = bus

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = chassis
    weld.Part1 = part
    weld.Parent = part

    return part
end

local white = Color3.fromRGB(235, 235, 225)
local dark = Color3.fromRGB(35, 35, 40)

-- Right wall
addPart(
    "RightWall",
    Vector3.new(0.4, 3.5, 20),
    CFrame.new(3.8, 2, 0),
    white,
    nil,
    true
)

-- Left wall with entrance gap
addPart(
    "LeftWallFront",
    Vector3.new(0.4, 3.5, 3),
    CFrame.new(-3.8, 2, -8.5),
    white,
    nil,
    true
)

addPart(
    "LeftWallRear",
    Vector3.new(0.4, 3.5, 14),
    CFrame.new(-3.8, 2, 3),
    white,
    nil,
    true
)

-- Front and rear panels
addPart(
    "FrontPanel",
    Vector3.new(8, 3.5, 0.4),
    CFrame.new(0, 2, -9.8),
    white,
    nil,
    true
)

addPart(
    "RearPanel",
    Vector3.new(8, 3.5, 0.4),
    CFrame.new(0, 2, 9.8),
    white,
    nil,
    true
)

-- Wheels
for _, x in ipairs({-4.1, 4.1}) do
    for _, z in ipairs({-6.5, 6.5}) do
        addPart(
            "Wheel",
            Vector3.new(1.1, 2, 2),
            CFrame.new(x, -0.05, z),
            dark,
            Enum.Material.Rubber,
            false,
            Enum.PartType.Cylinder
        )
    end
end

-- =========================================
-- DRIVER SEAT
-- =========================================

local driverSeat = Instance.new("Seat")
driverSeat.Name = "DriverSeat"
driverSeat.Size = Vector3.new(2, 1, 2)
driverSeat.CFrame = baseCFrame * CFrame.new(-2, 1.55, -5.3)
driverSeat.Anchored = false
driverSeat.CanCollide = false
driverSeat.Massless = true
driverSeat.Parent = bus

local seatWeld = Instance.new("WeldConstraint")
seatWeld.Part0 = chassis
seatWeld.Part1 = driverSeat
seatWeld.Parent = driverSeat

-- Boarding prompt
local prompt = Instance.new("ProximityPrompt")
prompt.Name = "EnterBusPrompt"
prompt.ActionText = "Einsteigen"
prompt.ObjectText = "Fahrersitz"
prompt.KeyboardKeyCode = Enum.KeyCode.E
prompt.GamepadKeyCode = Enum.KeyCode.ButtonX
prompt.HoldDuration = 0.25
prompt.MaxActivationDistance = 12
prompt.RequiresLineOfSight = false
prompt.Parent = driverSeat

prompt.Triggered:Connect(function(player)

    if driverSeat.Occupant then
        return
    end

    local character = player.Character

    if not character then
        return
    end

    local humanoid = character:FindFirstChildOfClass("Humanoid")

    if humanoid and humanoid.Health > 0 then
        driverSeat:Sit(humanoid)
    end
end)

-- =========================================
-- BUS SETUP
-- =========================================

bus.Parent = workspace

-- Keep physics authority on server
chassis:SetNetworkOwner(nil)

print("[Vehicle] Bus prototype created")

-- =========================================
-- CONTROL STATE
-- =========================================

local controls = {
    Steering = 0,
    Throttle = 0,
    Brake = 0
}

local controlsOwner = nil
local receivedFirstPacket = false

local function resetControls()

    controls = {
        Steering = 0,
        Throttle = 0,
        Brake = 0
    }

    controlsOwner = nil
end

-- =========================================
-- SEAT OCCUPANCY
-- =========================================

driverSeat:GetPropertyChangedSignal("Occupant"):Connect(function()

    resetControls()

    local occupant = driverSeat.Occupant

    if occupant then

        local driver = Players:GetPlayerFromCharacter(occupant.Parent)

        print(
            "[Vehicle] Driver seated:",
            driver and driver.Name or "Unknown"
        )

    else

        print("[Vehicle] Driver left seat")

    end

    -- Keep physics simulation on server
    local canSetOwnership = chassis:CanSetNetworkOwnership()

    if canSetOwnership then
        chassis:SetNetworkOwner(nil)
    end
end)

-- =========================================
-- EXIT VEHICLE
-- =========================================

vehicleExit.OnServerEvent:Connect(function(player)

    local occupant = driverSeat.Occupant

    if not occupant then
        return
    end

    local occupantPlayer =
        Players:GetPlayerFromCharacter(occupant.Parent)

    if occupantPlayer ~= player then
        warn("[Vehicle] Invalid exit request:", player.Name)
        return
    end

    print("[Vehicle] Exit:", player.Name)

    -- Remove Roblox seat weld
    local currentSeatWeld = driverSeat:FindFirstChild("SeatWeld")

    if currentSeatWeld then
        currentSeatWeld:Destroy()
    end

    occupant.Sit = false
    occupant:ChangeState(Enum.HumanoidStateType.GettingUp)

end)

-- =========================================
-- RECEIVE VEHICLE INPUT
-- =========================================

vehicleInput.OnServerEvent:Connect(function(
    player,
    steering,
    throttle,
    brake
)

    -- Validate incoming data
    if typeof(steering) ~= "number"
        or typeof(throttle) ~= "number"
        or typeof(brake) ~= "number" then

        warn("[Vehicle] Invalid input data:", player.Name)
        return
    end

    -- Validate current driver
    local occupant = driverSeat.Occupant

    if not occupant then
        return
    end

    local occupantPlayer =
        Players:GetPlayerFromCharacter(occupant.Parent)

    if occupantPlayer ~= player then
        return
    end

    controlsOwner = player

    -- First received packet
    if not receivedFirstPacket then

        receivedFirstPacket = true

        print(
            "[Vehicle] First control packet received from:",
            player.Name
        )
    end

    -- Sanitize input values
    local newSteering = math.clamp(steering, -1, 1)
    local newThrottle = math.clamp(throttle, 0, 1)
    local newBrake = math.clamp(brake, 0, 1)

    -- Debug input changes
    if controls.Steering ~= newSteering
        or controls.Throttle ~= newThrottle
        or controls.Brake ~= newBrake then

        print(string.format(
            "[SERVER INPUT] Steering=%.2f | Throttle=%.2f | Brake=%.2f",
            newSteering,
            newThrottle,
            newBrake
        ))
    end

    controls.Steering = newSteering
    controls.Throttle = newThrottle
    controls.Brake = newBrake

end)

-- =========================================
-- PLAYER DISCONNECT
-- =========================================

Players.PlayerRemoving:Connect(function(player)

    if controlsOwner == player then
        resetControls()
    end

end)

-- =========================================
-- VEHICLE PHYSICS
-- =========================================

local physicsDebugTimer = 0

RunService.Heartbeat:Connect(function(deltaTime)

    local dt = math.min(deltaTime, 0.1)

    local occupant = driverSeat.Occupant

    local driver = occupant
        and Players:GetPlayerFromCharacter(occupant.Parent)

    local activeControls = controls

    -- No driver or no valid control owner
    if not driver or driver ~= controlsOwner then

        activeControls = {
            Steering = 0,
            Throttle = 0,
            Brake = 1
        }

    end

    -- Current velocity
    local velocity = chassis.AssemblyLinearVelocity

    local forward = chassis.CFrame.LookVector

    local forwardSpeed = velocity:Dot(forward)

    -- =====================================
    -- BRAKING
    -- =====================================

    if activeControls.Brake > 0 then

        forwardSpeed = math.max(
            0,
            forwardSpeed - activeControls.Brake * BRAKE_FORCE * dt
        )

    -- =====================================
    -- ACCELERATION
    -- =====================================

    elseif activeControls.Throttle > 0 then

        forwardSpeed = math.min(
            MAX_SPEED,
            forwardSpeed + activeControls.Throttle * ACCELERATION * dt
        )

    -- =====================================
    -- NATURAL DRAG
    -- =====================================

    else

        forwardSpeed = math.max(
            0,
            forwardSpeed - COAST_DECELERATION * dt
        )

    end

    -- Apply linear movement
    chassis.AssemblyLinearVelocity =
        forward * forwardSpeed
        + Vector3.new(0, velocity.Y, 0)

    -- =====================================
    -- STEERING
    -- =====================================

    local speedFactor = math.clamp(forwardSpeed / 8, 0, 1)

    local yawSpeed =
        -activeControls.Steering * TURN_RATE * speedFactor

    chassis.AssemblyAngularVelocity =
        Vector3.new(0, yawSpeed, 0)

    -- =====================================
    -- PHYSICS DEBUG
    -- =====================================

    physicsDebugTimer += dt

    if physicsDebugTimer >= 1 then

        physicsDebugTimer = 0

        print(string.format(
            "[PHYSICS DEBUG] Speed=%.2f | Throttle=%.2f | Brake=%.2f | Owner=%s",
            forwardSpeed,
            activeControls.Throttle,
            activeControls.Brake,
            controlsOwner and controlsOwner.Name or "None"
        ))

    end

end)

print("[Vehicle] Physics controller initialized")
