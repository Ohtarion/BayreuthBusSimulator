
-- Bayreuth Bus Simulator
-- Vehicle Prototype
-- Session 04

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local vehicleInput = ReplicatedStorage
    :WaitForChild("Remotes")
    :WaitForChild("VehicleInput")

local vehicleExit = ReplicatedStorage
    :WaitForChild("Remotes")
    :WaitForChild("VehicleExit")

-- Configuration
local MAX_SPEED = 40
local ACCELERATION = 15
local BRAKE_FORCE = 45
local COAST_DECELERATION = 2.5
local TURN_RATE = math.rad(32)

-- Create vehicle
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

-- Create welded body parts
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

-- Bus body
addPart(
    "RightWall",
    Vector3.new(0.4, 3.5, 20),
    CFrame.new(3.8, 2, 0),
    white,
    nil,
    true
)

-- Left wall with an entrance gap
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

-- Decorative wheels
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

-- Driver seat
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

-- Boarding interaction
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

-- Server-authoritative bus exit
vehicleExit.OnServerEvent:Connect(function(player)
    local occupant = driverSeat.Occupant

    if not occupant then
        return
    end

    if Players:GetPlayerFromCharacter(occupant.Parent) ~= player then
        warn("[Vehicle] Invalid exit request:", player.Name)
        return
    end

    print("[Vehicle] Exit:", player.Name)

    -- Remove Roblox's seat attachment
    local seatWeld = driverSeat:FindFirstChild("SeatWeld")

    if seatWeld then
        seatWeld:Destroy()
    end

    occupant.Sit = false
    occupant:ChangeState(Enum.HumanoidStateType.GettingUp)
end)

bus.Parent = workspace

-- Keep physics authority on the server
chassis:SetNetworkOwner(nil)

print("[Vehicle] Bus prototype created")

-- Control state
local controls = {
    Steering = 0,
    Throttle = 0,
    Brake = 0
}

local controlsOwner = nil

local function resetControls()
    controls = {
        Steering = 0,
        Throttle = 0,
        Brake = 0
    }

    controlsOwner = nil
end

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

    -- Keep physics simulation on the server
    local canSetOwnership = chassis:CanSetNetworkOwnership()

    if canSetOwnership then
        chassis:SetNetworkOwner(nil)
    end
end)


local receivedFirstPacket = false

-- Receive control input
vehicleInput.OnServerEvent:Connect(function(
    player,
    steering,
    throttle,
    brake
)
    if typeof(steering) ~= "number"
        or typeof(throttle) ~= "number"
        or typeof(brake) ~= "number" then
        return
    end

    local occupant = driverSeat.Occupant

    if not occupant then
        return
    end

    if Players:GetPlayerFromCharacter(occupant.Parent) ~= player then
        return
    end

    controlsOwner = player

    -- Confirm first received control packet
    if not receivedFirstPacket then
        receivedFirstPacket = true
        print("[Vehicle] First control packet received from:", player.Name)
    end

    controls.Steering = math.clamp(steering, -1, 1)
    controls.Throttle = math.clamp(throttle, 0, 1)
    controls.Brake = math.clamp(brake, 0, 1)
end)

-- Reset controls when player leaves
Players.PlayerRemoving:Connect(function(player)
    if controlsOwner == player then
        resetControls()
    end
end)


-- Vehicle physics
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

    local velocity = chassis.AssemblyLinearVelocity
    local forward = chassis.CFrame.LookVector

    local forwardSpeed = velocity:Dot(forward)

    -- Braking
    if activeControls.Brake > 0 then
        forwardSpeed = math.max(
            0,
            forwardSpeed - activeControls.Brake * BRAKE_FORCE * dt
        )

    -- Acceleration
    elseif activeControls.Throttle > 0 then
        forwardSpeed = math.min(
            MAX_SPEED,
            forwardSpeed + activeControls.Throttle * ACCELERATION * dt
        )

    -- Natural drag
    else
        forwardSpeed = math.max(
            0,
            forwardSpeed - COAST_DECELERATION * dt
        )
    end

    -- Apply movement
    chassis.AssemblyLinearVelocity =
        forward * forwardSpeed
        + Vector3.new(0, velocity.Y, 0)

    -- Speed-sensitive steering
    local speedFactor = math.clamp(forwardSpeed / 8, 0, 1)

    local yawSpeed =
        -activeControls.Steering * TURN_RATE * speedFactor

    chassis.AssemblyAngularVelocity =
        Vector3.new(0, yawSpeed, 0)
end)

print("[Vehicle] Physics controller initialized")
