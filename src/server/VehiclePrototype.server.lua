
-- Bayreuth Bus Simulator
-- Vehicle Prototype
-- Session 04 - Physics Version 1.2

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

-- =========================================
-- REMOTE EVENTS
-- =========================================

local remotes = ReplicatedStorage:WaitForChild("Remotes")
local vehicleInput = remotes:WaitForChild("VehicleInput")
local vehicleExit = remotes:WaitForChild("VehicleExit")

-- =========================================
-- CONFIGURATION
-- =========================================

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

-- Very low friction for prototype movement
chassis.CustomPhysicalProperties =
    PhysicalProperties.new(1, 0, 0, 100, 1)

chassis.Parent = bus
bus.PrimaryPart = chassis

-- =========================================
-- MOVEMENT CONSTRAINT
-- =========================================

local movementAttachment = Instance.new("Attachment")
movementAttachment.Name = "MovementAttachment"
movementAttachment.Parent = chassis

local movementConstraint = Instance.new("LinearVelocity")
movementConstraint.Name = "MovementConstraint"

movementConstraint.Attachment0 = movementAttachment

movementConstraint.RelativeTo =
    Enum.ActuatorRelativeTo.World

movementConstraint.VelocityConstraintMode =
    Enum.VelocityConstraintMode.Plane

-- Horizontal movement plane
movementConstraint.PrimaryTangentAxis =
    Vector3.new(1, 0, 0)

movementConstraint.SecondaryTangentAxis =
    Vector3.new(0, 0, 1)

-- Let the physics solver apply the required force
movementConstraint.ForceLimitsEnabled = false

movementConstraint.PlaneVelocity = Vector2.zero
movementConstraint.Parent = chassis

-- =========================================
-- BODY PART CREATION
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

-- =========================================
-- BUS BODY
-- =========================================

addPart(
    "RightWall",
    Vector3.new(0.4, 3.5, 20),
    CFrame.new(3.8, 2, 0),
    white,
    nil,
    false
)

addPart(
    "LeftWallFront",
    Vector3.new(0.4, 3.5, 3),
    CFrame.new(-3.8, 2, -8.5),
    white,
    nil,
    false
)

addPart(
    "LeftWallRear",
    Vector3.new(0.4, 3.5, 14),
    CFrame.new(-3.8, 2, 3),
    white,
    nil,
    false
)

addPart(
    "FrontPanel",
    Vector3.new(8, 3.5, 0.4),
    CFrame.new(0, 2, -9.8),
    white,
    nil,
    false
)

addPart(
    "RearPanel",
    Vector3.new(8, 3.5, 0.4),
    CFrame.new(0, 2, 9.8),
    white,
    nil,
    false
)

-- =========================================
-- DECORATIVE WHEELS
-- =========================================

for _, x in ipairs({-4.1, 4.1}) do
    for _, z in ipairs({-6.5, 6.5}) do

        addPart(
            "Wheel",
            Vector3.new(1.1, 3, 3),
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
driverSeat.CFrame =
    baseCFrame * CFrame.new(-2, 1.55, -5.3)

driverSeat.Anchored = false
driverSeat.CanCollide = false
driverSeat.Massless = true
driverSeat.Parent = bus

local seatWeld = Instance.new("WeldConstraint")

seatWeld.Part0 = chassis
seatWeld.Part1 = driverSeat
seatWeld.Parent = driverSeat

-- =========================================
-- BOARDING PROMPT
-- =========================================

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

    local humanoid =
        character:FindFirstChildOfClass("Humanoid")

    if humanoid and humanoid.Health > 0 then
        driverSeat:Sit(humanoid)
    end

end)

-- =========================================
-- INSERT INTO WORLD
-- =========================================

bus.Parent = workspace

chassis:SetNetworkOwner(nil)

print("[Vehicle] Bus prototype created")
print("[Vehicle] LinearVelocity constraint enabled")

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

    movementConstraint.PlaneVelocity = Vector2.zero

end

-- =========================================
-- SEAT OCCUPANCY
-- =========================================

driverSeat:GetPropertyChangedSignal("Occupant"):Connect(function()

    resetControls()

    local occupant = driverSeat.Occupant

    if occupant then

        local driver =
            Players:GetPlayerFromCharacter(occupant.Parent)

        print(
            "[Vehicle] Driver seated:",
            driver and driver.Name or "Unknown"
        )

    else

        print("[Vehicle] Driver left seat")

    end

    local canSetOwnership =
        chassis:CanSetNetworkOwnership()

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
        return
    end

    print("[Vehicle] Exit:", player.Name)

    resetControls()

    local currentSeatWeld =
        driverSeat:FindFirstChild("SeatWeld")

    if currentSeatWeld then
        currentSeatWeld:Destroy()
    end

    occupant.Sit = false

    occupant:ChangeState(
        Enum.HumanoidStateType.GettingUp
    )

end)

-- =========================================
-- RECEIVE INPUT
-- =========================================

vehicleInput.OnServerEvent:Connect(function(
    player,
    steering,
    throttle,
    brake
)

    if typeof(steering) ~= "number"
        or typeof(throttle) ~= "number"
        or typeof(brake) ~= "number" then

        warn("[Vehicle] Invalid input:", player.Name)
        return
    end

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

    if not receivedFirstPacket then

        receivedFirstPacket = true

        print(
            "[Vehicle] First control packet received:",
            player.Name
        )

    end

    controls.Steering =
        math.clamp(steering, -1, 1)

    controls.Throttle =
        math.clamp(throttle, 0, 1)

    controls.Brake =
        math.clamp(brake, 0, 1)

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

    if not driver or driver ~= controlsOwner then

        activeControls = {
            Steering = 0,
            Throttle = 0,
            Brake = 1
        }

    end

    -- Horizontal forward direction
    local lookVector = chassis.CFrame.LookVector

    local forward = Vector3.new(
        lookVector.X,
        0,
        lookVector.Z
    )

    if forward.Magnitude > 0 then
        forward = forward.Unit
    else
        forward = Vector3.new(0, 0, -1)
    end

    -- Current horizontal speed
    local velocity = chassis.AssemblyLinearVelocity

    local horizontalVelocity = Vector3.new(
        velocity.X,
        0,
        velocity.Z
    )

    local forwardSpeed =
        horizontalVelocity:Dot(forward)

    -- =====================================
    -- BRAKING
    -- =====================================

    if activeControls.Brake > 0 then

        forwardSpeed = math.max(
            0,
            forwardSpeed
                - activeControls.Brake * BRAKE_FORCE * dt
        )

    -- =====================================
    -- ACCELERATION
    -- =====================================

    elseif activeControls.Throttle > 0 then

        forwardSpeed = math.min(
            MAX_SPEED,
            forwardSpeed
                + activeControls.Throttle * ACCELERATION * dt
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

    -- =====================================
    -- APPLY HORIZONTAL VELOCITY
    -- =====================================

    local targetVelocity = forward * forwardSpeed

    movementConstraint.PlaneVelocity = Vector2.new(
        targetVelocity.X,
        targetVelocity.Z
    )

    -- =====================================
    -- STEERING
    -- =====================================

    local speedFactor =
        math.clamp(forwardSpeed / 8, 0, 1)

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
            "[PHYSICS DEBUG] Speed=%.2f | Target=%.2f | Throttle=%.2f | Brake=%.2f | Owner=%s",
            horizontalVelocity.Magnitude,
            forwardSpeed,
            activeControls.Throttle,
            activeControls.Brake,
            controlsOwner and controlsOwner.Name or "None"
        ))

    end

end)

print("[Vehicle] Physics controller initialized")
